# Mythos Academy — Specification

Version 0.3 · 2026-10-31 · Status: the menus (mythology and area selection) and the three arithmetic mini
games (Zeus' Thunderbolts, Olive Harvest, Demeter's Harvest) are built; the other mini games are proposals.

## 1. Vision

Mythos Academy is an educational game of short mini games for primary school children, set in the
world of myths. **Each school grade has its own mythology**, and inside it the children practise the
subjects of that grade (numbers, shapes, maps, letters) in mini games told as small adventures of
that mythology's heroes and places.

The child starts on a map of the ancient world, picks a land (a mythology), and in that land's own
map picks a place where a subject lives — the Agora of Athens for numbers, the temple builders of
Olympia for shapes, and so on. Each place holds a few mini games.

The first release is **Grade 1, in Ancient Greece**.

Goals:

- Learning first: every mini game practises one skill of the grade's curriculum, with a clear goal
  and immediate, kind feedback.
- No reading needed to play: a first grader may not read yet. Every instruction is also spoken, and
  every button also has a picture.
- Short and calm: a round lasts 2–4 minutes; there is no timer pressure and no losing — mistakes get
  a hint and another try.
- Myth as the setting, friendly: gods, heroes and creatures appear as kind guides and helpers. No
  frightening scenes for the young grades.
- Safe: offline, no ads, no in-app purchases, no accounts, no data leaving the device.

## 2. Audience and platforms

| | |
|---|---|
| Players | Children of 6–7 (Grade 1) first; later grades up to 11–12. A parent or teacher sets up the game. |
| Platforms | PC (Windows first; macOS and Linux need no extra work in Godot) and mobile (Android first, then iOS). Tablets and phones. |
| Orientation | Landscape. On phones and tablets the game turns with the device between the two landscape sides; on a PC the window can have any size and shape. |
| Input | Touch, mouse, and keyboard or gamepad focus (arrows/Tab to move, Enter to choose, Esc or Android Back to go back). |
| Engine | Godot 4.7, GDScript, the Compatibility renderer (runs on the widest range of phones and older PCs). |

## 3. Structure of the game

### 3.1 Grades and mythologies

One mythology per grade. The world map shows them all from the start; only the grades that are
built can be opened, the others are shown locked with "coming soon". The proposed order goes from
the most familiar myths to the less familiar, and roughly east across the old world:

| Grade | Mythology | Guide (proposal) | State |
|---|---|---|---|
| 1 | Ancient Greece | Glaux, the little owl of Athena | **this release** |
| 2 | Ancient Egypt | a young scribe and Thoth's ibis | locked |
| 3 | The Norse Lands | Huginn and Muninn, Odin's ravens | locked |
| 4 | Mesopotamia | a scribe of Uruk with a clay tablet | locked |
| 5 | Ancient India | a young elephant (Ganesha's helper) | locked |
| 6 | Ancient China | a jade rabbit from the Moon | locked |

The list is data (`data/mythologies.json`): adding a grade or changing the order needs no code.

### 3.2 Learning areas

Every mythology's map has the same four areas, each at a place of its myths:

| Area | Subject | In Ancient Greece (Grade 1) | Symbol |
|---|---|---|---|
| Arithmetic | numbers, counting, adding and taking away | **The Agora of Numbers** — the market of Athens | 1+2 |
| Geometry | shapes, sizes, patterns, positions | **The Temple Builders** — Olympia | Δ |
| Geography | directions, maps, land and water | **The Islands of Odysseus** — the Aegean Sea | N |
| Language | letters, sounds, words, reading | **The Grove of the Muses** — Mount Helicon | Aa |

More areas (e.g. science, music) can be added later per grade; an area is an entry in the realm's
data file.

### 3.3 Screens

```
Title screen ──Play──▶ World map ──open land──▶ Realm map ──area──▶ Area ──game──▶ Mini game (later)
     │                    │  locked land: "Grade N. Coming soon!"        │
     └─Settings (panel)   └──────────────◀── Back ◀────────────── Back ◀─┘
```

- **Back** is always the round "‹" button at the top left, Android's Back, or Esc. It goes to the
  screen before; on the title screen, Android's Back leaves the app.
- Every screen works at any window size: the maps keep their shape and fit inside the screen, the
  sea fills the rest; markers stay on their places.

## 4. The menus (built)

### 4.1 Title screen (`scenes/main_menu.tscn`)

- Background: the title picture (`assets/images/ui/title_background.png`); until it exists, the world
  map placeholder, faded.
- The logo (`ui/logo.png`) or, until it exists, the name "Mythos Academy" and the line "Learn and play
  with the heroes of myth" on a parchment panel. Glaux the owl (`ui/mascot_owl.png`) above it when
  the picture exists.
- **Play** — the largest button, focused at start — opens the world map.
- **Settings** opens a panel over the menu: Music (on/off; kept for when there is music), Sounds,
  Read aloud (instructions spoken with the device's text to speech, where it has a voice for the
  language), Full screen (PC only), and Language (Български, English). Done or Back closes it. The
  choices are saved (`user://settings.cfg`).
- **Quit** — PC only (a phone app is left with Home or Back).

Later (see §8): a **Parents** button behind a parental gate (hold for 3 seconds), with child
profiles, progress, and the language.

### 4.2 World map (`scenes/world_map.tscn`)

- The map of the ancient world (`world/world_map.png`, 16:9) with a marker for each mythology at its
  place (`map_pos` in the data, 0–1 across the map).
- A marker is a round badge in the mythology's colour with its emblem (`world/marker_<id>.png`; until
  then the grade number), and a plate under it with the land's name and "Grade N".
- An open land bobs gently and grows when pointed at or focused; tapping it opens its realm map.
- A locked land is grey with a padlock; tapping it shows "Ancient Egypt opens in Grade 2. Coming
  soon!" for a few seconds (later also spoken by the guide).
- The banner at the top says "Choose a land to explore".

### 4.3 Realm map (`scenes/realm_map.tscn`) — Ancient Greece

- The map of the land (`greek/realm_map.png`): the Greek mainland, the Peloponnese and the Aegean
  islands, with a marker for each area at its place (Helicon, Athens, Olympia, the islands).
- Area markers: the area's colour, its emblem (`greek/area_<id>.png`; until then its symbol), the
  subject and the place's name.
- Banner: "Ancient Greece — Grade 1 · Choose a place to learn".
- Later: Glaux flies to the chosen place before the area opens, and greets the child on first visit.

### 4.4 Area (`scenes/area.tscn`)

- The area's background picture (`greek/area_<id>_background.png`; until then a wash of its colour).
- Banner: the subject and the place ("Arithmetic — The Agora of Numbers · The market of Athens").
- A card per mini game: its picture (`greek/game_<id>.png`; until then a tile of the area's colour with
  its symbol), its name, the skill it practises, one line about it, and a button: "Play" for a built
  game (status `ready`, with its `scene`), which opens it; otherwise "Coming soon" (or "Coming later"),
  which only shows a message.
- Later: the stars won so far on each card.

## 5. Grade 1 mini games

The three arithmetic games are built (§5.1, §5.2, §5.2a). The others are proposals: two more mini
games, then one for geography. They will share one frame (§6): a few levels, a spoken
instruction, no timer, a hint after a mistake, up to 3 laurel stars per level.

The skills follow the usual Grade 1 goals (e.g. the Common Core and most European curricula):
numbers to 20, comparing numbers, adding and taking away to 20, naming flat shapes, letter sounds.

### 5.1 Zeus' Thunderbolts — Arithmetic, the Agora of Numbers (built)

*Clouds are gathering over Mount Olympus. Help Zeus strike the cloud with the biggest number — or
the smallest!*

- **Skill:** comparing numbers: which is the biggest, which is the smallest, of 2 to 4 numbers.
- **Play:** Zeus stands on Olympus at the lower left. Each round, 2–4 clouds float in, each with a
  different number. The instruction at the top says (and reads aloud) "Hit the BIGGEST number!" or
  "Hit the SMALLEST number!", with a picture: a pile of five coins for biggest, one coin for
  smallest. The child taps a cloud; Zeus throws a thunderbolt at it.
  - The right cloud bursts into sparks, the score goes up by one, Zeus cheers ("Great!", "Well
    done!", …) and new clouds come.
  - A wrong cloud only wobbles; Zeus encourages ("Almost! Look for the biggest number."). Nothing is
    taken away, and after two wrong taps in a round the right cloud glows.
- **Changing the goal:** every 3 rounds the goal switches between biggest and smallest; a big
  message announces it ("Now find the SMALLEST number!") before the clouds come.
- **Growing gently** with the score: 2 clouds and numbers 1–10 to start; up to 3 clouds from 3
  points, up to 4 from 8; numbers up to 20 from 15 points. Every 10 points Zeus celebrates.
- **Two harder games with sums:** always two clouds, worth 1 to 10, and the child works out what is
  in a cloud before comparing:
  - **A sum in one cloud:** one cloud has a sum or a difference ("3 + 4", "9 − 2"), the other a
    number;
  - **Sums in both clouds:** both clouds have one.
  A sum never goes past 10 nor below 1 (a + b with both at least 1; a − b from at most 10). The two
  values are close (they differ by 1–4, by 1–2 from a score of 6), so judging by the look of the
  numbers does not work ("7 − 6" against "7 − 3"). The sum clouds are bigger. A wrong sum cloud shows
  what it makes under it ("= 1") and Zeus says it ("7 minus 6 makes 1. Almost! Look for the biggest
  number."); a wrong number next to a sum makes him ask "First work out 3 plus 4!". The goal still
  switches every 3 rounds; after two wrong taps the right cloud glows.
- **Timed rounds:** the game starts with a choice of the game (numbers, a sum in one cloud, sums in
  both clouds) and of 1, 2 or 3 minutes, each pair showing its best score ("Рекорд"); the numbers
  game keeps its best scores from before the sum games. The clock is under the score; it stops
  while a new goal is announced, and in the last 10 seconds it turns orange and ticks. When the time
  is up the score is shown, with a fanfare, and "New best!" if it beats the best for that game and
  length; then Play again or Change game.
- **Score:** a laurel badge in the top right corner; it only ever goes up. The best score of each
  length is kept on the device (`user://progress.cfg`). Back returns to the area.
- **Sounds:** a zap as Zeus throws, a sparkle as the right cloud bursts, a soft knock for a wrong one
  (never a "wrong" buzz), a whoosh as new clouds come, ticks in the last seconds, a fanfare at the end.
- **Built:** `scenes/games/zeus_thunderbolts.tscn` (`scripts/games/zeus_thunderbolts.gd`, the clouds in
  `number_cloud.gd`, the rules in `thunderbolt_rules.gd`). Its pictures are in
  `assets/prompts/B_ZEUS_THUNDERBOLTS.md`; until they exist, Zeus, the sky, the clouds and the thunderbolt
  are drawn.
- **Later:** recorded voice, a real thunder sound, stars for the game card.

### 5.2 Olive Harvest — Arithmetic, the Agora of Numbers (built)

*A merchant at his stall in the Agora of Athens needs olives. Fill his baskets with exactly the
olives he asks for.*

- **Skill:** counting objects to 20; matching a number and a quantity; adding and taking away within
  10; tens and ones to 20.
- **Levels** (chosen at the start; all open, each with its best stars). A level is 10 orders:
  1. **Count the olives** (1–5, then up to 10): the order is a number on a clay tablet and in words
     ("5 маслини, моля!"). Tap the olive tree to drop an olive into the basket (it is counted aloud as
     it lands), tap the basket to take one out, then **Done**.
  2. **Find the basket:** three baskets with different numbers of olives; tap the one asked for.
  3. **Add the olives:** "3 olives and 2 more. How many altogether?" — two baskets with a big +
     between them, three number tablets to choose from (sums up to 10).
  4. **The hungry goat:** a basket of 4–10 olives; the goat walks in and eats 1–5 of them, one by
     one; how many are left? (three tablets; at least two are left).
  5. **Up to 20:** orders of 11–20; the olives sit in rows of ten; a **10 olives** button drops a whole
     row, the tree one at a time.
- **Forgiving:** nothing is ever taken away. A wrong answer makes the piece wobble and the merchant
  think: "Let's count together!" — each olive is marked with its number and read aloud (at level 5 a
  full row counts as "10" at once), then "We have 6. The merchant wants 7." (or "This basket has…",
  "That makes…", "… are left"), and the child tries again. After two wrong answers in an order the
  right one glows.
- **Coins and stars:** each order done pays a coin (it flies from the merchant to the counter,
  "3 / 10"). Ten coins finish the level: "All the baskets are full!" with stars for the orders right
  at the first try (8 or more: 3 stars, 5 or more: 2, else 1 — never none), a fanfare, "New best!"
  when it beats the level's best, and Play again / Next level / Choose a level.
- **Sounds:** an olive landing, one taken out, a tick per olive counted, the goat munching, a coin.
- **Built:** `scenes/games/olive_harvest.tscn` (`scripts/games/olive_harvest.gd`; the rules in
  `olive_rules.gd`, the basket in `olive_basket.gd`, the tablets in `number_tablet.gd`). Its pictures
  (`assets/images/greek/olive_harvest/`) are part C1 of the prompts; the three merchant moods are cut
  so that his head is in the same place in each (`tools/prepare_art.py figure … TOP`).

### 5.2a Demeter's Harvest — Arithmetic, the Agora of Numbers (built)

*Demeter, the goddess of the harvest, weighs the harvest for the festival on her great scale. Each
basket carries a number puzzle, and the scale only balances when both sides are equal.*

- **Skill:** adding and taking away within 10, then within 20; the missing number (5 + ? = 8,
  8 − ? = 5); the meaning of the equal sign (both sides the same: 4 + 3 = 5 + ?). (Common Core
  1.OA.1, 1.OA.6, 1.OA.7, 1.OA.8.)
- **Guide and place:** Demeter (a warm, motherly goddess with a crown of wheat and poppies, a pastel
  tunic) on a sunny farm with olive trees and green hills. She stands at the lower left, in three
  moods: calm, happy, and gently shaking her head.
- **Play:** a big balance scale stands in the middle. Each basket carries one side of an equation on
  clay tablets on its front (left "3 + 4", right "?"); the whole problem is also shown big along the
  top ("3 + 4 = ?") and read aloud ("3 plus 4 equals how many?"; at a level's start first "Which
  number balances the scale?"). Four number tablets lie in the field below; the child drags the one
  that balances the scale onto the "?" (or taps it; Enter on a focused one, for the keyboard). One
  dropped anywhere else slides back. The empty "?" weighs nothing, so before an answer the scale
  leans towards the side with the numbers.
- **No counting your way out:** the problem shows only numbers. The choices are the answer, the
  mistakes first graders make most (adding instead of taking away: 12 for 9 − 3; the other side's
  number: 8 for 5 + ? = 8, 7 for 4 + 3 = 5 + ?; all the numbers added: 13 for 5 + ? = 8) and numbers
  close to it.
- **Weighing:** the tablet goes into the "?" and the scale swings with it. Right: level, glowing,
  sparkles and confetti, the "?" along the top filled in and the equation read ("Well done! 3 plus 4
  equals 7!"), a goat bounds across, a harvest basket flies to the counter ("3 / 8"). Wrong: the
  scale tips clearly, Demeter gently shakes her head and says "8 is too big. Try a smaller number."
  (or "too small … bigger"); the tablet goes back, dimmed, and cannot be chosen again in this
  problem.
- **After one wrong answer:** wheat and grapes appear in the baskets, one for each unit (wheat for the
  first number, grapes for the added one, the last ones faded for those taken away; nothing yet for
  the missing number), and Demeter says "Here are wheat and grapes, if you want to count." The child
  can count them alone; nothing is counted for them and no answer glows.
- **Help after two wrong answers:** Demeter counts the wheat and grapes with the child, each item
  marked with its number and read aloud:
  - the result missing (3 + 4 = ?, 9 − 3 = ?): she counts the other side: "That makes 7." /
    "6 are left.";
  - a part to add (5 + ? = 8, 4 + 3 = 5 + ?): she starts from this side's number and counts on,
    adding a ghost bunch of grapes for each, until the scale is level: "We need 3 more.";
  - a part to take away (8 − ? = 5): she fades one item at a time until the scale is level:
    "We take away 3.".
  Then the right tablet glows. Nothing is ever taken away from the child.
- **Levels** (chosen at the start; all open, each with its best stars). A level is 8 problems; the
  first four use smaller numbers:
  1. **Adding:** a + b = ?, sums 3–7, then 5–10.
  2. **Taking away:** a − b = ?, from 4–7, then from 6–10.
  3. **The missing number:** a + ? = c or a − ? = c, within 10.
  4. **Up to 20:** a + b = ? and a − b = ? past ten (8 + 5, 15 − 7), up to 15, then up to 20.
  5. **Both sides equal:** a + b = c + ? (or c + ? = a + b), sums 5–8, then 6–10.
- **Stars:** for the problems right at the first try (7 or more: 3 stars, 4 or more: 2, else 1 —
  never none), a fanfare and "The harvest is ready!", "New best!", and Play again / Next level /
  Choose a level.
- **Sounds:** a tablet landing in the scale, a soft knock for a wrong answer, a tick per item counted
  together, a munch for one taken away, the sparkle burst and a chime, a fanfare (the sounds of §9.4a,
  no new ones).
- **Built:** `scenes/games/demeter_harvest.tscn` (`scripts/games/demeter_harvest.gd`; the problems in
  `harvest_rules.gd`, the scale in `harvest_scale.gd`, the answer tablets in `drag_tablet.gd`, the
  wheat and grapes in `harvest_item.gd`; the tablets are drawn with Olive Harvest's picture). Its
  pictures (`assets/images/greek/demeter_harvest/`) are part D of the prompts
  (`assets/prompts/D_DEMETER_HARVEST.md`); until they exist, all of it is drawn. The scale is three
  pictures put together by the game (the stand, the beam that tips, the basket hanging from each end).

### 5.2b Aeolus' Balloons — Arithmetic, the Agora of Numbers (built)

Putting numbers in order: a bubble sort, played. A row of balloons with different numbers from 1 to 9
(and sizes to match: the bigger the number, the bigger the balloon) hangs on Aeolus' rope. The child
swaps two neighbouring balloons at a time until they are in order. Scripts: `scripts/games/balloon_rules.gd`
(rules), `balloon.gd` (a drawn balloon), `aeolus_balloons.gd` (the screen). No pictures are needed.

- **Levels** (all open, each with its best stars): 1 five balloons, smallest to biggest; 2 eight
  balloons, smallest to biggest; 3 eight balloons, biggest to smallest. One puzzle per level; Play
  again gives a new row.
- **Playing:** tap a balloon, then the one next to it (they swap, sliding past each other), or swipe a
  balloon sideways. Tapping one that is not a neighbour moves the selection. Any swap is allowed.
- **Undo** takes back swaps one at a time; **Hint** makes a pair in the wrong order glow ("These two are
  in the wrong order. Swap them!"); **Restart** puts the same row back. A counter shows the swaps.
- **Stars:** the fewest swaps possible is the number of wrong pairs at the start (each swap of a wrong
  neighbouring pair fixes exactly one). 3 stars for at most 2 swaps over that, 2 for at most twice
  that, else 1. Undone swaps still count. Nothing is taken away; no timer.
- **Test:** `tests/balloon_test.tscn`.

### 5.2c Hercules' Leaps — Arithmetic, the Agora of Numbers (built)

Finding the sign and the number that turn one number into another. Hercules stands on a cliff with a
number; across a chasm is a cliff with another. Scripts: `scripts/games/leap_rules.gd` (rules),
`leap_stone.gd` (a cliff), `leap_hero.gd` (Hercules), `hercules_leaps.gd` (the screen). Pictures:
`assets/prompts/G_HERCULES_LEAPS.md`; each has a drawn stand-in.

- **The question:** the sum along the top, "1  ?  ?  =  5". Along the bottom are + and − and all the
  one digit numbers, 0 to 9, on clay tablets. The child chooses a sign and a number, in either order.
- **Right:** he leaps on an arc and lands; the counter moves ("3 / 10"); the view moves on, so that he
  is back on the left with the next cliff across the next chasm. The number he stands on starts the next
  sum (1 + 4 = 5, then 5 − 2 = 3).
- **Wrong:** he never falls. He stays on his cliff, thinking, and the tablet wobbles. A wrong sign:
  "5 is bigger than 1, so we add." (so a child never has to work out a sum that falls below zero). A
  wrong number: "1 + 3 = 4. We need 5." After two wrong answers in a leap the right sign and number glow.
- **Levels** (all open, each with its best stars), ten leaps each, starting from the lowest number:
  1 up to 5; 2 up to 10; 3 from 10 to 20 (not crossing ten); 4 up to 20 (leaps of at most 9, often
  crossing ten). He is never sent straight back to the cliff he has just come from.
- **Stars:** 3 for 8 or more leaps right at the first try, 2 for 5 or more, else 1. No timer; nothing is
  taken away.
- **Test:** `tests/leaps_test.tscn`.

### 5.2d The Minotaur's Labyrinth — Arithmetic, the Agora of Numbers (built)

*Deep in the labyrinth of Daedalus on Crete lives the Minotaur — not a monster at all, but a gentle young
bull who is very lonely. Ariadne gives Theseus the end of her red thread: help him find the way to the
Minotaur. The doors of the labyrinth only open for the missing number!*

- **Skill:** the missing number in adding and taking away, wherever it is (3 + ? = 7, ? − 4 = 5,
  6 + 2 = ?), within 10, then within 20 (Common Core 1.OA.6, 1.OA.8); and finding a way through a maze
  (planning, going back from a dead end).
- **The labyrinth** fills the screen, seen from above, with a strip at the left for the back button and
  Ariadne. It is made new each game: a "perfect" maze (from any cell to any other there is exactly one
  way), so one way only leads from the entrance on the left edge to the round chamber in the middle
  (3 × 3 cells, with one door), and every other turning is a dead end. Of several mazes made, the one
  with the longest way is kept, among those with enough dead ends (one for every 8 cells, at least 4).
- **Doors:** stone doors stand in some passages: some on the way to the chamber, spread along it (never
  in the first passage; the last is the chamber's door), and some at the mouths of wrong turnings, so
  a door does not give the way away. Each has its own problem; no two doors of a labyrinth have the same.
- **Walking:** tap a cell and Theseus walks there by the one way, up to the first door still shut on it;
  swipe (or press an arrow key) and he walks that way and on along the corridor, round its bends, to
  the next turning, dead end, door or the chamber. Ariadne's red thread runs from her hand in at the
  entrance and along the one way to him: when he goes back, it rolls back up. Cells he has been to keep
  a little footprint. At a dead end the first time: "A dead end! Follow the thread back."
- **A door:** when he stands at a shut door, its problem comes up over the half of the screen he is not
  in, on clay tablets with a glowing "?", and under it every number from 0 to the level's highest (0–10,
  or 0–20 in two rows): the child taps (or Enters) the missing one. The problem is read aloud ("Which
  number is missing? 3 plus how many equals 7?"). Walking away (a tap elsewhere) puts the problem away;
  it is still there, as it was left, when he comes back.
  - **Right:** the "?" fills in, the equation is read with praise ("Great! 3 + 4 = 7"), Ariadne is
    happy; the door opens with sparkles and he walks on where he was sent (or one step through).
  - **Wrong:** nothing shuts and nothing is taken away. The tablet wobbles and is put aside (dimmed) for
    this door, Ariadne thinks and says why: what the number makes ("3 + 5 = 8. We need 7."), or, for a
    missing result or a number that would take away more than there is, "8 is too big. Try a smaller
    number." After two wrong numbers at a door its answer glows.
- **The Minotaur:** when Theseus walks into the chamber, the Minotaur jumps for joy, Theseus and Ariadne
  are happy, confetti, a fanfare: "You found the Minotaur! Now he has a friend." Then the stars.
- **Levels** (all open, each with its best stars):

  | Level | Labyrinth | Doors on the way + on wrong turnings | Problems |
  |---|---|---|---|
  | 1 Adding up to 10 | 9 × 5 | 3 + 1 | a + b = c, c ≤ 10 |
  | 2 Adding and taking away up to 10 | 11 × 6 | 4 + 2 | + and −, numbers to 10 |
  | 3 Up to 20 | 12 × 7 | 5 + 2 | + and −, to 20, a single digit added or taken away |
  | 4 The great labyrinth, up to 20 | 14 × 8 | 6 + 2 | as level 3 |

  Every number of a problem is at least 1; any of the three can be the missing one.
- **Stars:** for the doors opened at the first try, of all the doors opened: 80% or more → 3 stars, half
  or more → 2, else 1 — never none. Wrong turnings cost nothing. "Theseus found the Minotaur!", "New
  best!", Play again / Next level / Choose a level. No timer.
- **Sounds:** the sounds of §9.4a: a whoosh when a problem comes up, a soft knock for a wrong number, the
  sparkle burst for the right one, a coin as the door opens, a fanfare.
- **Built:** `scenes/games/minotaur_labyrinth.tscn` (`scripts/games/minotaur_labyrinth.gd`; the maze, the
  doors and the problems in `labyrinth_rules.gd`, the labyrinth drawn in `labyrinth_board.gd`, Theseus,
  the Minotaur and Ariadne in `story_figure.gd`). Its pictures (`assets/images/greek/minotaur_labyrinth/`)
  are part I of the prompts (`assets/prompts/I_MINOTAUR_LABYRINTH.md`), all in the game but the happy
  Minotaur (a pose without its picture shows another of the same character's); each has a drawn
  stand-in. The wall is one texture repeated along every wall (`tools/prepare_art.py seamless` makes it
  join up). Test: `tests/labyrinth_test.tscn`.

### 5.2e Amphion's Lyre — Arithmetic, the Agora of Numbers (built)

*Amphion, the son of Zeus, builds the walls of Thebes with music: when he plays his lyre, the stones
rise by themselves and set themselves in place. But each stone only comes when someone calls its
number!*

- **Skill:** number pyramids, as in the Grade 1 textbook: every stone is made from the two it stands
  on (or, upside down, hangs from). In an adding tower it is their sum: adding (2 + 3 = ?) and the
  missing addend (9 = 4 + ?). In a taking-away tower it is the left one minus the right one: subtracting
  (9 − 4 = ?) and the missing numbers (9 − ? = 5, ? − 4 = 5). Within 10, then 20 (Common Core 1.OA.4,
  1.OA.6, 1.OA.8); and choosing where to start: a stone can be found only next to numbers already known.
- **The tower:** rows of stones, one stone in the row of the result and one more in each row away from
  it, each stone between the two it is made from; a "+" (or "−") between the stones of a row and a little
  arrow from each stone to the ones it helps make, as in the textbook. A standing tower has its result
  at the top, an upside-down one at the bottom (its wide row on top, the arrows down). The tower stands on a
  parchment panel, as the number tablets do, so the painted background never hides its empty stones
  or its signs. Taking away is
  always the left stone minus the right one, so every stone has one answer. Some stones are there
  (given); the others are glowing outlines with a "?". Every number is at least 1 and at most the
  choice's highest (the biggest at least six tenths of it; in a taking-away tower the biggest is in the
  wide row). The stones given are chosen so that every stone can be found one at a time, and at least
  one the other way round (never just the wide row given).
- **Playing:** Amphion first says how the stones are made ("Each stone is the left stone under it minus
  the right one. Tap an empty stone, then its number!"), and again whenever the next tower is of
  another kind. Tap an empty stone (it turns gold, "Which number goes here?"), then its number among the
  tablets along the bottom (1 to 10, or 1 to 20 in two rows). A number tapped first: "First tap an
  empty stone." A stone that cannot be found yet (not the two it is made from known, nor the one it
  helps make with the one beside it) only wobbles: "Not this one yet. Start with a stone next to numbers you
  know!", and the stones that can be found now glow. That is not a mistake.
  - **Right:** a stone flies from the tablet into its place, the lyre plays its note (nearer the result,
    higher notes; a pentatonic scale, so any order sounds well), sparkles and little notes, Amphion is
    happy and says the sum or difference it completes ("Great! 4 + 5 = 9", "Great! 9 − 4 = 5").
  - **Wrong:** nothing is taken away. The tablet wobbles and is put aside for this stone, Amphion thinks
    and says why: with the two it is made from known, "8 is too small. Try a bigger number. Add the two
    stones under it." (or "above it", or "Take the right stone away from the left one."); else what the
    number makes with the stone beside it, "3 + 5 = 8. We need 9." (taking away more than there is: too
    big or too small).
    After two wrong numbers at a stone its answer glows.
- **A tower built:** the tower plays its tune, stone by stone from the wide row on, "The tower is
  built!", a little tower turns gold along the top right; then the next tower. Five towers make a game:
  "The walls of Thebes are finished!".
- **Choices** (before playing, for a parent or teacher; each combination keeps its own best stars):

  | Tower | Rows | Highest | Stones given |
  |---|---|---|---|
  | Small, up to 10 | 3 | 10 | 3 of 6 |
  | Small, up to 20 | 3 | 20 | 3 of 6 |
  | Tall, up to 20 | 4 | 20 | 5 of 10 |
  | Tall, fewer numbers | 4 | 20 | 4 of 10 (the fewest that still tell every stone) |

  **Sign:** + Adding, − Taking away, or + and − (the towers take turns). **Shape:** Standing, Upside
  down, or Both (every third tower upside down). The best stars are kept under
  `PyramidRules.key_of(size, sign, shape)`, so adding, standing keeps the old levels' 1–4.

- **Stars:** for the stones found at the first try, of all the stones found: 80% or more → 3 stars,
  half or more → 2, else 1 — never none. "New best!", Play again / Change game. No timer.
- **Sounds:** the lyre's notes are made by the game, not files: a plucked string (Karplus-Strong
  synthesis) on a pentatonic scale from middle C (`Sound.pluck`, `Sound.string_note`). Besides: a pop
  for a stone chosen, a soft knock for a wrong number or a stone not ready, a whoosh as a stone flies,
  a coin for a tower, a fanfare.
- **Built:** `scenes/games/amphion_lyre.tscn` (`scripts/games/amphion_lyre.gd`; the towers in
  `pyramid_rules.gd`, drawn in `pyramid_tower.gd` with a `pyramid_stone.gd` for each stone; Amphion is a
  `story_figure.gd`). Its pictures (`assets/images/greek/amphion_lyre/`) are part J of the prompts
  (`assets/prompts/J_AMPHION_LYRE.md`), all in the game; each has a drawn stand-in. Test:
  `tests/pyramid_test.tscn`.

### 5.3 Temple Builder — Geometry, the Temple Builders of Olympia

*The builders of Olympia are raising a temple for Zeus. Find the stone that fits each gap.*

- **Skill:** recognising and naming circle, square, triangle, rectangle (later oval, half circle);
  matching a shape whatever its size, colour or turn; simple patterns.
- **Play:** a temple is drawn in outline, with gaps of different shapes (a triangle roof, square
  blocks, round shields, rectangle steps). Stones of different shapes lie on a cart; the child drags
  each into a gap of the same shape. A builder names the shape as it clicks in ("A triangle!"). A
  stone that does not fit wobbles and slides back to the cart.
- **Levels:**
  1. Shapes in the same colour and size as their gaps.
  2. Same shape, different size or turned (a turned square is still a square).
  3. "Bring me a triangle": pick the named shape among others, with no outline to match.
  4. Patterns: finish a frieze (circle, square, circle, square, …).
  5. Count the sides and corners: "Which stone has 3 corners?".
- **Feedback:** the temple grows, columns rise, at the end the temple is finished and lit up (a star
  per temple).
- **Assets:** Olympia background, temple outlines (3 temples), stones in 4–6 shapes and 3 colours,
  cart, builder (3 moods), frieze tiles.

### 5.4 The Muses' Letters — Language, the Grove of the Muses

*A wind has scattered the Muses' letters. Help them find the letter each picture starts with.*

- **Skill:** letter sounds (phonics); the first sound of a word; matching capital and small letters;
  later building short words (3 letters).
- **Play:** a Muse shows a picture card and says the word ("Owl"). Three letter tablets hang on a
  laurel branch; the child taps the one the word starts with ("O"). Right: the tablet flies into the
  Muse's lyre and plays a note; wrong: the Muse says the word slowly, stretching its first sound.
- **Levels:**
  1. The first sound, 3 letters to choose from (a set of 8 letters at a time, taught in order).
  2. Capital to small letter: match "A" with "a".
  3. The last sound of a word.
  4. Build a word: drag 3 tablets in order under a picture (C-A-T).
- **Language:** the letters, words and voice depend on the language the child learns to read in, so
  each language has its own word list and recordings: Bulgarian first (the Cyrillic alphabet, with
  Bulgarian words for the pictures), then English (§9.5).
- **Feedback:** the lyre fills with notes; a full lyre plays a little tune (a star).
- **Assets:** grove background, the nine Muses (or 3 to start), lyre, laurel branch, letter tablets
  (an alphabet in clay), picture cards for the word list (owl, apple, sun, …).

### 5.4a The Muses' Words — Language, the Grove of the Muses (built)

*Calliope, the Muse of words and stories, has a scroll full of words. Can you read them?*

- **Skill:** reading simple words (nouns of 2–10 letters) in the language of the game: matching a
  written word and its picture, reading the whole word rather than guessing from its first letter or
  its length.
- **Words:** 100 words, each with a picture: animals, food, the home, school and clothes, toys,
  travel, nature (`data/words.json`, in Bulgarian and English; made and checked by
  `tools/make_words.py`). Each language also has about 250 more simple words, used only as wrong
  choices. The pictures are shared by every language and later mythology (`assets/images/words/`).
- **Two games:**
  1. **Find the word:** a picture, and five words to choose from. The four wrong words start with the
     same letter as the right one and are about as long (within one letter where there are enough
     such words, else within two): for "котка", e.g. "коте", "кифла", "кутия", "кожа".
  2. **Find the picture:** a word, and four pictures to choose from. The wrong pictures' words start
     with the same letter when there are such words.
  A word does not come again within 20 rounds.
- **Reading, not listening:** nothing is read aloud before the child answers. A wrong word is read
  back ("That says „коте“."), a wrong picture is named ("That is „кон“. Read the word again!"), and
  the right word is read once found. A wrong pick is dimmed and cannot be picked again; after two
  wrong picks the right one glows. Nothing is ever taken away.
- **Timed rounds** as in Zeus' Thunderbolts: the game and 1, 2 or 3 minutes are chosen at the start,
  each pair with its best score; a point per word read right, the clock ticking in the last 10
  seconds, the score and "New best!" at the end, Play again or Change game.
- **Guide and place:** Calliope (pink dress, laurel crown, a scroll) at the lower left in three
  moods (calm, happy, thinking), in a quiet corner of the laurel grove of the Muses. The score is on
  Zeus' Thunderbolts' laurel badge.
- **Built:** `scenes/games/muses_words.tscn` (`scripts/games/muses_words.gd`; the rules in
  `word_rules.gd`, the cards in `word_card.gd`). Its pictures are part E of the prompts
  (`assets/prompts/E_MUSES_WORDS.md`): the 100 word pictures come as 7 sheets of 16 that
  `tools/prepare_art.py sheet` cuts apart. All of it is in the game.

### 5.4b The Mosaic of Words — Language, the Grove of the Muses (built)

*Clio, the Muse of history, keeps her words in a scroll basket, and the words have hidden themselves in
an old floor mosaic covered with letter tiles. Find them all, and the mosaic shows its picture!*

- **Skill:** reading words letter by letter and finding them among other letters (a word search);
  recognising capital letters; reading across and down. **Bulgarian only:** the letters and words are
  Bulgarian whatever the game's language (only the texts around them are translated).
- **Chosen before playing** (a parent or teacher; kept while the game runs), with the best stars of
  that choice shown:
  - **the size:** 5 × 8, 6 × 9, 7 × 10 or 8 × 12 (rows × columns), with 4, 5, 6 or 8 words;
  - **the direction:** only across (left to right), or across and down (top to bottom; at least one
    word each way). Never backwards or diagonal: a first grader reads a word the usual way;
  - **the letters:** the first 10 letters of the alphabet (А to Й), the first 20 (А to У) or all 30.
    The words, and the random letters around them, use only those.
- **Words:** the words of The Muses' Words (`data/words.json`: the 100 picture words and the extra
  words) and `data/word_mosaic.json` (16 more, mostly of the first 10 letters: баба, бебе, ваза, еж,
  звезди, жега, забава, …), with only the chosen letters and no longer than the rectangle. Two in three
  have a picture where there are enough. Two words in a rectangle never hide in one another (кит,
  китара) nor start alike (жаба, жаби).
- **The rectangle:** the words do not cross, nor touch end to end on the same line; the random letters
  never spell a word of the basket a second time (across or down: each word is in exactly one place),
  nor a rude word (`MosaicRules.AVOID`).
- **The basket:** at the start the word cards fly out of Clio's basket one after another, in capitals
  as in the mosaic, to two columns at the top right. A card found turns gold with a tick, a ring of the
  word's colour and its picture.
- **Playing:** drag from a word's first letter to its last (the line snaps to the row, or to the column
  when words go down), or tap the first letter, then the last; a tap off its line starts again there,
  a second tap on it forgets it. Arrows and Enter do the same with a keyboard or gamepad.
  - **Right:** a ring of the word's colour goes round it, its tiles turn to glass and show the piece of
    the mosaic underneath (the letters stay, white with a dark edge), Clio is happy and the word is read
    aloud ("Браво! жаба").
  - **Part of a word:** "Почти! Думата е по-дълга." — not a mistake.
  - **Wrong:** the line flashes orange and fades, Clio thinks: "Това не е от думите в кошницата.
    Потърси пак!". After two wrong lines since the last word found, the first letter of the first word
    not found glows, and its card: "Виж! Думата „ВЛАК“ започва оттук." The **Hint** button does the same
    at any time.
- **The mosaic:** when all the words are found, every tile opens in a wave from the top left corner,
  showing the whole picture, and Clio names it ("Виж! Това е Пегас, крилатият кон!"). Six mosaics, one
  at random each time (not the same twice in a row): Pegasus, the owl of Athena, the dolphin of
  Poseidon, the lyre of Apollo, the ship Argo, Mount Olympus. Until a mosaic's picture is made the game
  draws a simple stand-in (the sun over the sea, the moon and stars, hills with a temple) and does not
  name it ("Виж цялата мозайка!").
- **Stars:** for the help needed (wrong lines and hints asked for): at most 2 → 3 stars, at most 5 → 2,
  else 1 — never none. A fanfare, "Мозайката е готова!", "New best!", Play again (a new mosaic, the same
  choices) or Change game. Back returns to the choices. No timer; nothing is taken away.
- **Sounds:** the sounds of §9.4a: a whoosh per card out of the basket, a pop for a first letter tapped,
  the sparkle burst for a word, a soft knock for a wrong line, a fanfare.
- **Built:** `scenes/games/word_mosaic.tscn` (`scripts/games/word_mosaic.gd`; the rules in
  `mosaic_rules.gd`, the rectangle in `mosaic_grid.gd`, the cards in `mosaic_word_card.gd`). Its
  pictures (`assets/images/greek/word_mosaic/`) are part H of the prompts (`assets/prompts/H_WORD_MOSAIC.md`);
  all of them are in the game (each still has a drawn stand-in). Test: `tests/mosaic_test.tscn`.

### 5.5 Next: Odysseus' Voyage — Geography, the Islands of Odysseus

*Odysseus is lost at sea. Give him the directions home, one step at a time.*

- **Skill:** left, right, up, down (forwards, back); reading a simple grid map; land and water.
- **Play:** a grid of sea and islands seen from above; arrows to tap to move the ship one square;
  later, plan a route of 3–5 arrows and press "Sail".
- Shown in the menus as "Coming later".

## 6. Mini game frame (for when the games are built)

Every mini game is a scene that follows one contract, so the menus can open any of them:

- `start(level: int)` begins a level; the game says its instruction (text and voice).
- It emits `finished(stars: int)` (0–3) at the end of a level and `quit()` when the child goes back.
- Back (button, Esc, Android Back) pauses it and asks "Leave the game?" with two picture buttons.
- Common pieces: the guide (Glaux) with a speech bubble and voice line, a hint after two mistakes,
  the star screen, a "next level" button, drag and drop that works the same with a finger and a
  mouse.
- Progress per child (later: per profile): the levels done and the stars per game, saved in
  `user://progress.json`; the area cards show the stars.
- Difficulty adapts gently: three right answers in a row move on to harder items within a level;
  two mistakes in a row bring easier ones.

## 7. Design rules for young children

- **Touch targets** at least 88 px of the 1280 × 720 layout (about 9 mm on a phone); main actions
  bigger. Nothing important near the screen's edges, where hands rest.
- **No reading needed:** every instruction is spoken; every button has a picture or symbol; text is
  for parents and early readers.
- **Colour is never the only clue:** areas and choices also differ by symbol and shape (colour
  blindness).
- **No time pressure, no losing, no lives.** Mistakes get a gentle hint and another try.
- **Short rounds** (2–4 minutes) with a clear end; praise is specific ("You counted seven!").
- Calm motion: no flashing, no sudden loud sounds; music can be turned off.
- Kind myths: the guides and creatures are friendly; no scary monsters in Grades 1–2.

## 8. Later features

- Parents area behind a parental gate: child profiles (name, picture, grade), progress per game, the
  language, sound, a "how to play" page.
- Voice for every instruction (recorded or high-quality text to speech) in each language.
- Music per mythology, sounds for taps, drops, right and wrong answers.
- Rewards: a collection of myth cards (gods, heroes, creatures) earned with stars, each with a short
  child-friendly story read aloud.
- More grades and mythologies, opened one at a time.

## 9. Technical design

### 9.1 Project

| | |
|---|---|
| Layout | 1280 × 720, stretch mode `canvas_items`, aspect `expand` (wider or taller screens get more room, nothing is cut off) |
| Renderer | Compatibility (OpenGL ES 3 / WebGL 2 class) |
| Orientation | sensor landscape on phones and tablets |
| Input | touch emulates the mouse; every menu control also takes keyboard and gamepad focus |
| Android Back | handled by the game (`quit_on_go_back` off): Back goes one screen back |

```
mythos-academy/
  project.godot
  data/
    mythologies.json        the world map: one mythology per grade
    realms/greek.json       Ancient Greece: its areas and their mini games
  scripts/
    app.gd                  autoload "App": the screen being shown, Back, the settings
    catalog.gd              reads data/
    ui.gd                   the theme, buttons, banner, messages, pictures from assets/images
  tools/
    prepare_art.py          generated pictures to the game's files (crop, cut out, paint out labels)
    art_fixes.json          what to paint out of which picture
    map_view.gd             a map that fits the screen, with markers (and placeholder maps)
    map_marker.gd           a round marker: badge, emblem, label, locked state
    main_menu.gd, world_map.gd, realm_map.gd, area.gd   the screens
  scenes/                   one scene per screen
  assets/
    images/                 the art (see assets/prompts/IMAGE_PROMPTS.md for every file)
    prompts/                IMAGE_PROMPTS.md (the index), A_MENUS.md, B_ZEUS_THUNDERBOLTS.md, C_LATER_GAMES.md,
                            D_DEMETER_HARVEST.md, E_MUSES_WORDS.md, ..., H_WORD_MOSAIC.md
  tests/                    navigation test, screenshots
  docs/SPECIFICATION.md     this document
```

### 9.2 Content data

`data/mythologies.json`:

```json
{"format_version": 1, "mythologies": [
  {"id": "greek", "name": "Ancient Greece", "grade": 1, "available": true, "color": "#3f7fc4",
   "map_pos": [0.43, 0.38], "realm": "res://data/realms/greek.json"}
]}
```

- `map_pos`: the marker's place on the world map, 0–1 from the left and from the top. Change it to
  match the painted map.
- `available`: whether the land can be opened (it also needs a `realm` file).

`data/realms/<id>.json`:

```json
{"format_version": 1, "id": "greek", "name": "Ancient Greece", "grade": 1, "guide": "Glaux, the little owl of Athena",
 "areas": [
   {"id": "arithmetic", "glyph": "1+2", "subject": "Arithmetic", "name": "The Agora of Numbers",
    "place": "The market of Athens", "color": "#e0a030", "map_pos": [0.56, 0.52],
    "games": [{"id": "olive_harvest", "title": "Olive Harvest", "skill": "...", "blurb": "...",
               "status": "planned"}]}
 ]}
```

- A game's `status`: `planned` ("Coming soon"), `later` ("Coming later"), `ready` (playable; the
  game's scene will be named by a `scene` field then).

### 9.3 Art

The screens look for their pictures under `assets/images/` by fixed names (listed with their prompts
in `assets/prompts/IMAGE_PROMPTS.md`). A missing picture is never an error: the screen draws a
placeholder (a simple map, a coloured badge with a symbol, a coloured tile), so art can be added one
file at a time. Pictures are imported with mipmaps off and VRAM compression for mobile (ETC2/ASTC).
A `.jpg` of the same name is found too (opaque pictures are kept as JPG to keep the project small).

Generated pictures are turned into the game's files with `tools/prepare_art.py`: backgrounds and cards
cropped to shape, maps resized whole, medallions cut out as clean circles, characters and the logo cut
out of their white background (only the white joined to the edges, so white inside a picture stays).
Its `erase` step paints out what a generator added against the prompt, such as names written on a map
or its own marker discs; the boxes for each picture are listed in `tools/art_fixes.json`.

### 9.4 Saving

- `user://settings.cfg`: music, sounds, read aloud, full screen, language.
- `user://progress.cfg`: the best score of each timed game and length.
- Later `user://progress.json`: profiles, stars per game and level.

Nothing is sent anywhere.

### 9.4a Sound

`scripts/sound.gd` (autoload `Sound`) plays the sound effects; Settings' "Sounds" turns them off. Every
button clicks by itself (Back plays its own sound, switches a toggle sound); the games call
`Sound.play("name")`. The sounds are in `assets/audio/sfx/`, taken from Chasm of Knights: Kenney's
Interface Sounds (CC0) and sounds made for that game; sources and licences in
`assets/audio/sfx/CREDITS.txt`. There are no hover labels (tooltips) anywhere: a child on a phone never
sees them, and on a PC they only got in the way.

### 9.5 Languages

The game is in **Bulgarian first** (the language it starts in) and English. The language is chosen in
Settings and saved.

- The text in the code and in the content files (`data/`) is English and is the key of each text;
  `scripts/translations.gd` (`Translations`) has the Bulgarian for every key and makes it a Godot
  translation at start. Labels and buttons translate themselves; text drawn by hand (map markers) or
  put together with numbers ("%d клас") goes through `tr()`.
- To add a language: a table like `Translations.BG`, an entry in `Translations.LANGUAGES`.
- `tests/translations_test.tscn` fails if any text of the data or the scripts has no Bulgarian.
- Pictures carry no words, except the logo: `ui/logo.png` (English) and `ui/logo_<language>.png`
  (`logo_bg.png`); without the language's logo the title screen writes the name in the language.
- Read aloud speaks with a voice of the chosen language only; a device without a Bulgarian voice stays
  silent in Bulgarian rather than reading it with an English voice. (Recorded voices later.)
- What is read aloud has its numbers and the signs + − = in words (`scripts/spoken.gd`, used only by
  `App.say`), because a voice can read digits and signs badly: "1 + 3 = 4" is read "едно плюс три е равно
  на четири". What is shown keeps its digits and signs. In Olive Harvest's sentences 1 is "една" (of an
  olive); counting aloud is "едно, две, три". `tests/spoken_test.tscn` fails if any text would be read
  with a digit or a sign left in it.
- Bulgarian wording: grades as "1 клас"; "най‑голямото" and "най‑малкото" are written with a
  non-breaking hyphen so they never break across lines.
- Language mini games need their own content per language (see §5.4).

### 9.6 Tests

- `tests/navigation_test.tscn` (headless): the content loads; Play → world map; a locked land only
  shows a message; Greece → each area → back.
- `tests/translations_test.tscn` (headless): every text has its Bulgarian; the menus come up in
  Bulgarian.
- `tests/olive_test.tscn` (headless): Olive Harvest's rules on every level over many orders (the
  ranges, three different choices with the answer among them, a coin per order, nothing taken away,
  the stars, the hint), then the screen (filling the basket, taking one out, a wrong Done and counting
  together, the goat and the tablets, the baskets, the end of a level and its stars kept).
- `tests/harvest_test.tscn` (headless): Demeter's Harvest's problems on every level over many rounds
  (the equations in range, one answer that balances, four choices with the likely mistakes, nothing
  taken away, the help, the stars), then the screen (a tablet dropped away from the scale, a wrong
  one tipping the scale and coming back dimmed, the help counting all, counting on or taking away,
  the right one, the end of a level and its stars kept).
- `tests/words_test.tscn` (headless): The Muses' Words' words (100, each once, with enough wrong
  choices in both languages), the rules of both games in both languages over many rounds (five words
  with the same first letter and about the same length, four different pictures, no word again
  soon, the hint), then the screen (a wrong word read back and dimmed, the hint, the right word, the
  other game, the end of a round and its own best).
- `tests/mosaic_test.tscn` (headless): The Mosaic of Words' words (each set of letters has enough, none
  has a rude word in it), the rectangles of every size, direction and set of letters over many seeds
  (the number of words, only the letters chosen, straight words that neither cross nor touch end to end,
  each readable in one place only, nothing rude), the lines selected (forwards and backwards, part of a
  word, wrong, the hint, the stars), then the screen (the choices, the cards out of the basket, a drag
  and two taps, the hint, the mosaic opening, its stars kept).
- `tests/labyrinth_test.tscn` (headless): The Minotaur's Labyrinth's mazes on every level over many seeds
  (the entrance and the chamber, one way only between any two cells, one way into the chamber, a long
  way, dead ends enough, the doors on the way and at wrong turnings), the problems (true, in range, only
  adding on level 1, any number missing, no two alike), the answers (a wrong one opens nothing, the hint,
  the stars), then the screen (walking to a dead end, stopping at a door, wrong numbers put aside, going
  away and back, the right one opening the door, a swipe, finding the Minotaur and the stars kept).
- `tests/pyramid_test.tscn` (headless): Amphion's Lyre's towers for every size, sign and shape over many
  games (each stone made from the two next to it, the numbers in range, both kinds when mixed, the stones
  given, every stone found one at a time and one at least the other way round, a stone not ready yet,
  wrong numbers and the hint, the stars, the keys), the lyre's note (it rings and fades, at the right
  pitch), then the screen (the choices, an upside-down taking-away tower drawn upside down and told
  how, a stone not ready, a number before a stone, wrong numbers, the right one flying in with its
  difference, a tower's tune and the next tower, the end and its stars kept for its choice, play again,
  back to the choices, a mixed game changing sign).
- `tests/thunderbolt_test.tscn` (headless): Zeus' Thunderbolts' rules over many rounds (2–4 different
  numbers in range, the goal switching every 3 rounds, nothing taken away, the hint after two wrong
  picks), then the screen (wrong taps, the hint, a right tap, new clouds).
- `tests/screenshots.tscn` (window): every screen at a given size (PC 1280×720, phone 915×412,
  tablet 1024×768) and language (`--lang=bg` or `en`), and Zeus' Thunderbolts while it is played, for
  a visual check.

## 10. Milestones

1. **Menus** (done): title, settings, world map, Greek map, areas with game cards, placeholders, PC
   and mobile layout.
2. **Art for the menus** (done): the pictures of `assets/prompts/A_MENUS.md`; markers placed on them.
3. **Zeus' Thunderbolts** (built; its art: part B). **Olive Harvest** (built; its art: part C1).
   **Demeter's Harvest** (built; its art: part D).
   **The Muses' Words** (Language; built; its art: part E). **The Mosaic of Words** (Language; built;
   its art: part H).
4. **Mini game frame**: the contract of §6, the guide, stars, progress saving, sound.
5. **Temple Builder**, then **The Muses' Letters** (with voice).
6. Android and Windows builds; testing with first graders; then Odysseus' Voyage.

## 11. Open questions

- Which curriculum to follow exactly (country), so each grade's skills match the school year?
- The order of mythologies per grade (§3.1) is a proposal.
- Recorded voices or text to speech?
- Child profiles from the first release, or later?
