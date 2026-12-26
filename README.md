# Hedgehog

A small platformer made to try out Godot.

**[Play in the browser](https://cedoor.github.io/godot-platformer/)**

A hedgehog runs, jumps, collects acorns, squashes snails and reaches the flag.

## Play

Open `project.godot` with Godot 4.8 and press **F5**.

- Arrow keys or A/D to move; space, up arrow or W to jump. Tap for a shorter jump.
- Controllers work too. Touch devices get on-screen buttons.

## Change things

- **Level:** `levels/level1.txt`, one letter per tile. The legend is at the top of `scripts/game.gd`.
- **Speed and jump:** open `scenes/hedgehog.tscn`, select Hedgehog and look at the Inspector.
- **Art:** it is made in code. Edit `tools/make_art.gd`, then run:

```
godot --headless --script res://tools/make_art.gd
```

## Test

Checks jumping, blocks, snails and falls, then plays the level by itself up to the flag. Open the project at least once first, then run:

```
godot --headless --fixed-fps 60 --script res://tests/test_game.gd
```

## Web build

```
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
python3 -m http.server -d build/web
```

Then open http://localhost:8000. On every push to `main`, CI tests the game, exports it and publishes it to GitHub Pages.
