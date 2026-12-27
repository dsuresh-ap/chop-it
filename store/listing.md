# App Store listing

Copy each field into App Store Connect. `python3 tools/check_listing.py` checks the length limits.

## Name
Chop It: Calm Kids Cooking

## Subtitle
Cook a meal, feed a friend

## Promotional text
Six meals to make by hand, and a hungry friend waiting for each one. No ads, no purchases, no accounts. Works offline.

## Description
Pick a meal, choose what goes in it, and cook it step by step: wash, chop, stir, roll, bake and flip. Then feed it to a hungry bear, bunny or cat.

Chop It is a calm cooking game for young children. On the easy level there are no scores, no timers and no wrong answers. Every step can be done by tapping, so small hands can finish a whole meal on their own.

SIX MEALS
Soup, pizza, fruit salad, sandwich, pancakes and smoothie. On easy, children choose the ingredients and every combination works.

GENTLE BY DESIGN
• Soft colours, slow movement and one thing to do at a time
• One quiet tune and soft kitchen sounds, each easy to switch off
• No points, streaks, rewards or reminders to come back

ROOM TO GROW
When easy gets too easy, tap the chef's hats. On medium and hard, friends order what they want, the knife needs aiming, food can burn, and there is peeling, measuring, grating and seasoning. Ring the bell for a customer rush.

FOR PARENTS
• No ads, no purchases and no accounts
• No links in the game itself, only in the parents' corner
• Collects no data
• Works without the internet
• A parents' corner behind a grown-ups' question: difficulty, music, sounds, spoken words and an optional sleep time that ends play after a finished meal
• Follows the Reduce Motion setting

For iPad and iPhone. Spoken words are in English and start switched off.

## Keywords
toddler,preschool,pizza,pancakes,chef,kitchen,soup,smoothie,food,pretend,play,offline,quiet,recipe

## Support URL
https://github.com/dsuresh-ap/chop-it/blob/main/SUPPORT.md

## Privacy policy URL
https://github.com/dsuresh-ap/chop-it/blob/main/PRIVACY.md

## Copyright
2026 Dhananjay Suresh

## Notes for review
Chop It is a free, offline cooking game for the Kids category, ages 5 and under. No sign-in is needed.

How to play: tap any meal on the home screen, then tap the food or tool shown. If nothing is touched for 7 seconds, a hand shows where to tap. Every step can be finished by tapping. To leave a meal, tap the house at the top left twice.

Difficulty: tap the chef's hats on the home screen once to wake them, then tap the second or third hat. A bell then appears on the counter and opens the customer rush, where friends order several dishes at once.

Parents' corner: tap the two-person icon at the bottom left. The parental gate asks the adult to type three numbers written as words. It holds the settings, the full privacy policy and the credits. Its only two links open the project's GitHub page (the privacy policy and the issue tracker) and can be reached only after passing the gate. There are no purchases anywhere in the app.

Age range: the app calls the Declared Age Range API at launch only when requiredRegulatoryFeatures contains declaredAgeRangeRequired. The result is discarded. It is not used, stored or sent, and the game is the same for every age.

The app makes no network requests and contains no third-party code.

## Screenshots
Upload in number order. All are landscape PNG without transparency.

| Folder | Size | App Store Connect slot |
|---|---|---|
| `screenshots/ipad-13` | 2752 x 2064 | iPad 13-inch |
| `screenshots/iphone-large` | 2868 x 1320 | iPhone, large display |
| `screenshots/iphone-medium` | 2622 x 1206 | iPhone, medium display (the large set, scaled down) |
| `screenshots/iphone-duo-outer` | 2034 x 1398 | iPhone Duo, outer display |
| `screenshots/iphone-duo-inner` | 2853 x 2007 | iPhone Duo, inner display |

Both iPhone Duo sizes share one slot, which takes 10. Upload all seven inner ones, then `1-home`, `2-chop` and `7-rush` from outer.

## Header and search pictures
Made from the game's own art by `swift tools/make_store_art.swift store/creative`. Add `--guides` to outline Apple's safe area
while checking, but never upload those. Shown on iOS and iPadOS 27 or later.

| File | Size | App Store Connect slot |
|---|---|---|
| `creative/header.png` | 3840 x 1646 | Header |
| `creative/search.png` | 3840 x 2560 | Search Results |

## App previews
26 seconds of real play with the game's own music and sounds, filmed in the iOS Simulator. A pale ring marks each tap; it was added
for the video. Apple uses the same iPhone size for iPhone Duo. The picture shown before playing is the frame at 5 seconds.
The files are in App Store Connect and too large for git, so `store/previews/` is ignored.

| File | Size | App Store Connect slots |
|---|---|---|
| `previews/iphone.mp4` | 1920 x 886 | iPhone large, iPhone medium, iPhone Duo |
| `previews/ipad-13.mp4` | 1600 x 1200 | iPad 13-inch |
