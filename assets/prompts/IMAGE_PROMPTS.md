# Mythos Academy — image prompts

One complete prompt for every picture of the game, ready to copy: nothing needs to be filled in. The prompts are in ten files:

| Part | File | Pictures | State |
|---|---|---|---|
| A — the menus | [A_MENUS.md](A_MENUS.md) | 29 | done: in the game, except the new A.3 (the Bulgarian logo) |
| B — Zeus' Thunderbolts (Arithmetic) | [B_ZEUS_THUNDERBOLTS.md](B_ZEUS_THUNDERBOLTS.md) | 13 | **to make now**: the game is built and waits for them |
| C — the later Grade 1 mini games | [C_LATER_GAMES.md](C_LATER_GAMES.md) | 82 | C1 (Olive Harvest) done: in the game; the rest for later |
| D — Demeter's Harvest (Arithmetic) | [D_DEMETER_HARVEST.md](D_DEMETER_HARVEST.md) | 13 | done: in the game |
| E — The Muses' Words (Language) | [E_MUSES_WORDS.md](E_MUSES_WORDS.md) | 12 prompts: 100 word pictures on 7 sheets, and 5 more | done: in the game |
| F — Aeolus' Balloons (Arithmetic) | [F_AEOLUS_BALLOONS.md](F_AEOLUS_BALLOONS.md) | 2 (both optional: the balloons are drawn by the game) | done: in the game |
| G — Hercules' Leaps (Arithmetic) | [G_HERCULES_LEAPS.md](G_HERCULES_LEAPS.md) | 7 | done: in the game |
| H — The Mosaic of Words (Language) | [H_WORD_MOSAIC.md](H_WORD_MOSAIC.md) | 14 prompts: the background, Clio (3), her basket, a letter tile (optional), 6 mosaics, the game card, 5 word pictures on one sheet | done: in the game |
| I — The Minotaur's Labyrinth (Arithmetic) | [I_MINOTAUR_LABYRINTH.md](I_MINOTAUR_LABYRINTH.md) | 14: the floor, the wall texture, the chamber, the door shut and open, Theseus (3), the Minotaur (2), Ariadne (3), the game card | done: in the game, except I.10 (the happy Minotaur; until it exists his waiting picture is used) |
| J — Amphion's Lyre (Arithmetic) | [J_AMPHION_LYRE.md](J_AMPHION_LYRE.md) | 6: the background, the stone, Amphion (3), the game card | done: in the game |

How to use them:

- Copy the **Prompt** (and, if the tool has a field for it, the **Negative prompt**) as it is: nothing needs to be filled in.
- Save the picture under the file name given, in the game's folder; the game uses it as soon as it exists (until then it draws a stand-in), so pictures can be made one at a time and in any order.
- Every prompt already contains the shared style (hand-painted storybook, gouache and watercolour, warm Greek palette), so all pictures match.
- **The game stays small:** Godot imports every picture as lossy WebP at quality 0.7 (the project's default for textures, `[importer_defaults]` in `project.godot`; each picture's `.import` file says `compress/mode=1`). Imported losslessly, as Godot does by default, a 1920 × 1080 background grows from a few hundred KB to over 1 MB in the game; lossy, all the pictures together take about 7 MB, with no difference to see. Keep it so for new pictures, and make them no bigger than the game draws them (on a phone, about twice their size on a 1280 × 720 screen).
- Pictures marked *transparent background* need one. If the tool paints a plain white background instead, that is fine: `tools/prepare_art.py` cuts the subject out.
- Sizes are what the game expects. A larger picture of the same shape (aspect ratio) is fine; the game scales it down.
