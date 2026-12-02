# Image prompts — Part I: The Minotaur's Labyrinth

The sixth arithmetic mini game (specification §5.2d): the labyrinth of Daedalus fills the screen, seen from above. Theseus walks in from the entrance on the left, where Ariadne holds the end of her red thread, to the round chamber in the middle, where the Minotaur — a gentle, lonely young bull — waits for a friend. Stone doors stand in the passages, and each opens with the missing number of its problem. The game is built and uses each picture as soon as it exists; until then it draws a stand-in (sand-coloured flagstones and walls, a ringed chamber, simple figures). **State:** done: all but I.10 (the happy Minotaur) are in the game; until it exists, he hops for joy in his waiting picture. Save them in `assets/images/greek/minotaur_labyrinth/` (the game card in `assets/images/greek/`).

[All image prompts](IMAGE_PROMPTS.md)

- Copy the **Prompt** as it is: it is complete, nothing needs to be filled in.
- Save the picture under the file name given; the game uses it as soon as it exists.
- Sizes are what the game expects. A larger picture of the same shape (aspect ratio) is fine; the game scales it down.
- **Two ways of looking.** The floor, the wall and the chamber are seen **straight from above**, like a map: the game builds the labyrinth from them (the walls are the wall picture repeated along every wall, so the labyrinth is new each time). Theseus, the Minotaur, Ariadne and the doors are seen **from the front**, standing up out of the labyrinth like the pieces of a board game. Keep each prompt's view: a floor in perspective, or a figure seen from above, would not fit.
- **Drawn by the game, not in any picture:** the labyrinth's layout, the red thread, the numbers and the "?" (written on Olive Harvest's clay tablet, C1.12), the sparkles. No picture has numbers, letters or a thread of its own.
- **Kind myths** (specification §7): the Minotaur is a cuddly young creature, not a monster; there are no weapons, bones, chains or dark corners anywhere.

How to turn each generated picture into the game's file (`python tools/prepare_art.py KIND SOURCE TARGET …`):

| Picture | Step |
|---|---|
| I.1 floor | `cover … 1920 1080` (save as .jpg) |
| I.2 wall | `seamless … 256` (save as .jpg): it repeats along the walls, so its edges must join up. It is drawn only about 55 pixels high |
| I.3 chamber | `medallion … 512` |
| I.4–I.5 doors | `cutout … 256 256` |
| I.6–I.8 Theseus | `figure … 512 512 SCALE CX`, SCALE and CX chosen per pose so his head is the same size in all three (CX: the middle of his feet; the game mirrors the walking pose when he walks left, around that line). Used: idle `0.2667 1026`, walking `0.2667 1050`, happy `0.2667 1026` |
| I.9–I.10 Minotaur | `figure … 512 512 SCALE CX`, as for Theseus (CX: the middle of his body). Used: waiting `0.2667 963` |
| I.11–I.13 Ariadne | `figure … 768 768 SCALE CX`, as for Theseus. The thread starts at her ball of thread: the game puts it at 53% across and 60% down the picture (`HAND` in `scripts/games/minotaur_labyrinth.gd`); measure it in the calm pose and change `HAND` to match. Keep the ball in the same place in all three poses (the prompts ask for that). Used: `figure … 768 768 0.38 1039` for all three; the ball is at (0.44, 0.51) |
| I.14 game card | `cover … 1024 512` (save as .jpg) |

**Kept small:** `prepare_art.py` saves PNGs with 256 colours and JPGs at quality 85, and each picture is made only as big as the game draws it (on a phone, about twice its size on a 1280 × 720 screen). Godot imports every picture as lossy WebP at quality 0.7 (see [IMAGE_PROMPTS.md](IMAGE_PROMPTS.md)).

---

### I.1 Floor — the courtyard of the labyrinth

`assets/images/greek/minotaur_labyrinth/floor.png` — 1920 × 1080, PNG or JPG

Under the whole screen: the labyrinth's walls are drawn on top of it, and it shows in every corridor and around Ariadne at the left.

**Prompt:**

```text
Create image of a sunny stone floor seen straight from above, like a map, as the ground of a children's labyrinth game, in a wide 16:9 landscape format, 1920 x 1080, with no perspective, no horizon and no walls. The whole picture is evenly covered edge to edge with large, softly rounded flagstones of warm cream, pale honey and light sand colours, of different sizes and irregular shapes (not in a grid and not in straight rows), each about one twelfth of the picture's height, with thin soft beige-grey joints between them; here and there a tiny tuft of grass, a small daisy or a little clover in a joint, and a few faint warm patches of sunlight. The floor is calm, pale and very low in contrast, with the same brightness all over and no dark corners, because walls, doors, a red thread and characters will be drawn on top of it and must stand out clearly. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft even daylight. Do not include any walls, paths, corridors, maze or labyrinth lines, borders, mosaics, shadows of buildings, people, animals, objects, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, gloomy, busy, photorealistic or 3D, and avoid harsh shadows and neon colours.
```

### I.2 Wall — the top of a labyrinth wall

`assets/images/greek/minotaur_labyrinth/wall.png` — 512 × 512 (make it 1024 × 1024), a texture that repeats

The game repeats this picture along every wall of the labyrinth, small (one copy covers about two and a half walls' thickness), so it is the stones themselves, big and clear.

**Prompt:**

```text
Create image of a seamless, tileable texture: the flat top of a thick old stone wall seen straight from above, filling the whole square picture edge to edge, in a square format, 1024 x 1024, with no perspective and no edges of the wall visible. Big, softly rounded blocks of warm honey, ochre and golden sandstone of slightly different sizes, laid in four or five uneven courses across the picture, with soft brown joints between them, a few gentle cracks, small patches of soft green moss and a few tiny ivy leaves here and there. The colours are a little darker and warmer than a pale cream floor, so the wall stands out from the floor beside it. Even, soft light with no cast shadows, so that the picture can be repeated side by side and above and below without a visible seam. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours. Do not include any sky, ground, grass around the wall, doors, people, animals, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, gloomy, jagged, photorealistic or 3D, and avoid harsh shadows and neon colours.
```

### I.3 The Minotaur's chamber — a round mosaic floor

`assets/images/greek/minotaur_labyrinth/chamber.png` — 1024 × 1024, on a plain white background

The floor of the round chamber in the middle of the labyrinth; the Minotaur stands in its middle.

**Prompt:**

```text
Create image of a round floor mosaic from the palace of Knossos on Crete, seen straight from above, as the floor of a friendly chamber in a children's labyrinth game, in a square format, 1024 x 1024: one perfect circle filling almost the whole picture, on a plain pure white background. From the outside in: a border of terracotta-red and cream running spirals; a ring of soft Minoan blue with small golden lilies and little leaping dolphins all going round the same way; a ring of warm saffron yellow; and in the middle a large, calm, pale cream circle with a simple golden sun rosette, plain and quiet in its centre, because a character will stand there. Cheerful, clear and symmetrical, made of small soft tiles. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft even daylight. Do not include any people, bull, Minotaur, animals other than the small dolphins, walls, shadows, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, scary, photorealistic or 3D, and do not use pure white inside the circle.
```

### I.4 A door — shut

`assets/images/greek/minotaur_labyrinth/door_closed.png` — 512 × 512 (make it 1024 × 1024), on a plain white background

It stands in a passage of the labyrinth until the child gives the missing number. The game puts a clay tablet with a "?" in its middle.

**Prompt:**

```text
Create image of a small, sturdy, friendly door for a children's labyrinth game, seen straight from the front, standing alone in the middle of the picture on a plain pure white background, in a square format, 1024 x 1024, filling most of the picture. A round-topped arch of warm honey sandstone blocks frames a closed double door of warm brown wooden planks with round bronze studs along its edges and two round bronze ring handles low down; a little green ivy grows over one corner of the arch. The middle of the door is plain wood with no details, because a clay tablet will be placed there. A clear, simple, solid shape that reads well at small size. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft daylight from the top left. Do not include any wall around it, ground, shadow on the white, locks, chains, keys, skulls, signs, plaques, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, scary, photorealistic or 3D, and do not use white anywhere on the door.
```

### I.5 A door — open

`assets/images/greek/minotaur_labyrinth/door_open.png` — 512 × 512 (make it 1024 × 1024), on a plain white background

The same door once its number has been found: Theseus walks through it.

**Prompt:**

```text
Create image of a small, friendly door for a children's labyrinth game, standing wide open, seen straight from the front, standing alone in the middle of the picture on a plain pure white background, in a square format, 1024 x 1024, filling most of the picture. A round-topped arch of warm honey sandstone blocks with a little green ivy over one corner; its double door of warm brown wooden planks with round bronze studs is swung fully open, one half folded back against each side of the arch, so the arch is open in the middle and a soft warm golden light glows through it. A clear, simple shape that reads well at small size. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft daylight from the top left. Do not include any wall around it, ground, shadow on the white, people, locks, chains, keys, signs, text, letters, numbers, logos, watermarks or signatures. Do not make it dark, scary, photorealistic or 3D, and do not use white anywhere on the arch or the door.
```

### I.6 Theseus — standing

`assets/images/greek/minotaur_labyrinth/theseus_idle.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

Shown small (about one and a half corridors tall): a clear silhouette matters more than detail.

**Prompt:**

```text
Create image of young Theseus, the Greek hero, drawn as a cheerful, friendly boy of about eight for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his head. He has a round kind face with rosy cheeks, big warm brown eyes, short wavy sandy-brown hair, a short sky-blue tunic with a golden meander border and a thin brown leather belt, a small rolled cloak of warm saffron yellow over one shoulder, and simple brown leather sandals. Pose: standing facing the viewer, relaxed and brave, one hand on his hip and the other giving a small friendly wave, with a big open smile. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not give him a sword, a club or any weapon. Do not include any ground, shadow, thread, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him scary, muscular, photorealistic or 3D, and do not use white in his clothes.
```

### I.7 Theseus — walking

`assets/images/greek/minotaur_labyrinth/theseus_walk.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

Walking to the right; the game mirrors it when he walks left.

**Prompt:**

```text
Create image of young Theseus, the Greek hero, drawn as a cheerful, friendly boy of about eight for young children, in a square format, 1024 x 1024, shown full body from head to feet in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his head. He has a round kind face with rosy cheeks, big warm brown eyes, short wavy sandy-brown hair, a short sky-blue tunic with a golden meander border and a thin brown leather belt, a small rolled cloak of warm saffron yellow over one shoulder, and simple brown leather sandals. Pose: walking briskly and happily toward the right side of the picture, seen three-quarters from the side, one leg stepping forward and the other behind, arms swinging, looking ahead to the right with a curious, eager smile, as if exploring. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not give him a sword, a club or any weapon. Do not include any ground, shadow, motion lines, thread, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him scary, muscular, photorealistic or 3D, and do not use white in his clothes.
```

### I.8 Theseus — happy

`assets/images/greek/minotaur_labyrinth/theseus_happy.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When he finds the Minotaur.

**Prompt:**

```text
Create image of young Theseus, the Greek hero, drawn as a cheerful, friendly boy of about eight for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with his feet near the bottom edge and a little room above his raised hands. He has a round kind face with rosy cheeks, big warm brown eyes, short wavy sandy-brown hair, a short sky-blue tunic with a golden meander border and a thin brown leather belt, a small rolled cloak of warm saffron yellow over one shoulder, and simple brown leather sandals. Pose: facing the viewer, both arms raised high and wide in joy, as if about to give a big hug, with a huge happy smile and bright shining eyes. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not give him a sword, a club or any weapon. Do not include any ground, shadow, confetti, thread, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make him scary, muscular, photorealistic or 3D, and do not use white in his clothes.
```

### I.9 The Minotaur — waiting

`assets/images/greek/minotaur_labyrinth/minotaur_wait.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

In the middle of his chamber while the child looks for the way (the game makes him breathe gently).

**Prompt:**

```text
Create image of the Minotaur drawn as a gentle, chubby, lovable young creature for young children, in a square format, 1024 x 1024, shown full body in the middle of the picture on a plain pure white background, with the bottom of his body near the bottom edge and a little room above his horns. He has the head of a cute, fluffy young calf with big round shining dark eyes and long eyelashes, a soft rounded pink muzzle, floppy ears, a tuft of curly hair between two small, short, rounded cream-coloured horns, and the round, soft body of a toddler covered in warm chestnut-brown fur with a cream tummy, wearing a short olive-green kilt with a little golden belt; he has small rounded hands and little hooves for feet. Pose: sitting on the ground facing the viewer, hugging his knees, looking up with a small, shy, hopeful smile, a little lonely but not crying and not sad, as if waiting for a friend. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not make him scary, angry, big or muscular: no sharp or long horns, no frown, no teeth, no snorting, no weapons, no chains, no nose ring. Do not include any ground, shadow, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make it photorealistic or 3D, and do not use white in his fur or clothes.
```

### I.10 The Minotaur — happy

`assets/images/greek/minotaur_labyrinth/minotaur_happy.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When Theseus reaches him (the game makes him hop).

**Prompt:**

```text
Create image of the Minotaur drawn as a gentle, chubby, lovable young creature for young children, in a square format, 1024 x 1024, shown full body from head to hooves, standing in the middle of the picture on a plain pure white background, with his hooves near the bottom edge and a little room above his raised hands. He has the head of a cute, fluffy young calf with big round shining dark eyes and long eyelashes, a soft rounded pink muzzle, floppy ears, a tuft of curly hair between two small, short, rounded cream-coloured horns, and the round, soft body of a toddler covered in warm chestnut-brown fur with a cream tummy, wearing a short olive-green kilt with a little golden belt; he has small rounded hands and little hooves for feet. Pose: standing facing the viewer, jumping for joy, both arms open wide for a big hug, with a huge delighted open-mouthed smile and sparkling eyes, his ears flying up. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not make him scary, angry, big or muscular: no sharp or long horns, no teeth, no weapons, no chains, no nose ring. Do not include any ground, shadow, hearts, confetti, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make it photorealistic or 3D, and do not use white in his fur or clothes.
```

### I.11 Ariadne — calm

`assets/images/greek/minotaur_labyrinth/ariadne_calm.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

She stands at the left of the labyrinth, by its entrance, and the game draws her red thread from the ball in her hand to Theseus. The ball must be in the same place in all three of her pictures.

**Prompt:**

```text
Create image of Ariadne, the kind princess of Crete, drawn as a friendly girl of about eleven for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with her feet near the bottom edge and a little room above her head. She has a round kind face with rosy cheeks, big warm dark-brown eyes, long wavy dark-brown hair tied with a soft blue ribbon, a small golden diadem with a lily, a long flowing modest dress of warm saffron yellow with a coral-red overdress and a border of little blue waves, and simple sandals. In her left hand, held in front of her waist just to the right of the middle of the picture, she holds a round ball of bright red thread, about as big as her fist. Pose: standing facing the viewer, calm and encouraging, her other hand resting by her side, with a warm, gentle smile. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any loose thread on the ground, ground, shadow, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make her look like a grown woman, and do not make it scary, photorealistic or 3D; do not use white in her dress.
```

### I.12 Ariadne — happy

`assets/images/greek/minotaur_labyrinth/ariadne_happy.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When a door opens, and when the Minotaur is found.

**Prompt:**

```text
Create image of Ariadne, the kind princess of Crete, drawn as a friendly girl of about eleven for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with her feet near the bottom edge and a little room above her raised hand. She has a round kind face with rosy cheeks, big warm dark-brown eyes, long wavy dark-brown hair tied with a soft blue ribbon, a small golden diadem with a lily, a long flowing modest dress of warm saffron yellow with a coral-red overdress and a border of little blue waves, and simple sandals. In her left hand, held in front of her waist just to the right of the middle of the picture, she holds a round ball of bright red thread, about as big as her fist. Pose: standing facing the viewer, delighted, her other arm raised high and waving, with a huge happy smile and bright shining eyes; the hand with the ball of thread stays at her waist. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any loose thread on the ground, ground, shadow, confetti, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make her look like a grown woman, and do not make it scary, photorealistic or 3D; do not use white in her dress.
```

### I.13 Ariadne — thinking

`assets/images/greek/minotaur_labyrinth/ariadne_think.png` — 768 × 768 (make it 1024 × 1024), on a plain white background

When a number is not the missing one, and at a dead end: she helps, never scolds.

**Prompt:**

```text
Create image of Ariadne, the kind princess of Crete, drawn as a friendly girl of about eleven for young children, in a square format, 1024 x 1024, shown full body from head to feet, standing in the middle of the picture on a plain pure white background, with her feet near the bottom edge and a little room above her head. She has a round kind face with rosy cheeks, big warm dark-brown eyes, long wavy dark-brown hair tied with a soft blue ribbon, a small golden diadem with a lily, a long flowing modest dress of warm saffron yellow with a coral-red overdress and a border of little blue waves, and simple sandals. In her left hand, held in front of her waist just to the right of the middle of the picture, she holds a round ball of bright red thread, about as big as her fist. Pose: standing facing the viewer, one finger of her other hand on her chin, her head a little tilted, eyes looking up to one side, with a small thoughtful and still hopeful smile, working something out; she is not sad, cross or worried; the hand with the ball of thread stays at her waist. Style: hand-painted children's storybook character design, soft gouache and watercolour texture, warm and gentle, rounded shapes, a big head and a clear silhouette that read well at small size, bright but not neon colours, soft daylight from the top left. Do not include any loose thread on the ground, ground, shadow, question marks, thought bubbles, scenery, text, letters, numbers, logos, watermarks or signatures. Do not make her look like a grown woman, and do not make it scary, photorealistic or 3D; do not use white in her dress.
```

### I.14 Game card — The Minotaur's Labyrinth

`assets/images/greek/game_minotaur_labyrinth.jpg` — 1024 × 512, JPG

The picture on the game's card in the list of the Agora of Numbers (like the cards of the other games).

**Prompt:**

```text
Create image of the game card picture for "The Minotaur's Labyrinth", a children's arithmetic game set in ancient Crete, in a wide 2:1 format, 1024 x 512, looking down into a sunny labyrinth from high above at a gentle angle. Low walls of warm honey sandstone with a little green ivy wind between pale cream flagstones. On the left, young Theseus, a cheerful boy of about eight with short wavy sandy-brown hair, a short sky-blue tunic with a golden border and a small saffron-yellow cloak, walks happily along a corridor, following a bright red thread that runs back behind him to the entrance, where Ariadne, a friendly girl of about eleven with long dark-brown hair, a golden diadem and a saffron and coral dress, waves and holds the ball of red thread. In front of Theseus stands a small open wooden door in a round sandstone arch with a blank terracotta clay tablet on it, with nothing written on it. On the right, in a round chamber with a colourful Minoan mosaic floor of blue rings and golden lilies, the Minotaur, drawn as a cute, chubby young calf-like creature with chestnut-brown fur, big shining eyes, small rounded cream horns and an olive-green kilt, waves happily with both arms. Cheerful, simple composition with clear silhouettes that read well at small size. Style: hand-painted children's storybook illustration, soft gouache and watercolour texture, warm and friendly, gentle rounded shapes, bright but not neon colours, soft daylight from the top left. Do not include any sword, club or weapon, and do not make the Minotaur scary. Do not include any text, letters, numbers, logos, watermarks or signatures. Do not make it dark, gloomy, scary, dizzying, photorealistic, 3D, busy or cluttered, and avoid harsh shadows and neon colours.
```
