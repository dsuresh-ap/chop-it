# Chop It

A calm cooking game for children aged 2 to 4, for iPad and iPhone. Free, offline, no ads, no tracking.

Pick a meal, choose the ingredients, wash, chop, stir, bake, and feed a hungry friend. There are no scores,
no timers and no wrong answers, and every step can be done by tapping.

For older children, tap the chef's hats on the home screen to choose **medium** or **hard**: friends order what they
want, the knife needs aiming, food can burn, and there is peeling, measuring, grating and seasoning. Ring the bell on
the counter for a **customer rush**. What changes in each game: [docs/PLAN.md](docs/PLAN.md#difficulty).

| | |
|---|---|
| ![Six meals on kitchen shelves](docs/images/home.png) | ![Chopping a mushroom on a board](docs/images/chop.png) |
| ![A pizza baking in the oven](docs/images/bake.png) | ![A cat waiting to be fed pizza](docs/images/serve.png) |

**Meals:** soup, pizza, fruit salad, sandwich, pancakes, smoothie.

## Run it
Open `chopit.xcodeproj` in Xcode 27 or later, choose the **chopit iOS** scheme and an iPad, and press Run.
Needs iOS or iPadOS 18 or later. There are no packages to install. To run on your own device, pick your team under
Signing & Capabilities.

For small hands, turn on **Guided Access** (Settings, Accessibility) to keep them inside the game.

## How it is made
| | |
|---|---|
| Game | SpriteKit |
| Parents' corner | SwiftUI |
| Pictures | Original SVG files, written as code, in `chopit iOS/Art.xcassets`, guide in [docs/ART.md](docs/ART.md) |
| Music and sounds | Composed in code by [tools/make_audio.py](tools/make_audio.py) |
| Spoken words | On-device speech |

Why it is built this way, with the research behind it: [docs/PLAN.md](docs/PLAN.md). App Store checklist: [docs/RELEASE.md](docs/RELEASE.md),
listing: [store/listing.md](store/listing.md).

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md). Help: [SUPPORT.md](SUPPORT.md). Privacy: [PRIVACY.md](PRIVACY.md). Licence: [MIT](LICENSE), including art and audio.
