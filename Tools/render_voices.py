"""Render the bundled English dialogue with Piper 1.3.0 and LibriTTS-R medium.
Usage: python Tools/render_voices.py /path/to/model.onnx (config alongside).
Only the authoring machine needs Piper, the model..
"""
import json
import sys
import wave
from pathlib import Path

from piper import PiperVoice
from piper.config import SynthesisConfig

media = Path(__file__).resolve().parents[1] / "App" / "Media"
concert = json.loads((media / "concert.json").read_text())
voice = PiperVoice.load(sys.argv[1])
lines = dict(concert["lines"])
lines.update({q["id"]: q["text"] for q in concert["questions"]})
lines.update({"intro-" + song["id"]: song["intro"] for song in concert["songs"]})
for key, line in lines.items():
    elf = key == "elf"
    config = SynthesisConfig(speaker_id=1 if elf else 5,
                             length_scale=0.94 if elf else 1.06, volume=0.90)
    source = media / (key + ".wav")
    with wave.open(str(source), "wb") as wav:
        voice.synthesize_wav(line, wav, syn_config=config)
