"""Render Call Santa's English dialogue with Qwen3-TTS on an Apple Silicon Mac."""
import argparse
import json
import zlib
from pathlib import Path

import mlx.core as mx
import numpy as np
import soundfile as sf
from mlx_audio.tts.utils import load_model


MEDIA = Path(__file__).resolve().parents[1] / "App" / "Media"
PIP = (
    "Aiden",
    "Play Pip, a cheerful adult workshop elf answering an old telephone. Speak in a "
    "light, bright, higher register with a quick, bouncy rhythm. Smile as you answer, "
    "then call across the room for Santa. Speak clear conversational American English.",
)
SANTA = (
    "Uncle_Fu",
    "Play Santa Claus speaking to one child at the North Pole. Use an older man's deep, "
    "resonant bass-baritone, a warm smile and an easy, unhurried pace. Speak natural "
    "conversational English. Give each choice its own beat so the child can answer.",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path, help="Local Qwen3-TTS 1.7B CustomVoice MLX directory")
    parser.add_argument("output", type=Path, help="Directory for rendered dialogue WAVs")
    parser.add_argument("--only", nargs="+", metavar="CLIP", help="Render selected clip IDs")
    args = parser.parse_args()

    concert = json.loads((MEDIA / "concert.json").read_text())
    lines = dict(concert["lines"])
    lines.update((q["id"], q["text"]) for q in concert["questions"])
    lines.update(("intro-" + song["id"], song["intro"]) for song in concert["songs"])
    clips = args.only or list(lines)
    if unknown := set(clips).difference(lines):
        parser.error("Unknown clip IDs: " + ", ".join(sorted(unknown)))
    if not args.model.is_dir():
        parser.error("Download the model first and supply its local directory.")

    args.output.mkdir(parents=True, exist_ok=True)
    model = load_model(str(args.model.resolve()))
    for clip in clips:
        speaker, direction = PIP if clip == "elf" else SANTA
        mx.random.seed(zlib.crc32(clip.encode()))
        result, = model.generate_custom_voice(
            text=lines[clip], language="English", speaker=speaker, instruct=direction,
            temperature=0.75, max_tokens=300,
        )
        samples = np.asarray(result.audio).reshape(-1)
        if not np.isfinite(samples).all() or not samples.size or np.max(np.abs(samples)) <= 0.012:
            raise ValueError(f"Empty or invalid recording for {clip}")
        # Match dialogue levels while keeping headroom for the loudest syllable.
        active = samples[np.abs(samples) > 0.012]
        rms = float(np.sqrt(np.mean(active ** 2)))
        gain = min(0.13 / rms, 0.90 / float(np.max(np.abs(samples))))
        dest = args.output / (clip + ".wav")
        temp = dest.with_suffix(".tmp")
        sf.write(temp, samples * gain, result.sample_rate, subtype="PCM_16", format="WAV")
        temp.replace(dest)
        print(f"{dest.name}: {samples.size / result.sample_rate:.1f}s ({speaker})", flush=True)


if __name__ == "__main__":
    main()
