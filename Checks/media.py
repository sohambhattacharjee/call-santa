"""Check the exact set of English clips and that every bundled WAV decodes."""
import json
import wave
from pathlib import Path

media = Path("App/Media")
concert = json.loads((media / "concert.json").read_text())
expected = set(concert["lines"])
expected.update(q["id"] for q in concert["questions"])
for song in concert["songs"]:
    expected.update({prefix + song["id"] for prefix in ("song-", "intro-")})
assert expected == {p.stem for p in media.glob("*.wav")}
for name in expected:
    with wave.open(str(media / (name + ".wav"))) as wav:
        data = wav.readframes(wav.getnframes())
        assert len(data) == wav.getnframes() * wav.getsampwidth() * wav.getnchannels()
        assert wav.getnframes() > wav.getframerate() and any(data)
print(f"Checked {len(expected)} bundled recordings.")
