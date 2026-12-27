# Contributing

Please read the **calm rules** in [docs/PLAN.md](docs/PLAN.md) first. They are requirements, not suggestions.

## Add a meal
1. Add a case and its steps to `Core/Recipe.swift`.
2. Draw a `card_<name>` picture, following [docs/ART.md](docs/ART.md), and install it with `tools/add_art.py`.
3. If it needs a new kind of dish, add it to `DishKind` and `DishNode`.

## Add a mini game
Copy `Stations/ChopStation.swift`, add a case to `Step`, and return it from `Station.make`.
`hintPoint` must always be the next place to tap: tapping it again and again has to finish the step,
at every level. Numbers that depend on the level go in `Core/Difficulty.swift`; easy must stay calm.
Set `watcherSpot` to a free place for the friend who watches, clear of everything that is tapped.

## Debug shortcuts (Debug builds, scheme launch arguments)
- `-recipe pizza` opens a meal, `-recipe rush` the customer rush
- `-station 3` starts at its fourth step
- `-autoplay YES` plays by tapping only `hintPoint`
- `-difficulty hard` plays at that level (`easy`, `medium` or `hard`)
- `-speed 4` runs the whole game faster, to check a meal with autoplay quickly
- `-asleep YES -sleepMinutes 10` opens on the sleeping kitchen

## Audio
```bash
python3 tools/make_audio.py "chopit iOS/Audio"
```
Needs `numpy` and `ffmpeg`.

## Tests
```bash
xcodebuild test -scheme "chopit iOS" -destination "platform=iOS Simulator,name=iPad (A16)"
```
