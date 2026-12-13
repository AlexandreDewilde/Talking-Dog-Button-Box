#!/usr/bin/env python3
"""
Optional helper: generates voice clips via the ElevenLabs TTS API, saves them
as 16 kHz mono 16-bit WAV files in `audio/`, and rebuilds `firmware/src/sounds.h`.

Requires an API key in `.env`:
  ELEVENLABS_API_KEY=sk_...

You do NOT need ElevenLabs to use this project: record your own voice on your
phone or in Audacity and run `scripts/wav_to_header.py` directly.
"""

import argparse
import json
import os
import subprocess
import sys
import urllib.request
import wave
from pathlib import Path

DEFAULT_VOICE_ID = "XB0fDUnXU5powFXDhCwa"
DEFAULT_PHRASES = {
    "carton": "I want a cream carton!",
    "hungry": "I'm hungry!",
    "walk": "Let's go for a walk!",
    "gowee": "Go wee!",
}


def load_dotenv(env_path: Path) -> None:
    if not env_path.is_file():
        return
    for line in env_path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def tts_to_wav(api_key: str, voice_id: str, text: str, out_wav: Path) -> None:
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{voice_id}?output_format=pcm_16000"
    payload = json.dumps({
        "text": text,
        "model_id": "eleven_multilingual_v2",
        "voice_settings": {
            "stability": 0.5,
            "similarity_boost": 0.8,
            "style": 0.4,
        },
    }).encode("utf-8")

    req = urllib.request.Request(
        url,
        data=payload,
        headers={
            "xi-api-key": api_key,
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        pcm = resp.read()

    out_wav.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(out_wav), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(16000)
        wf.writeframes(pcm)


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    load_dotenv(root / ".env")

    parser = argparse.ArgumentParser(description="Generate voice clips using ElevenLabs TTS.")
    parser.add_argument("--voice-id", default=DEFAULT_VOICE_ID, help="ElevenLabs voice ID")
    parser.add_argument(
        "--phrase",
        action="append",
        metavar="NAME=TEXT",
        help="Phrase to synthesize (e.g. gowee='Go wee!'). Repeatable.",
    )
    parser.add_argument("--boost", type=float, default=3.0, help="Loudness compression for sounds.h")
    args = parser.parse_args()

    api_key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not api_key:
        print("Error: ELEVENLABS_API_KEY not found. Copy .env.example to .env.", file=sys.stderr)
        return 1

    phrases = dict(DEFAULT_PHRASES)
    if args.phrase:
        phrases = {}
        for item in args.phrase:
            if "=" not in item:
                print(f"Invalid format: '{item}' (expected NAME=TEXT)", file=sys.stderr)
                return 1
            k, v = item.split("=", 1)
            phrases[k.strip()] = v.strip()

    audio_dir = root / "audio"
    clip_args = []
    for key, text in phrases.items():
        out_wav = audio_dir / f"{key}.wav"
        print(f"Generating '{text}' -> {out_wav.relative_to(root)} ...")
        tts_to_wav(api_key, args.voice_id, text, out_wav)
        clip_args.extend(["--clip", f"sound_{key}={out_wav}"])

    cmd = [sys.executable, str(root / "scripts" / "wav_to_header.py"), "--boost", str(args.boost), *clip_args]
    return subprocess.run(cmd).returncode


if __name__ == "__main__":
    raise SystemExit(main())
