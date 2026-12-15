#!/usr/bin/env python3
"""Writes the breathing voice guide's clips — assets/voice/<lang>/<step>.mp3
— with Gemini TTS, from the step words in the ARB files, so the clips
always say what the screen shows. Re-run after changing those words:

    GEMINI_API_KEY=... python3 tool/gen_breathing_voice.py [--voice NAME]

Existing clips are kept (a run cut short by the free tier's daily quota
just resumes); --force redoes them all, e.g. after changing the voice.

See tool/gemini_tts.py for the key, voice and style.
"""

import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gemini_tts  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Clip file name → ARB key of the word the session screen shows.
STEPS = {
    "inhale": "breathingPhaseInhale",
    "hold": "breathingPhaseHold",
    "exhale": "breathingPhaseExhale",
    "rest": "breathingPhaseRest",
}
LANGUAGES = ["en", "id"]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--voice", default=gemini_tts.DEFAULT_VOICE)
    parser.add_argument("--style", default=gemini_tts.DEFAULT_STYLE)
    parser.add_argument("--model")
    parser.add_argument(
        "--force", action="store_true", help="redo clips that already exist"
    )
    args = parser.parse_args()

    model = args.model or gemini_tts.pick_model()
    print(f"{model}, voice {args.voice}", file=sys.stderr)
    for lang in LANGUAGES:
        arb = json.loads((ROOT / f"lib/l10n/app_{lang}.arb").read_text())
        for step, key in STEPS.items():
            out = ROOT / f"assets/voice/{lang}/{step}.mp3"
            # Skipped, so a run cut short by the daily quota resumes.
            if out.exists() and not args.force:
                print(f"  {out.relative_to(ROOT)}  (exists)", file=sys.stderr)
                continue
            pcm = gemini_tts.synthesize_pcm(arb[key], args.voice, args.style, model)
            gemini_tts.save(pcm, str(out))
            print(f"  {out.relative_to(ROOT)}  “{arb[key]}”", file=sys.stderr)


if __name__ == "__main__":
    main()
