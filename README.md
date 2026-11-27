# 밤하늘 노출실 / Night Sky Exposure

A compact Korean-language Godot 4.7.2 Web simulation. This is an **imaginary scoring model**, not astrophotography advice.

## Play

1. Start and adjust both settings in the tutorial.
2. On each of three skies, set aperture (1–3) and exposure (1–4). The live preview shows light, noise and trails; shoot to reveal a scored film card.
3. You have up to three shots per sky. A score of at least 70 on **each** sky completes the album. You can move on after a qualifying photo or after using all three shots. The final screen shows your album and best score.
4. Mouse/touch: on-screen controls. Keyboard: Left/Right aperture, Up/Down exposure, Enter/Space shutter, N next sky. The interface scrolls on narrow screens.

Progress and best score are saved locally in Godot `user://night_sky_save.json` (browser storage on Web). Restart begins a new run while preserving the best score.

## Build and test

```sh
godot --headless --editor --path . --import
godot --headless --path . --script tests/test_model.gd
godot --headless --path . --script tests/test_ui.gd
godot --headless --path . --export-release Web docs/index.html
python3 scripts/package_web.py
python3 -m http.server 8765 --directory docs
```

Visit `http://localhost:8765/` after serving; opening `docs/index.html` as a `file://` page will not load the WebAssembly bundle. No external APIs or network calls are used by the game. See `ASSETS.md` for art, sound and font provenance.
