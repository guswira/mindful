#!/usr/bin/env python3
"""Writes the app's voice clips — assets/voice/<lang>/<clip>.mp3 — with
Gemini TTS, from the words in the ARB files, so a clip always says what
the screen shows: the breathing guide's steps and the 1-minute pause's
cues. Re-run after changing any of those words:

    GEMINI_API_KEY=... python3 tool/gen_voice_clips.py [--voice NAME]

Existing clips are kept, so a run cut short by the free tier's daily quota
just resumes; --force redoes them all (e.g. a new voice). The missing
clips of a language come from ONE request, cut apart at the pauses
between phrases — the free tier allows only 10 TTS requests a day.

See tool/gemini_tts.py for the key, voice and model.
"""

import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gemini_tts  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Clip name → ARB key of the words it says. BreathingVoice plays them by
# name; keep the two in sync.
CLIPS = {
    # Breathing session steps.
    "inhale": "breathingPhaseInhale",
    "hold": "breathingPhaseHold",
    "exhale": "breathingPhaseExhale",
    "rest": "breathingPhaseRest",
    # 1-minute pause.
    "pause_breathe_in": "pauseBreatheIn",
    "pause_breathe_out": "pauseBreatheOut",
    "pause_see": "pauseSenseSee",
    "pause_touch": "pauseSenseTouch",
    "pause_hear": "pauseSenseHear",
    "pause_smell": "pauseSenseSmell",
    "pause_taste": "pauseSenseTaste",
    "pause_jaw": "pauseBodyJaw",
    "pause_shoulders": "pauseBodyShoulders",
    "pause_hands": "pauseBodyHands",
    "pause_belly": "pauseBodyBelly",
    "pause_feet": "pauseBodyFeet",
    "pause_welcome_back": "pauseDoneTitle",
}
LANGUAGES = ["en", "id"]

# The model and voice the committed clips were made with — a re-run that
# only fills gaps should match them.
DEFAULT_MODEL = "gemini-3.1-flash-tts-preview"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--voice", default=gemini_tts.DEFAULT_VOICE)
    parser.add_argument("--model", default=DEFAULT_MODEL)
    parser.add_argument(
        "--force", action="store_true", help="redo clips that already exist"
    )
    args = parser.parse_args()

    print(f"{args.model}, voice {args.voice}", file=sys.stderr)
    for lang in LANGUAGES:
        arb = json.loads((ROOT / f"lib/l10n/app_{lang}.arb").read_text())
        todo = {
            name: arb[key]
            for name, key in CLIPS.items()
            if args.force or not (ROOT / f"assets/voice/{lang}/{name}.mp3").exists()
        }
        if not todo:
            print(f"  {lang}: all {len(CLIPS)} clips exist", file=sys.stderr)
            continue
        if len(todo) == 1:
            pieces = [
                gemini_tts.synthesize_pcm(
                    next(iter(todo.values())), args.voice, "", args.model
                )
            ]
        else:
            pieces = gemini_tts.synthesize_phrases(
                list(todo.values()), args.voice, args.model
            )
        for (name, words), pcm in zip(todo.items(), pieces):
            out = ROOT / f"assets/voice/{lang}/{name}.mp3"
            gemini_tts.save(pcm, str(out))
            print(f"  {out.relative_to(ROOT)}  “{words}”", file=sys.stderr)


if __name__ == "__main__":
    main()
