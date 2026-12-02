# Image prompts — Part J: Amphion's Lyre

The seventh arithmetic mini game (specification §5.2e): number pyramids. Amphion builds the walls of Thebes with music — when he plays his lyre, the stones rise and set themselves in place. Every stone of a tower is made from the two next to it — their sum, or in a taking-away tower the left one minus the right one, and a tower can stand upside down; the child finds the missing stones, and each one flies into its place to a note of the lyre. The game is built and uses each picture as soon as it exists; until then it draws a stand-in (a sky over green hills, drawn blocks, a simple Amphion with a golden lyre). **State:** done: all 6 are in the game. Save them in `assets/images/greek/amphion_lyre/` (the game card in `assets/images/greek/`).

[All image prompts](IMAGE_PROMPTS.md)

- Copy the **Prompt** as it is: it is complete, nothing needs to be filled in.
- Save the picture under the file name given; the game uses it as soon as it exists.
- Sizes are what the game expects. A larger picture of the same shape (aspect ratio) is fine; the game scales it down.
- **Drawn by the game, not in any picture:** the numbers on the stones, the glowing outlines of the stones still to find (with their "?"), the "+" signs and the arrows between the stones (as in the textbook), the sparkles and little music notes. The number tablets are the tablet of Olive Harvest (C1.12, `olive_harvest/number_tablet.png`), already made. No picture has numbers or letters of its own.
- The lyre's notes are not pictures nor files: the game makes them (`Sound.pluck`).

How to turn each generated picture into the game's file (`python tools/prepare_art.py KIND SOURCE TARGET …`):

| Picture | Step |
|---|---|
| J.1 background | `cover … 1920 1080` (save as .jpg) |
| J.2 stone | `cutout … 256 256`. The game writes the number in the middle of the block's front face (`PyramidStone.NUMBER_AT`): measure it in the cut-out picture and change `NUMBER_AT` to match. Used: (0.46, 0.53) |
| J.3–J.5 Amphion | `figure … 768 768 SCALE CX`, SCALE and CX chosen per pose so that his head is the same size in all three (CX: the middle of his feet). Used: playing `0.40 1021`, happy `0.428 1031` (his head drawn smaller), thinking `0.408 1087` |
| J.6 game card | `cover … 1024 512` (save as .jpg) |

**Kept small:** `prepare_art.py` saves PNGs with 256 colours and JPGs at quality 85, and each picture is made only as big as the game draws it (on a phone, about twice its size on a 1280 × 720 screen). Godot imports every picture as lossy WebP at quality 0.7 (see [IMAGE_PROMPTS.md](IMAGE_PROMPTS.md)).

---

### J.1 Background — the walls of Thebes being built

`assets/images/greek/amphion_lyre/background.png` — 1920 × 1080, PNG or JPG

Amphion stands at the lower left; the tower of stones is built in the middle and right of the upper part, and a panel of number tablets covers the lower right.

**Prompt:**

```text
Create image of a sunny green hillside in ancient Greece where the walls of the city of Thebes are being built, as the backdrop of a children's number game, in a wide 16:9 landscape format, 1920 x 1080, seen from the front at a child's eye height. A clear light-blue sky with a few soft white clouds fills the upper two thirds. Far away and pale, across the whole width, a gentle hill with the half-finished stone walls of the city: low walls of big honey-coloured stone blocks, a few round towers of different heights, some finished and some only begun, a big open gate in the middle, small white houses with terracotta roofs behind them, and a few dark-green cypress trees. The lower third is a soft green meadow with little white and yellow flowers; on the left, in the lower half, a low, flat, sunny grassy rise with a small olive tree behind it, where a figure will stand. The middle and right of the picture, in front of the far city, are calm, pale and low in contrast, with very little detail, because a big tower of numbered stones and a panel of number tablets will be placed over them and must stand out clearly. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft daylight from the top left. Do not include any people, animals, loose stone blocks near the viewer, scaffolding, cranes, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, gloomy, photorealistic, 3D, busy or cluttered, and avoid harsh shadows and neon colours.
```

### J.2 A stone

`assets/images/greek/amphion_lyre/stone.png` — 512 × 512 (make it 1024 × 1024), on a plain white background

The game uses this one picture for every stone of the towers and writes the stone's number in the middle of its front face.

**Prompt:**

```text
Create image of a single building stone for a children's number game, in a square format, 1024 x 1024: one neat, squarish block of warm honey-coloured sandstone, standing alone in the middle of the picture on a plain pure white background and filling most of it. It is seen almost from the front, a little from above and from the right, so that its big square front face fills most of the block, with a narrow strip of its lighter top showing above it and a narrow strip of its darker right side showing beside it. The edges are softly rounded and a little worn, with a few tiny chips and a faint warm glow along its top edge, as if lit by sunshine. The front face is flat, smooth and plain, with no cracks, carvings or marks in its middle, because a big number will be written there. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, a clear simple shape that reads well at small size, bright but not neon colours, soft daylight from the top left. Do not include any other stones, ground, grass, shadow on the white, text, letters, numbers, carvings, logos, watermarks or signatures. Do not make it dark, grey, jagged, photorealistic or 3D-rendered, and do not use white anywhere on the stone.
```

### J.3 Amphion — playing

`assets/images/greek/amphion_lyre/amphion_play.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

His usual pose, while the child looks for a number (the game sways him gently to his music).

**Prompt:**

```text
Create image of Amphion, the musician of Greek myth who built the walls of Thebes with the music of his lyre, drawn as a cheerful, friendly boy of about twelve for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his head. He has a round kind face with rosy cheeks, big warm brown eyes, short curly black hair with a small green laurel wreath, a soft leaf-green chiton to his knees with a cream sash across his chest, and simple brown leather sandals. He holds a small golden lyre with a round tortoise-shell sound box, two gracefully curved arms, a crossbar and seven strings. Pose: turned three-quarters toward the right side of the picture, the lyre held up against his left arm at chest height, the fingers of his right hand plucking its strings, his eyes half closed with a dreamy, happy smile, swaying a little to his music. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any music notes, ground, shadow, stones, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him look like a grown man, and do not make it scary, photorealistic or 3D; do not use white in his clothes.
```

### J.4 Amphion — happy

`assets/images/greek/amphion_lyre/amphion_happy.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When a stone is found, and when a tower is built (the game makes him hop).

**Prompt:**

```text
Create image of Amphion, the musician of Greek myth who built the walls of Thebes with the music of his lyre, drawn as a cheerful, friendly boy of about twelve for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his raised hands. He has a round kind face with rosy cheeks, big warm brown eyes, short curly black hair with a small green laurel wreath, a soft leaf-green chiton to his knees with a cream sash across his chest, and simple brown leather sandals. He holds a small golden lyre with a round tortoise-shell sound box, two gracefully curved arms, a crossbar and seven strings. Pose: facing the viewer, delighted, holding the lyre high above his head in one hand and raising the other arm in a cheer, with a huge happy smile and bright shining eyes. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any music notes, confetti, ground, shadow, stones, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him look like a grown man, and do not make it scary, photorealistic or 3D; do not use white in his clothes.
```

### J.5 Amphion — thinking

`assets/images/greek/amphion_lyre/amphion_think.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When a number is not the right one, or a stone cannot be found yet: he helps, never scolds.

**Prompt:**

```text
Create image of Amphion, the musician of Greek myth who built the walls of Thebes with the music of his lyre, drawn as a cheerful, friendly boy of about twelve for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his head. He has a round kind face with rosy cheeks, big warm brown eyes, short curly black hair with a small green laurel wreath, a soft leaf-green chiton to his knees with a cream sash across his chest, and simple brown leather sandals. He holds a small golden lyre with a round tortoise-shell sound box, two gracefully curved arms, a crossbar and seven strings. Pose: turned three-quarters toward the right side of the picture, the lyre resting in the crook of his left arm, one finger of his right hand on his chin, his head a little tilted and his eyes looking up to the right, with a small thoughtful and still hopeful smile, working something out; he is not sad, cross or worried. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any music notes, question marks, thought bubbles, ground, shadow, stones, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him look like a grown man, and do not make it scary, photorealistic or 3D; do not use white in his clothes.
```

### J.6 Game card — Amphion's Lyre

`assets/images/greek/game_amphion_lyre.jpg` — 1024 × 512, JPG

The picture on the game's card in the list of the Agora of Numbers (like the cards of the other games).

**Prompt:**

```text
Create image of the game card picture for "Amphion's Lyre", a children's arithmetic game set in ancient Greece, in a wide 2:1 format, 1024 x 512. On the left, young Amphion, drawn as a cheerful boy of about twelve with short curly black hair, a small green laurel wreath, a leaf-green chiton with a cream sash and brown sandals, plays a small golden lyre with a dreamy, happy smile, and soft golden music notes float from its strings across the picture. On the right, the music lifts big honey-coloured sandstone blocks through the air: they float gently upward on swirls of golden light and settle into a neat stepped tower, one block at the top and one more in each row down, its blocks with plain, blank fronts with nothing written on them; one block is still flying up to its place. Behind them, a sunny green hill with the half-built walls and round towers of the city of Thebes, small white houses with terracotta roofs and a few dark-green cypresses, under a light-blue sky with soft white clouds. Cheerful, magical, simple composition with clear silhouettes that read well at small size. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft daylight from the top left. Do not include any text, letters, numbers, logos, watermarks or signatures. Do not make it dark, scary, photorealistic, 3D, busy or cluttered, and avoid harsh shadows and neon colours.
```
