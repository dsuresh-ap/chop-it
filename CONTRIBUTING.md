# Contributing

Please read the **calm rules** in [docs/PLAN.md](docs/PLAN.md) first. They are requirements, not suggestions.

## Add a meal
1. Add a case and its steps to `Core/Recipe.swift`.
2. Draw a `card_<name>` picture, following [docs/ART.md](docs/ART.md), and install it with `tools/add_art.py`.
3. If it needs a new kind of dish, add it to `DishKind` and `DishNode`.

## Add a mini game
Copy `Stations/ChopStation.swift`, add a case to `Step`, and return it from `Station.make`.
`hintPoint` must always be the next place to tap: tapping it again and again has to finish the step.

## Debug shortcuts (Debug builds, scheme launch arguments)
- `-recipe pizza` opens a meal
- `-station 3` starts at its fourth step
- `-autoplay YES` plays by tapping only `hintPoint`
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
