#!/usr/bin/env python3
"""Turns text into speech with Google Cloud Text-to-Speech's most natural
voices (Chirp 3: HD) and saves a file Flutter can play.

No dependencies — Python 3 standard library only, calling the REST API.

Auth (one of):
    export GOOGLE_TTS_API_KEY=...        # API key with the Text-to-Speech
                                         # API enabled (Cloud Console)
    export GOOGLE_TTS_ACCESS_TOKEN=$(gcloud auth print-access-token)
    export GOOGLE_TTS_PROJECT=my-project # with a token: the billing project
Never commit either — keep them in your shell, not in .env.

Examples:
    python3 tool/tts.py "Breathe in slowly." -o assets/voice/inhale.mp3
    python3 tool/tts.py --lang id-ID "Tarik napas pelan." -o tarik.mp3
    python3 tool/tts.py --file script.txt --voice Achernar --format wav
    python3 tool/tts.py --list-voices --lang en-US

Formats (for audioplayers / just_audio):
    mp3  (default) plays everywhere — iOS, Android, web, macOS. Small.
    wav  lossless 16-bit PCM, plays everywhere; ~10x bigger. Best for
         short clips that must start instantly or loop without a gap.
    ogg  Opus — smallest, but iOS and Safari can't play it.
"""

import argparse
import base64
import io
import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
import wave

API = "https://texttospeech.googleapis.com/v1"

# Most natural first. Chirp 3: HD is Google's newest, most human tier.
VOICE_TIERS = ["Chirp3-HD", "Studio", "Neural2", "Wavenet"]

ENCODINGS = {"mp3": "MP3", "wav": "LINEAR16", "ogg": "OGG_OPUS"}

# The API takes at most 5000 bytes of text per request; stay under it.
MAX_CHUNK_BYTES = 4500


def _request(path, body=None, query=None):
    """Calls the REST API and returns the decoded JSON reply."""
    params = dict(query or {})
    headers = {"Content-Type": "application/json; charset=utf-8"}
    key = os.environ.get("GOOGLE_TTS_API_KEY")
    token = os.environ.get("GOOGLE_TTS_ACCESS_TOKEN")
    if key:
        params["key"] = key
    elif token:
        headers["Authorization"] = f"Bearer {token}"
        if project := os.environ.get("GOOGLE_TTS_PROJECT"):
            headers["x-goog-user-project"] = project
    else:
        sys.exit(
            "error: set GOOGLE_TTS_API_KEY (or GOOGLE_TTS_ACCESS_TOKEN) — "
            "see the top of this script."
        )
    url = f"{API}/{path}"
    if params:
        url += "?" + urllib.parse.urlencode(params)
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=120) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        detail = error.read().decode(errors="replace")
        sys.exit(f"error: Google TTS returned {error.code}: {detail}")


def list_voices(lang):
    """Every voice for [lang], most natural tier first."""
    voices = _request("voices", query={"languageCode": lang})["voices"]

    def tier(voice):
        for rank, name in enumerate(VOICE_TIERS):
            if name in voice["name"]:
                return rank
        return len(VOICE_TIERS)

    return sorted(voices, key=lambda v: (tier(v), v["name"]))


def resolve_voice(lang, voice):
    """A full voice name: [voice] as given ("en-US-Chirp3-HD-Achernar"),
    a Chirp 3 HD short name ("Achernar"), or the most natural voice for
    [lang] when None."""
    if voice and "-" in voice:
        return voice
    if voice:
        return f"{lang}-Chirp3-HD-{voice}"
    voices = list_voices(lang)
    if not voices:
        sys.exit(f"error: no voices for {lang}")
    return voices[0]["name"]


def split_text(text, limit=MAX_CHUNK_BYTES):
    """[text] in pieces of at most [limit] UTF-8 bytes, cut between
    sentences (or words, for a sentence longer than the limit)."""
    sentences = re.split(r"(?<=[.!?…])\s+", text.strip())
    chunks, current = [], ""
    for sentence in sentences:
        candidate = f"{current} {sentence}".strip()
        if len(candidate.encode()) <= limit:
            current = candidate
            continue
        if current:
            chunks.append(current)
        current = ""
        for word in sentence.split():
            candidate = f"{current} {word}".strip()
            if len(candidate.encode()) > limit and current:
                chunks.append(current)
                candidate = word
            current = candidate
    if current:
        chunks.append(current)
    return chunks


def synthesize(text, lang, voice, fmt, rate=None, profile=None):
    """Audio bytes for one piece of [text]."""
    audio_config = {"audioEncoding": ENCODINGS[fmt]}
    # Some voices (Chirp 3 HD among them) may reject tuning they don't
    # support, so only send what was asked for.
    if rate is not None:
        audio_config["speakingRate"] = rate
    if profile:
        audio_config["effectsProfileId"] = [profile]
    reply = _request(
        "text:synthesize",
        body={
            "input": {"text": text},
            "voice": {"languageCode": lang, "name": voice},
            "audioConfig": audio_config,
        },
    )
    return base64.b64decode(reply["audioContent"])


def join_audio(parts, fmt):
    """One file from several synthesized pieces."""
    if len(parts) == 1:
        return parts[0]
    if fmt == "mp3":
        # MP3 is a stream of independent frames; back to back still plays.
        return b"".join(parts)
    if fmt == "wav":
        # LINEAR16 replies carry their own WAV header: join the samples.
        out = io.BytesIO()
        with wave.open(out, "wb") as writer:
            for index, part in enumerate(parts):
                with wave.open(io.BytesIO(part), "rb") as reader:
                    if index == 0:
                        writer.setparams(reader.getparams())
                    writer.writeframes(reader.readframes(reader.getnframes()))
        return out.getvalue()
    sys.exit("error: text too long for one ogg request — use mp3 or wav.")


def main():
    parser = argparse.ArgumentParser(
        description="Google Cloud TTS (Chirp 3: HD) → audio file for Flutter.",
        epilog="Auth and format notes: see the top of tool/tts.py.",
    )
    parser.add_argument("text", nargs="?", help="text to speak")
    parser.add_argument("--file", help="read the text from this file")
    parser.add_argument(
        "--lang", default="en-US", help="language code (default en-US; id-ID)"
    )
    parser.add_argument(
        "--voice",
        help="full name, or a Chirp 3 HD short name like Achernar "
        "(default: the most natural voice for --lang)",
    )
    parser.add_argument(
        "--format", choices=sorted(ENCODINGS), default="mp3", dest="fmt"
    )
    parser.add_argument("-o", "--out", help="output path (default tts.<format>)")
    parser.add_argument(
        "--rate", type=float, help="speaking rate, 0.25–2.0 (default 1.0)"
    )
    parser.add_argument(
        "--profile",
        help="effects profile, e.g. handset-class-device for phone speakers",
    )
    parser.add_argument(
        "--list-voices", action="store_true", help="list voices for --lang"
    )
    args = parser.parse_args()

    if args.list_voices:
        for voice in list_voices(args.lang):
            print(f"{voice['name']:40} {voice.get('ssmlGender', '')}")
        return

    if args.file:
        with open(args.file, encoding="utf-8") as source:
            text = source.read()
    else:
        text = args.text
    if not text or not text.strip():
        parser.error("give the text, or --file")

    voice = resolve_voice(args.lang, args.voice)
    chunks = split_text(text)
    print(f"Voice {voice}, {len(chunks)} request(s)…", file=sys.stderr)
    parts = [
        synthesize(chunk, args.lang, voice, args.fmt, args.rate, args.profile)
        for chunk in chunks
    ]
    out = args.out or f"tts.{args.fmt}"
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    with open(out, "wb") as target:
        target.write(join_audio(parts, args.fmt))
    print(f"Saved {out} ({os.path.getsize(out) // 1024} KB)", file=sys.stderr)


if __name__ == "__main__":
    main()
