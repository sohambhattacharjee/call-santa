# Credits and media license

## Bundled recordings

Credit **Call Santa contributors** for the dialogue scripts, generated character performances and new instrumental recordings, available under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Keep this credit and the license link with copies and indicate changes. Commercial redistribution is permitted. The code and artwork use the [MIT license](LICENSE).

Pip and Santa are fictional characters. Pip uses the Aiden speaker with a bright switchboard delivery. Santa uses the lower Uncle_Fu speaker throughout the call. The contributors generated both performances locally with [Qwen3-TTS CustomVoice](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice) and the [four-bit MLX conversion](https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-CustomVoice-4bit/tree/f35faf19b0cc2160865af64ecf0f22f83d335135). The model is released under Apache 2.0. The app includes the finished WAVs.

The arrangements draw on the traditional melodies of *Deck the Halls*, *The First Noel*, *O Christmas Tree*, and James Lord Pierpont's *Jingle Bells*. Original note scores, instruments, percussion and mixing are in `Tools/render_music.py`. All four tracks are synthesized from that source.

## Regenerate the audio

The WAVs are checked in, so Xcode can build the app offline. To render dialogue on an Apple Silicon Mac, create a Python 3.12 virtual environment and run the following commands from the repository root. The model download is about 2.3 GB. After that, synthesis runs locally.

```sh
python -m pip install 'mlx-audio[tts]==0.6.9'
hf download mlx-community/Qwen3-TTS-12Hz-1.7B-CustomVoice-4bit --revision f35faf19b0cc2160865af64ecf0f22f83d335135 --local-dir /tmp/call-santa-model
HF_HUB_OFFLINE=1 python Tools/render_voices.py /tmp/call-santa-model /tmp/call-santa-dialogue
```

Use `--only elf hello` to audition the handoff. Listen to the takes, copy the approved WAVs into `App/Media/`, and run `python Checks/media.py`. Generation uses a fixed seed for each clip. The exact waveform can vary with the runtime and hardware. Instrumental music can be rendered separately with `python Tools/render_music.py` and NumPy. Replacement recordings should include terms that permit commercial forks.
