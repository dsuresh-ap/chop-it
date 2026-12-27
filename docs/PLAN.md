# Chop It: plan

A calm, free, offline, ad-free cooking game for children aged 2 to 4, on iPad and iPhone.
Status: v1 plan. The "Review changes" section at the end records what the plan review altered.

## 1. What the research says

| Finding | Source | What we do about it |
|---|---|---|
| Under-3s mostly tap (71%), some drag (41%), few swipe (20%) or pinch (10%) (parent report). | Cristia & Seidl 2015, via [Bedford 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4969291) | Tap and drag only. **Every step can be finished by tapping alone.** No pinch, rotate or required long hold. |
| Dragging is the hardest of the common gestures. Extra fingers and stray touches are normal at 2 and fade by 3. | [Courage 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC8200401) | Large targets, generous snapping, a dropped item glides home, resting palms and extra fingers never block play. |
| Sounds and animation unrelated to the task encourage aimless tapping and hurt learning. | [Russo-Johnson 2017](https://pmc.ncbi.nlm.nih.gov/articles/PMC5388766) and work it cites | Only the thing the child is acting on moves or makes a sound. No decorative hotspots. |
| Kids' apps lean on sparkles, cheers, fireworks, stickers and prompts to keep children playing. | [The Conversation, 2022](https://theconversation.edu.au/3-ways-app-developers-keep-kids-glued-to-the-screen-and-what-to-do-about-it-191672) | No points, stars, streaks, confetti, unlocks, timers or notifications. The payoff is a friend eating the meal. |
| Rapid-fire pacing is harder for young children to process. | [AAP Q&A](https://www.aap.org/en/patient-care/media-and-children/center-of-excellence-on-social-media-and-youth-mental-health/qa-portal/qa-portal-library/qa-portal-library-questions/screening-and-selecting-appropriate-content/) | One activity on screen at a time, slow eased movement, no camera moves. Music is slow, quiet and can be switched off. |
| Popular toddler cooking games are open-ended: pick any food, prepare it, feed a character, no wrong answers. | [Toca Kitchen 2 review](https://www.commonsensemedia.org/app-reviews/toca-kitchen-2) | The child chooses the ingredients, and every combination works. |

We found no good study on colour saturation or target sizes for this age, so the muted palette and
the size rules below are design judgement, to be checked by watching real children play.

### Platform facts that shaped the tech
- **Image Playground cannot generate our art from code.** Apple [discontinued `ImageCreator`](https://developer.apple.com/news/?id=dz9wvq0r) in the iOS 27 generation; only a user-facing sheet remains.
- **Apple emoji are a poor base for game art.** App Review guidelines 5.2.5 and 4.5.6 restrict using the artwork, and [apps have been rejected](https://blog.emojipedia.org/apples-emoji-crackdown/).
- **Kids Category** ([guideline 1.3](https://developer.apple.com/app-store/review/guidelines/)): no outbound links or purchases outside a parental gate, no third-party ads or analytics. A privacy policy is required, in the store listing and in the app.

## 2. The game

**Loop (about 2 to 4 minutes):** home (six picture cards) → a few hands-on steps → a friend eats the meal → home.

| Meal | Steps |
|---|---|
| Soup | choose 3 vegetables → wash → chop → stir in the pot → serve |
| Fruit salad | choose 3 fruits → wash → chop → stir in the bowl → serve |
| Pizza | choose 2 toppings → chop → roll dough (sauce goes on by itself) → add toppings → bake → serve |
| Sandwich | choose 3 fillings → chop → stack → serve |
| Smoothie | choose 2 fruits → chop → blend → serve |
| Pancakes | crack eggs → stir batter → pour and flip → maple syrup → add toppings → serve |

### Mini games

| Station | Drag way | Tap way | Done when |
|---|---|---|---|
| Choose | drag food to the basket | tap food | N foods picked |
| Wash | rub the food | each tap clears the nearest mud | about 80% clean, the rest fades by itself |
| Chop | pull the knife down through the food | tap the food | 3 cuts per food |
| Stir | move the spoon around | tap the pot | about 5 turns' worth of movement |
| Crack | drag the egg to the bowl | tap the egg twice | all eggs in |
| Roll | push the rolling pin | tap the dough | dough is round |
| Top | drag pieces onto the food | tap a piece in the tray | after 4 pieces the next object (oven or friend) appears to tap; moves on by itself at 10 |
| Bake | drag the pizza into the oven | one tap puts it in | about 5 s glow, then one tap takes it out |
| Flip | drag the batter jug over the pan, then the spatula to the pancake | tap the jug, then the spatula (or the pan both times) | 3 pancakes cooked |
| Syrup | move the bottle over the pancakes | each tap covers one place | the top pancake is covered |
| Blend | drag fruit in | tap fruit, then tap the button | 3 presses, about 1.3 s each, no holding |
| Stack | drag fillings onto the bread | tap a filling | all fillings on, lid goes on |
| Serve | drag a spoonful to the friend | tap anywhere on the dish or friend | 4 bites |

### Difficulty
Easy is the game described above, and the default. Medium and hard are for older children and break rule 1 on purpose:
there are wrong choices and things to time. They keep the rest. There is still no fail state: a wrong pick gets a small
shake, burnt food is made again, and every step can still be finished by tapping. All the numbers are in
`Core/Difficulty.swift`. A meal keeps the level it started with.

| Station | Medium | Hard |
|---|---|---|
| Choose | the friend's card shows which foods to pick | one food is crossed out (an allergy) and one place is free: anything but that. The card goes blank after 4 s; tap it to look again |
| Wash | two taps for each spot of mud | three taps, and it has to be really clean |
| Peel (soup, salad, sandwich, smoothie) | three strokes for each food with a skin | five strokes |
| Chop | four cuts, the knife swings and must be near the dashed line | five cuts, faster and closer |
| Measure (soup, pancakes, smoothie) | pour, and stop at the green line; too much is tipped out | faster, a thinner line, and flour as well as milk for pancakes |
| Stir | six rounds, one change of direction, shown by an arrow | eight rounds, three changes |
| Simmer (soup) | not there | turn the flame up and down to stay in the green for 8 s |
| Season (soup) | herbs as on the card, then the friend tastes | salt and herbs, and the card goes blank. Too much makes a hot face, and water takes it out |
| Crack | three eggs, shell falls in once and has to come out | four eggs, shell every time |
| Roll | up and down, then side to side | the same twice |
| Top | five toppings from the card | eight, one after the other as on the card |
| Syrup (pancakes) | five places to cover (three on easy) | seven |
| Grate (pizza) | five places to cover with cheese | eight |
| Bake | burns after 6 s | burns after 3.5 s |
| Flip | burns after 5 s | four pancakes, burns after 3 s, both sides need watching |
| Blend | four presses, only while the marker is in the green | five presses, faster and narrower |
| Stack | fillings in the order on the card | the card goes blank after 4 s |
| Serve | no change: the meal is always a calm ending | no change |

**Customer rush.** On medium and hard a bell stands on the home counter. Friends sit down and order at the same time:
tap a dish on the menu to cook it, tap it again when it is ready to hand it over. Medium has five friends, two at a
time, with one dish each. Hard has eight, three at a time, with up to two dishes each, and a dish burns after 8 s.
Nobody ever gives up and leaves.

With Reduce Motion on, nothing swings, so the knife and the blender only ask for more cuts and presses.

The level is set with the chef's hats on the home screen (two taps, like the home button, so a small hand does not
change it by accident) or in the parents' corner.

### The watching friend
The friend the meal is for is there from the first step: on the counter, or on a small shelf when the tools are seen
from above. The friend blinks, breathes, leans towards the cooking, and is delighted when a step is done or when
tapped. Steps where a friend already has a part (serving, seasoning, the rush, and every step with an order card) have
no second one. Each station says where with `watcherSpot`.

### Calm rules (these are requirements)
1. No fail state, no timers the child can see, no "wrong" sound or buzzer. On easy, no wrong answers and nothing to time.
2. Nothing flashes. Nothing moves faster than it needs to; default movement 0.35 to 0.6 s, ease in and out.
3. Friends breathe, blink, and tilt their head now and then, all small and slow (`GuestNode`). Apart from them, at most
   one idle thing moves at a time. Backgrounds never animate.
4. Muted, warm palette. No pure white, pure black, or fully saturated colour.
5. Sounds are short, soft, synthesised wood and water tones. Music is one slow kalimba tune at 69 bpm, quieter than
   the effects, ducked while a word is spoken. The kitchen radio on the home screen turns it on and off.
6. After 7 s without touch, one quiet hint: a translucent hand shows where to tap once, then waits longer.
7. Touch targets at least 150 scene units (about 78 pt on iPhone, 150 pt on iPad, both landscape). The home button is exempt on purpose.
8. No text the child must read. Food names may be spoken, one word at a time.
9. The home button is small, in a corner, and needs two taps so it is not hit by accident.
10. Reduce Motion replaces slides and hints with fades. Friends then only blink.

### Parents' corner
Behind a gate that needs reading ("Type the numbers: four, nine, two", random each time; a voice asks the child
to fetch a grown-up). Contains the difficulty, music on/off, sound on/off, spoken
words on/off (off at first), an optional gentle ending ("after 10 or 20 minutes, the kitchen goes to sleep once
the meal is finished"), a tip about Guided Access, the privacy policy text with links to
the project's GitHub page, and credits. Those are the only links out.

## 3. Technology

| Need | Choice | Why |
|---|---|---|
| Game engine | **SpriteKit** (the template already in the repo) | Not deprecated, no dependencies, direct access to every touch, which matters for palms and extra fingers |
| Parents' screen | **SwiftUI** in a hosting controller | Standard accessible controls |
| Art | **Hand-written SVG files** in the asset catalogue | Original so MIT-licensable, rasterised once at the exact size needed, editable by contributors in any vector tool |
| Chopping | Sub-rect `SKTexture`s cut from the whole food | The cut follows the real picture; only the small diced `piece_` art is extra |
| Music and effects | Composed in code by `tools/make_audio.py`, played with **AVAudioPlayer** | Original, so no licences; `.ambient` session respects the silent switch |
| Speech | **AVSpeechSynthesizer** | On-device, offline |
| Touch feel | `UIImpactFeedbackGenerator`, soft | iPhone only; does nothing on iPad |
| Tests | **Swift Testing** target | Recipe flow, slicing maths, settings, art present |
| Minimum OS | **iOS/iPadOS 18** | Children often get the older iPad |

Considered and left out:
- **Generative AI at run time** (Foundation Models, Image Playground sheet): unpredictable output for toddlers, needs recent hardware, adds nothing to chopping a carrot.
- **ARKit / RealityKit**: asks a 2-year-old to hold and aim a tablet.
- **Analytics, accounts, iCloud, Game Center**: nothing is collected. 

## 4. Architecture

```
chopit iOS/
  App/         AppDelegate, SceneDelegate, GameViewController
  Core/        Food, Recipe, MealState, Difficulty, Palette, Settings, Slicing   (no SpriteKit where possible)
  Engine/      StationNode (base), KitchenScene, Backdrop, Art, Draggable, DishNode, GuestNode, OrderCard, SoundPlayer, Speaker
  Stations/    one file per mini game
  Home/        home screen and the sleeping kitchen
  Parents/     gate and settings (SwiftUI)
  Art.xcassets SVGs, named food_<id>, piece_<id>, tool_<id>, dish_<id>, guest_<id>_<mood>, card_<id>
```

- **Canvas:** the scene is `.resizeFill` with one `world` node scaled to fit a centred 1024 x 768 area, origin in the
  middle; wider or taller windows just show more wall and counter. Stations only lay out inside that area, so every
  device and iPad window size works and resizing never restarts a step. iPhone is landscape only, but an open iPhone Duo
  turns it upright like an iPad. On its closed screen the area moves aside to leave the camera and home button a strip.
- **`StationNode`** is the base class: `begin()`, `tapped(at:)`, `rubbed(from:to:)`, `hintPoint`, `finish()`,
  plus shared `Draggable`s. It routes every touch, ignores extra fingers on a held item, treats a wobbly tap as a tap,
  owns idle hints and guarantees `finish()` fires once.
- **`hintPoint`** is always the next place to tap. Debug autoplay (`-autoplay YES`) taps it repeatedly, which proves
  that each meal can be finished by tapping alone.
- **`MealState`** travels between stations (chosen foods, placed toppings), so the dish the child made is the
  dish that gets eaten.
- **`Recipe`** is plain data: a list of `Step`s. A new meal is a few lines plus art.

## 5. Work split
1. Foundation: project settings, Core, Engine, one reference station (Chop).
2. In parallel: food art; scenery, tools and guests art; stations A (Choose, Wash, Stir, Crack, Blend);
   stations B (Roll, Top, Bake, Flip, Stack, Serve); home, parents' corner and sleepy ending.
3. Integrate, unit test, play every meal on iPad and iPhone simulators, tune.
4. README, LICENSE (MIT), PRIVACY.md, CONTRIBUTING.

## 6. Later, not in v1
Recorded human voice, more meals, localisation, App Store listing.

## 7. Review changes
An agent reviewed this plan as a toddler UX specialist, a SpriteKit engineer and an App Store reviewer.
Adopted: true tap-only path for every step, no tick button, sauce step merged into rolling, window and orientation
policy, slicing outside texture atlases, exact-size SVG rasterising, shared touch router and `Draggable`, a frozen art
list with placeholders, a debug shortcut to any step, iOS 18 minimum, kitchen-coloured launch screen, privacy manifest,
random gate digits, app icon, deferred screen-edge gestures, `.gitignore`.

Not adopted: cutting the first release to three meals (all six share the same steps).

Changed after owner feedback: background music added, and the template's empty tvOS and macOS targets removed.

**First real test:** ten minutes of watching the children play once the first version runs.
