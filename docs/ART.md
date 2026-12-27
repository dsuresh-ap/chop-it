# Art guide

Every picture is an original SVG, written as code, in `chopit iOS/Art.xcassets/<name>.imageset/`.

## Look
Felt and paper cut-outs in a sunlit kitchen: chunky rounded shapes, soft two-stop gradients, one lighter
highlight shape, one slightly darker shade shape. **No outlines around shapes** (thin inner details in `ink` or a darker
tint are fine). Friendly and simple enough for a 2-year-old to name at a glance. Light comes from the top left.

- Muted colours only. Nothing brighter or more saturated than the palette. No pure white (`#FAF4E8` instead) or black (`#5B4A42`).
- Foods have no faces. Only guests have faces: small dot eyes, soft cheeks.
- No drop shadows, except a flat ellipse of `#5B4A42` at 10% opacity under standing objects.

| wall | wallShade | counter | counterEdge | cream | ink | tomato |
|---|---|---|---|---|---|---|
| `#EFE6D8` | `#E3D7C5` | `#D9BF9C` | `#C2A27A` | `#FAF4E8` | `#5B4A42` | `#C9675A` |

| carrot | butter | leaf | sky | berry | dough |
|---|---|---|---|---|---|
| `#DB9A5E` | `#E8CB85` | `#8FA77A` | `#A9C3C9` | `#7E88AD` | `#EBD3A8` |

| tile | cloth | clothStripe | clothEdge |
|---|---|---|---|
| `#EBE1D1` | `#C9D2BD` | `#C1CBB3` | `#AFBBA0` |

**Point of view.** Things drawn from above sit on the gingham tablecloth, things drawn from the front stand on the
counter, and guests sit across the table. Never put a from-above bowl on the front-view counter: it looks like it floats.

## Technical rules
- Allowed: `path`, `circle`, `ellipse`, `rect`, `line`, `polygon`, `g`, `transform`, `linearGradient`, `radialGradient`, `opacity`, `stroke`.
- Not allowed (Apple's SVG renderer drops them): `filter`, `mask`, `clipPath`, `text`, `style`/CSS, `use`, `image`, `pattern`.
- Transparent background. `width`/`height` must equal the `viewBox` size below. Fill the box: at most 4% empty margin.
- `python3 tools/add_art.py NAME FILE.svg` checks a file and installs it.
- `swift tools/contact_sheet.swift OUT.png [name prefix ...]` renders installed art with Apple's renderer on the wall colour.

## Art list
Sizes are the viewBox. Stations rely on these names, sizes and anchors.

| Name | Size | Notes |
|---|---|---|
| `food_<id>` | 400x300 | Whole food lying on its side, spread across the width, since it is cut by vertical strokes at 28%, 50% and 72%. Round foods may leave side margins up to 12%. `lettuce` a small head, `cheese` a wedge, `blueberry` a cluster of about seven berries in a row or two, `broccoli` one floret on its side |
| `piece_<id>` | 160x160 | One cut piece seen from above: round slice for carrot, tomato, cucumber, banana, kiwi, orange; mushroom-shaped slice; pepper ring; cube for potato; small floret; torn leaf; square of cheese; heart-like strawberry half; apple wedge; two blueberries |
| ids | | tomato carrot potato mushroom pepper broccoli cucumber lettuce cheese strawberry banana apple orange blueberry kiwi |
| `card_<meal>` | 400x320 | Home picture: the finished meal, inviting, no frame. Meals: soup pizza salad sandwich pancakes smoothie |
| `guest_bear_body` | 400x420 | Shoulders and paws only, facing the child, cut flat at the bottom |
| `guest_bear_happy`, `_open`, `_blink` | 400x420 | Head and ears only, lying exactly over the body, so that `GuestNode` can move the two apart. `open` has the mouth wide open for food, `blink` is `happy` with the eyes shut. All moods line up exactly. Mouth centre at (200, 215) |
| `guest_bear_asleep` | 400x420 | The whole bear with its eyes shut, for bedtime |
| `guest_bunny_body`, `_happy`, `_open`, `_blink` | 400x420 | Same rules, same mouth centre |
| `guest_cat_body`, `_happy`, `_open`, `_blink` | 400x420 | Same rules, same mouth centre |
| `tool_hand` | 160x200 | Cream mitten-like hand pointing up with one finger. Fingertip at (64, 10) |
| `tool_home` | 120x120 | Small house on a cream circle |
| `tool_radio` | 200x160 | Little rounded wooden radio |
| `tool_parents` | 120x120 | Two quiet grown-up and child silhouettes on a cream circle, low contrast |
| `tool_moon` | 160x160 | Sleepy crescent moon |
| `tool_hat` | 140x130 | Chef's hat with a tomato band. One, two or three of them show the difficulty |
| `tool_board` | 640x400 | Wooden chopping board from above |
| `tool_knife` | 120x260 | Child-safe wooden knife, vertical, handle at the top, rounded blade tip at the bottom |
| `tool_basket` | 420x260 | Woven basket, front view, open at the top |
| `tool_tap` | 260x300 | Kitchen tap coming from the top, spout opening at (130, 285) |
| `tool_mud` | 90x80 | Soft brown splodge |
| `tool_spoon` | 120x360 | Wooden spoon, vertical, bowl of the spoon at the bottom |
| `tool_pot` | 560x560 | Soup pot from above, empty inside, circle opening of radius 215 centred at (280, 280), two side handles |
| `tool_mixbowl` | 560x560 | Mixing bowl from above, same opening |
| `tool_egg` | 140x180 | Whole egg |
| `tool_egg_cracked` | 140x180 | Same egg with a zigzag crack |
| `tool_eggshell` | 200x130 | Two empty shell halves side by side |
| `tool_yolk` | 170x150 | Raw egg from above: soft white around a butter yolk |
| `tool_rollingpin` | 620x130 | Horizontal rolling pin |
| `tool_dough` | 400x400 | Lumpy ball of dough from above |
| `tool_oven` | 560x520 | Front view, large door window from (90, 150) to (470, 420), dark warm inside |
| `tool_pan` | 620x460 | Frying pan from above, cooking circle radius 200 centred at (230, 230), handle to the right |
| `tool_spatula` | 120x360 | Vertical, blade at the bottom, blade centre at (60, 300) |
| `tool_jug` | 320x220 | Batter jug from above, empty: opening of radius 82 centred at (165, 110), handle to the left, spout to the right with its tip at (300, 110) |
| `tool_blender` | 360x600 | Jug on a base with a big round button at (180, 510) radius 42. Jug inside from (75, 70) to (285, 390), very light and see-through |
| `tool_syrup` | 140x300 | Maple syrup bottle, vertical, nozzle at the bottom with its tip at (62, 296) |
| `tool_peeler` | 120x260 | Vegetable peeler, vertical, blade across the bottom at y 233 |
| `tool_grater` | 200x240 | Flat grater with a block of cheese on it |
| `tool_measure` | 320x360 | See-through measuring jug, front view. Inside from (46, 40) to (244, 338) |
| `tool_milk` | 160x260 | Carton of milk, front view |
| `tool_flour` | 180x260 | Bag of flour, front view |
| `tool_salt`, `tool_herbs` | 120x190 | Shakers, holes at the top |
| `tool_bell` | 160x130 | Brass counter bell. Opens the customer rush |
| `tool_flame` | 120x140 | Soft cooking flame |
| `dish_syrup` | 400x400 | Maple syrup that lies exactly over `dish_pancakes` |
| `dish_bowl` | 400x400 | Bowl from above, inside radius 165 |
| `dish_plate` | 400x400 | Plate from above |
| `dish_glass` | 300x500 | Front view, see-through (fill opacity at most 0.25) with a rim, drink area from (45, 125) to (255, 435), straw |
| `dish_pizza_raw`, `dish_pizza_baked` | 400x400 | From above: pale crust with sauce and a little cheese; then golden. Same outline |
| `dish_pancakes` | 400x400 | Short stack seen from above and slightly to the front |
| `dish_pancake_raw`, `dish_pancake_cooked` | 260x260 | One pancake from above, pale with small bubbles; then golden |
| `dish_bread_bottom`, `dish_bread_top` | 400x110 | Side view slices of soft bread, the top one domed |
