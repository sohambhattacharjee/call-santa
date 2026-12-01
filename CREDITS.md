# Credits and media license

## Bundled recordings

Credit **Call Santa contributors** for the dialogue scripts, generated character performances and new instrumental recordings, available under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Keep this credit and the license link with copies and indicate changes. Commercial redistribution is permitted. The code and artwork use the [MIT license](LICENSE).

Pip and Santa are fictional characters. Their clips were synthesized offline with [Piper](https://github.com/OHF-Voice/piper1-gpl) using Michael Hansen / Rhasspy's [English LibriTTS-R medium voice model](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/libritts_r/medium/MODEL_CARD). Its training data includes [LibriTTS-R, by Kohei Saeki and collaborators](https://www.openslr.org/141/), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Only rendered recordings ship in the app.

The arrangements draw on the traditional melodies of *Deck the Halls*, *The First Noel*, *O Christmas Tree*, and James Lord Pierpont's *Jingle Bells*. Original note scores, instruments, percussion and mixing are in `Tools/render_music.py`. All four tracks are synthesized from that source.

## Regenerate the audio

The WAVs are checked in. Xcode needs no voice model, account, Python installation or API key to build the app. For content authors, use a Python virtual environment with Piper 1.3.0 and NumPy 1.26.4. Download the model and adjacent JSON configuration from the model directory above. The published clips used model SHA-256 `10bb85e071d616fcf4071f369f1799d0491492ab3c5d552ec19fb548fac13195` and configuration SHA-256 `b471dc60d2d8335e819c393d196d6fbf792817f40051257b269878505bc9afb3`.

```sh
python Tools/render_voices.py /path/to/en_US-libritts_r-medium.onnx
python Tools/render_music.py
python Checks/media.py
```

Keep the configuration beside the model as `en_US-libritts_r-medium.onnx.json`. Regeneration can vary slightly with the speech engine. Any replacement voices, music, samples or illustrations must have redistribution terms compatible with commercial forks.
