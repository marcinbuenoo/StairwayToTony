# STAIRWAY TO TONY

Stairway to Tony is a 2D **precision platformer** made in Godot. It is my first game, and I hope it turns out to be a good one.

You play as Tony, a dog who wakes up in a strange place after being hit by a strong light. Each challenge brings back memories of his life, until he reaches the "dogs' heaven". Gameplay references: Mario, Celeste and Super Meat Boy.

> **Status:** early prototype. The movement, death and checkpoint systems work, and there is a single test level (`scenes/teste.tscn`).

## How to run

1. Install [Godot 4](https://godotengine.org/download) (the project was last saved with 4.8).
2. Open `project.godot` from the Godot project manager.
3. Press **F5** to run the test level.

## Controls

| Action | Key |
|---|---|
| Move left / right | `A` / `D` |
| Jump (hold for a higher jump) | `Space` |
| Run (hold while moving) | `Shift` |
| Dash | `J` in the air |
| Wall jump | `Space` in the air, touching a wall |
| Restart at the last checkpoint | `R` |

## What works so far

- **Movement:** acceleration and friction on the ground, with a jump that is 3 tiles high.
- **Run:** hold `Shift` for a higher top speed (160 instead of 100), with a separate, lower friction in the air.
- **Dash:** air only. `J` launches Tony for 0.15 s in the pressed direction (or the one he is facing), with no gravity or friction. One dash per jump, recharged when he touches the ground. Starting a dash cancels any remaining coyote time and wall jump lock.
- **Wall jump:** pressing jump in the air while touching a wall throws Tony up and away from it. Horizontal control is locked for 0.15 s so the push is not cancelled right away. It uses the jump buffer, so a press just before touching the wall (or near the end of a dash) still counts.
- **Precise jump:** variable height (release early for a short jump), coyote time (0.1 s), jump buffer (0.1 s) and faster falling than rising.
- **Death and checkpoints:** spikes kill Tony, `R` restarts, and a checkpoint updates the return point.
- **Animations by state:** stop, walk, jump and fall. Jump and fall already have their own frames. Stop and walk still use the first sprites.
- **Display:** 320 × 180 viewport with integer scaling (window of 1280 × 720). The screen shows 20 × 11 tiles of 16 px.

## Project structure

```
/StairwayToTony
|-- project.godot
|-- art/                  Aseprite source files (ignored by Godot through .gdignore)
|-- assets/
|   |-- sprites/
|       |-- player/       Tony's frames (32 x 32 px)
|       |-- floors/       Tileset and test tiles
|       |-- enviroment/
|       |-- ui/
|-- scenes/
|   |-- player/           Player scene and script (movement, jump, dash, wall jump, death)
|   |-- hazards/          Spike
|   |-- checkpoint/       Checkpoint
|   |-- teste.tscn        Test level
|-- documentacao/         Game Design Document (GDD)
|-- .gitignore
```

## Documentation

The Game Design Document is in `documentacao/`:

- `StairwayToTonyGDD.docx`: version 1.0, from when the game was planned as a top-down Sokoban puzzle.
- `StairwayToTonyGDD_v1.1.docx`: updated for the precision platformer. The level goal, number of levels, enemies and items are still to be defined.

## Roadmap

- [ ] Final sprites for walk and stop, and a better pose for fall.
- [ ] Art for the spike and the checkpoint, which are placeholders for now.
- [x] Run, dash and wall jump.
- [ ] Ability system: the player chooses which abilities or items to use, depending on the level or obstacle (design decision made, not built yet).
- [ ] Define the goal of each level and build the first real levels.
- [ ] Sound and music.

## Art

Sprites are made in Aseprite at 32 x 32 px. The target palette has 6 colors (the fall frame still has a few extra shades to clean up):

`#f8f6ef` `#ede9e0` `#d9ccba` `#c4b5a3` `#a4d2e1` `#3b3b3b`
