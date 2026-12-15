#!/usr/bin/env python3
"""Turns text into speech with Gemini's TTS models (Google AI Studio key —
no Cloud billing account) and saves a file Flutter can play.

Python 3 standard library only; ffmpeg (if installed) trims the silence
around the speech and encodes mp3/m4a — without it, only wav.

Auth:
    export GEMINI_API_KEY=...   # AI Studio key; keep it in your shell
                                # (~/.zshrc), never in the app's .env
Examples:
    python3 tool/gemini_tts.py "Inhale" -o assets/voice/en/inhale.mp3
    python3 tool/gemini_tts.py "Tarik napas" --voice Achernar -o tarik.mp3
    python3 tool/gemini_tts.py "Hello" --style "Say it cheerfully:"
    python3 tool/gemini_tts.py --list-models

Formats (audioplayers): mp3 (default, plays everywhere), m4a (AAC, also
everywhere), wav (lossless, bigger, starts instantly).
"""

import argparse
import array
import base64
import io
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import wave

API = "https://generativelanguage.googleapis.com/v1beta"

# An optional spoken-style direction put before the text ("Say softly:").
# Off by default: gemini-3.8-flash-tts reads any direction aloud along with
# the text, so a clip of one word came out as a whole sentence. The voice
# carries the tone instead.
DEFAULT_STYLE = ""

DEFAULT_VOICE = "Achernar"

# Longest rate-limit wait worth sitting through (the free tier's
# per-minute limit); anything longer is the daily quota.
MAX_RETRY_WAIT = 90

# Gemini returns raw 16-bit mono PCM at this rate.
PCM_RATE = 24000


def _key():
    key = os.environ.get("GEMINI_API_KEY")
    if not key:
        sys.exit(
            "error: set GEMINI_API_KEY (an AI Studio key) in your shell — "
            "see the top of this script."
        )
    return key


def _retry_delay(detail):
    """Seconds Google asks to wait in a 429 reply (its RetryInfo), else 30."""
    try:
        for item in json.loads(detail)["error"].get("details", []):
            if delay := item.get("retryDelay"):
                return float(delay.rstrip("s")) + 1
    except (ValueError, KeyError, TypeError):
        pass
    return 30.0


def _call(path, body=None, attempts=6):
    """Calls the Gemini REST API and returns its JSON reply. Waits and
    retries when rate-limited (free tier: a few TTS requests a minute)."""
    url = f"{API}/{path}"
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(
        url,
        data=data,
        headers={
            "Content-Type": "application/json; charset=utf-8",
            "x-goog-api-key": _key(),
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        detail = error.read().decode(errors="replace")
        if error.code == 429 and attempts > 1:
            delay = _retry_delay(detail)
            # A per-minute limit clears in seconds; a long wait means the
            # daily quota is used up — stop rather than hang for hours.
            if delay > MAX_RETRY_WAIT:
                hours = delay / 3600
                sys.exit(
                    f"error: daily Gemini TTS quota used up — try again in "
                    f"~{hours:.1f} h (or another model with --model)."
                )
            print(f"  rate-limited, waiting {delay:.0f}s…", file=sys.stderr)
            time.sleep(delay)
            return _call(path, body, attempts - 1)
        sys.exit(f"error: Gemini returned {error.code}: {detail}")


def tts_models():
    """Names of the TTS models this key can use, flash before pro."""
    names, token = [], None
    while True:
        query = "?pageSize=1000" + (f"&pageToken={token}" if token else "")
        reply = _call(f"models{query}")
        for model in reply.get("models", []):
            name = model["name"].removeprefix("models/")
            if "tts" in name:
                names.append(name)
        token = reply.get("nextPageToken")
        if not token:
            break
    # Flash is quick and cheap; newer versions sort later — pick the last.
    return sorted(names, key=lambda n: ("pro" in n, n))


def pick_model():
    """The newest flash TTS model, else any TTS model."""
    models = tts_models()
    if not models:
        sys.exit("error: this key can't use any Gemini TTS model.")
    flash = [m for m in models if "flash" in m]
    return (flash or models)[-1]


def synthesize_pcm(text, voice, style, model):
    """Raw 16-bit 24 kHz mono PCM for [text]."""
    prompt = f"{style} {text}" if style else text
    reply = _call(
        f"models/{model}:generateContent",
        body={
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {
                "responseModalities": ["AUDIO"],
                "speechConfig": {
                    "voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voice}}
                },
            },
        },
    )
    try:
        part = reply["candidates"][0]["content"]["parts"][0]["inlineData"]
    except (KeyError, IndexError):
        sys.exit(f"error: no audio in Gemini's reply: {json.dumps(reply)[:500]}")
    return base64.b64decode(part["data"])


def _frame_levels(pcm, frame_ms=20):
    """RMS level of each [frame_ms] frame of 16-bit mono [pcm]."""
    samples = array.array("h", pcm[: len(pcm) // 2 * 2])
    if sys.byteorder == "big":
        samples.byteswap()
    size = PCM_RATE * frame_ms // 1000
    return [
        math.sqrt(sum(x * x for x in samples[i : i + size]) / size)
        for i in range(0, len(samples) - size + 1, size)
    ], size


def split_phrases(pcm, count, frame_ms=20):
    """[pcm] of [count] phrases spoken in a row, cut into [count] pieces at
    its [count]-1 longest pauses (a comma's pause is shorter than the one
    between phrases). Exits if there aren't enough pauses."""
    levels, size = _frame_levels(pcm, frame_ms)
    quiet = max(levels) * 0.02  # ~ -34 dB under the loudest frame
    gaps, start = [], None
    for index, level in enumerate(levels):
        if level < quiet and start is None:
            start = index
        elif level >= quiet and start is not None:
            gaps.append((start, index))
            start = None
    # Ignore the silence before the first word and after the last.
    speech = [i for i, level in enumerate(levels) if level >= quiet]
    inner = [g for g in gaps if g[0] > speech[0] and g[1] <= speech[-1]]
    if len(inner) < count - 1:
        sys.exit(f"error: heard {len(inner) + 1} phrases, expected {count}")
    longest = sorted(inner, key=lambda g: g[1] - g[0], reverse=True)[: count - 1]
    cuts = sorted((a + b) // 2 * size * 2 for a, b in longest)
    bounds = [0, *cuts, len(pcm)]
    return [pcm[bounds[i] : bounds[i + 1]] for i in range(count)]


def synthesize_phrases(phrases, voice, model):
    """One clip of PCM per phrase, from a single request — the free tier
    allows only a few TTS requests a day."""
    pcm = synthesize_pcm("\n\n".join(phrases), voice, "", model)
    return split_phrases(pcm, len(phrases))


def pcm_to_wav(pcm):
    out = io.BytesIO()
    with wave.open(out, "wb") as writer:
        writer.setnchannels(1)
        writer.setsampwidth(2)
        writer.setframerate(PCM_RATE)
        writer.writeframes(pcm)
    return out.getvalue()


def save(pcm, out, trim=True):
    """Writes [pcm] to [out] in the format its extension names, trimming the
    silence around the speech (keeping ~50 ms) when ffmpeg is there."""
    fmt = os.path.splitext(out)[1].lstrip(".").lower() or "wav"
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        if fmt != "wav":
            sys.exit(f"error: .{fmt} needs ffmpeg — install it or use .wav")
        with open(out, "wb") as target:
            target.write(pcm_to_wav(pcm))
        return
    codec = {
        "mp3": ["-codec:a", "libmp3lame", "-q:a", "2"],
        "m4a": ["-codec:a", "aac", "-b:a", "96k"],
        "wav": ["-codec:a", "pcm_s16le"],
    }.get(fmt)
    if codec is None:
        sys.exit(f"error: unsupported format .{fmt} (mp3, m4a or wav)")
    edge = "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.05"
    filters = ["-af", f"{edge},areverse,{edge},areverse"] if trim else []
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as source:
        source.write(pcm_to_wav(pcm))
    try:
        subprocess.run(
            [ffmpeg, "-y", "-loglevel", "error", "-i", source.name, *filters,
             *codec, out],
            check=True,
        )
    finally:
        os.unlink(source.name)


def main():
    parser = argparse.ArgumentParser(
        description="Gemini TTS → audio file for Flutter (AI Studio key).",
    )
    parser.add_argument("text", nargs="?", help="text to speak")
    parser.add_argument("-o", "--out", default="tts.mp3", help="mp3, m4a or wav")
    parser.add_argument("--voice", default=DEFAULT_VOICE)
    parser.add_argument(
        "--style", default=DEFAULT_STYLE, help='how to say it ("" for none)'
    )
    parser.add_argument("--model", help="default: newest flash TTS model")
    parser.add_argument("--no-trim", action="store_true")
    parser.add_argument("--list-models", action="store_true")
    args = parser.parse_args()

    if args.list_models:
        print("\n".join(tts_models()))
        return
    if not args.text:
        parser.error("give the text to speak")
    model = args.model or pick_model()
    print(f"{model}, voice {args.voice}…", file=sys.stderr)
    save(synthesize_pcm(args.text, args.voice, args.style, model), args.out,
         trim=not args.no_trim)
    print(f"Saved {args.out} ({os.path.getsize(args.out) // 1024} KB)",
          file=sys.stderr)


if __name__ == "__main__":
    main()
