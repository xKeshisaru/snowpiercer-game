# Last Car Idle

Original idle-game prototype for Godot 4, inspired by the high-level premise of *Snowpiercer*. It uses original characters, art, and text and is not affiliated with the book or film.

## Run

Open `project.godot` in Godot 4.2 or newer and press F5.

## Gameplay

Fuel is produced automatically. Spend it on upgrades to increase production:

- **Furnace:** +1 fuel per second per level
- **Boiler:** +3 fuel per second per level
- **Heat exchanger:** +20% total production per level

Upgrade costs increase with each level. The lifetime-fuel bar shows progress toward a 1,000-fuel milestone, but the game continues afterward.

## Controls

- **Mouse:** click an upgrade
- **1 / 2 / 3:** buy furnace, boiler, or heat exchanger
- **Shift+R:** reset progress

## Saving and offline progress

Progress saves automatically every five seconds and when the game closes. When you return, offline production is calculated up to a maximum of eight hours.

## Project structure

- `scenes/Main.tscn` — main scene
- `scripts/Main.gd` — idle gameplay, saving, and procedural drawing

No external assets or plugins are required.
