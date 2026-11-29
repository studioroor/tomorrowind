<p align="center"><img src="art/tomorrowind-banner.png" alt="Tomorrowind: a House Hlaalu colony builder for OpenMW" width="100%"></p>

An OpenMW (**0.52+**) mod about founding and running a House Hlaalu colony:
assign settlers to jobs, mine, farm, smelt, haul and build, and place
buildings anywhere you like.

This is the **core-mechanics prototype**. There is no island or quest yet.
You found the colony wherever you're standing.

## Install

You need your own copy of **Morrowind** and **[OpenMW](https://openmw.org) 0.52
or later**, with OpenMW already set up to run Morrowind.

1. **Download** `tomorrowind-vX.Y.Z.zip` from the
   [latest release](https://github.com/studioroor/tomorrowind/releases/latest)
   (under **Assets**, below the release notes). Not the "Source code" zips:
   those are the development files.
2. **Unzip** it somewhere it can stay, for example next to your other mods.
   You get a folder called `tomorrowind` with `Tomorrowind.omwaddon`,
   `Tomorrowind.omwscripts`, `scripts/` and `meshes/` inside. Keep those
   together. OpenMW loads the mod from this folder, so don't delete it or
   move it afterwards.
3. **Add the folder** in the OpenMW launcher: open **Data Files**, go to the
   **Data Directories** tab, add a directory and pick that `tomorrowind`
   folder (the one with the two `Tomorrowind.*` files directly in it, not a
   folder above it).
4. **Enable the mod** on the **Content Files** tab: tick both
   `Tomorrowind.omwaddon` and `Tomorrowind.omwscripts`. Leave them below
   `Morrowind.esm` (and Tribunal and Bloodmoon, if you have them).
5. **Play:** start the game, load a save or begin a new one, stand somewhere
   outdoors and press **K** to found your colony.

Without the launcher, add these lines to your `openmw.cfg` instead (with your
own path):

```
data="/path/to/tomorrowind"
content=Tomorrowind.omwaddon
content=Tomorrowind.omwscripts
```

**Updating:** quit the game, replace the `tomorrowind` folder with the new
one, and keep both content files ticked. Back up a save you care about first:
older saves aren't tested against newer versions.

**From source:** a clone of this repository works as the `tomorrowind` folder
too (it also holds the tests and tools, which the game ignores).

Tools, buildings and settlers are created as records at runtime (OpenMW 0.52
Lua), and every settler is a unique Dunmer with their own name and face. The
`.omwaddon` holds a single empty interior cell, because Lua can't create cells.

## Playing

| Key | |
|---|---|
| **K** | Open / close the Colony Ledger |
| Activate a settler | Talk to them |
| Activate a building | Open the overview with that building |
| Look at a settler | See what they're doing; **K** opens their row in the ledger |
| **Delete** | Remove the furnishing you're looking at |
| **M** | Move the building or furnishing you're looking at |
| **Z / X** | Rotate while placing; a wall or fence that has snapped on bends around the joint |
| **Left / Right** | Next or previous model while placing (houses, tents, chairs, chests...) |
| **Up / Down** | Raise or lower while placing |
| **Shift** | Hold for finer turning and raising |
| **Enter** | Place the building |
| **Backspace** | Cancel placement |

1. Stand somewhere outdoors and flat, press **K**, then **Found a colony here**.
   A storehouse appears and three settlers walk in.
2. **Build** tab → **Place** → aim at the ground → **Enter**. A
   construction site appears. Unassigned settlers (*laborers*) and *builders*
   haul the materials from the storehouse, then build it.
3. **Workers** tab → use **< >** to give settlers jobs at finished
   buildings.

### The economy

| Building | Cost | Does |
|---|---|---|
| Woodcutter's Camp | free, by a tree | 3 woodcutters, each about 75 Timber a day, felling the trees around it |
| Farm | 10 Timber | 3 farmers: one makes about 60 Food a day (feeds about 5), a full farm about 150. Grow saltrice, wickwheat, marshmerrow, ash yam or hackle-lo, or keep kwama: pick with Left/Right while placing |
| Ore Vein | 16 Timber | 3 miners, each about 70 Raw Ore a day |
| Smelter | 20 Timber, 8 Ore | 2 smelters, each about 25 Iron Ingots a day from 50 Ore |
| Warehouse | 30 Timber | stores 150 more of everything |
| Hlaalu House | 25 Timber, 4 Ingots | a room to furnish, with one bed |
| Storehouse | (founding) | stores 150 of everything, 4 beds |

These are for a building about 800 units from the storehouse: walking takes up
part of the day, so layout matters. `tests/test_economy.lua` checks this balance.

- **Moving** a building: look at it and press **M** (or **Move** in the ledger),
  then place it again. It costs a share of the building plus timber and work for
  every unit it travels and every degree it turns. A scaffold goes up at the new
  spot, and the building slides over as the work is done. It keeps working
  while it moves; cancelling the move leaves what was delivered as salvage.
  Furnishings (lamps, rugs, stairs, bridges and the like) move the same way but
  at once and for free.
- **Demolishing** a building leaves half of what it cost in a pile on the spot,
  and cancelling one leaves what was delivered. Laborers and builders carry it
  back when there's no construction to do. Furnishings give everything back at
  once.
- **Storage is limited.** With no room, production stops until the stock is used
  or there is a warehouse.
- **Newcomers** arrive every 2 game hours, plus 15 minutes per settler, if there
  is a free bed and enough food: 10, plus 3 per settler.
- Settlers eat 3 Food from the storehouse about three times a day. If they get
  hungry they work at half speed, and if they're starving they stop working.
- **Gathering on demand.** If a construction site needs something the
  storehouse doesn't have, idle laborers and builders go and make it at the
  right building and carry it straight to the site. That works up the chain
  too: if ingots are short and so is ore, they mine ore first. If the colony
  has no building that makes it, the site says so ("needs a Woodcutter's Camp").
- **Construction progress** (materials delivered, leveling and build %)
  shows in the ledger and over the building site you're looking at. You can
  also see it on site: delivered materials are stacked beside the scaffold
  (logs, ore heaps, metal plates) and get used up, on slopes the pilings are set
  up along the walls one by one and driven down until the floor hides them, and then the building itself comes up out of the ground, growing
  from 80% to full size.
- **Crews.** Buildings and furnishings take a limited number of settlers at
  once (`maxBuilders`): 2 for a chair, 4 for a tent, no limit for a house.
- **The Colony Board** stands by the storehouse. Look at it up close for a
  summary of stock, what's being built and what everyone is doing. Activate it
  for the ledger.
- **Work has sound.** Each tool strike plays a sound for that kind of work:
  a thunk on wood, a clang on ore, the anvil at the smelter, a soft thud in
  the paddy. They are set per building in `defs.lua` (`sound = ...`).
- **The smelter's fire** burns, with its crackle, only while someone is
  working the forge.
- Settlers visibly **carry** what they're hauling (planks, ore, scrap metal,
  wheat), and wear a **uniform**: the Hlaalu colony shirt for everyone, plus
  a hard hat for miners, a fur cap for woodcutters, a coif for smelters, a
  smock for farmers, a cap for builders and chitin for guards.
- Work continues while you're away or resting. Off-screen settlers are
  simulated at the same rates, during their working hours, and you get a
  summary when you come back.

### Trees

A **Woodcutter's Camp** has to stand by a tree (within about 1000 units). Its
woodcutters walk out to the trees around it, the game's own or ones you
planted, and fell them where they stand.

- A tree holds 40 Timber. When the last of it is cut the tree **comes down**,
  toppling away from the woodcutter, and leaves a stump.
- Half a day later the stump **sprouts**, and the sapling grows back to full
  size in two days. A handful of trees keeps one woodcutter busy: more
  woodcutters need more trees, so plant some. The camp's overview shows how many of its trees are ready,
  growing or felled; with none left to fell, the woodcutters wait.
- **Plant** trees from the **Nature** part of the Furnish tab: a single
  **Tree**, or a **Grove** of five saplings in a loose ring, for wood or just
  for looks. A builder plants them; Left/Right picks the kind (Ascadian Isles,
  West Gash, Bitter Coast, Grazelands, Azura's Coast), and the kind that grows
  around your colony comes first.
- Colonies from before trees counted find the trees around them when loaded.
  A camp with no trees around at all keeps working at its stump.

The numbers are in `defs.trees`; `tests/test_trees.lua` checks the rules.

### Crops

A **Farm**'s field is 24 plots, and each one goes round: planted, tended,
harvested, planted again.

- Farmers **harvest** a ripe plot (the plant goes) and carry the food to the
  storehouse, **plant** a bare one (a sprout comes up), and otherwise **tend**
  the growing ones, a plot at a time.
- Crops take about 4 game hours to ripen on their own, and tending makes them
  grow faster. Neglected crops only grow slower: nothing dies. They grow at
  night too, but nobody plants or harvests until morning.
- A new farm starts with a mixed field, a few plots ripe already, so the food
  comes in straight away.
- A **Kwama Nest** has no planting: the kwama lay their eggs again by
  themselves, and the farmers gather and tend.
- The farm's overview shows the field ("crops: 6 ripe, 12 growing, 6 bare").
  With the storehouse full the harvest waits, but the field is still kept.
- Farms from older saves get a field like a new farm's when loaded.

The numbers are in `defs.crops`; `tests/test_crops.lua` checks the rules.

### The day

| Hours | |
|---|---|
| 07 to 18 | Work |
| 18 to 22, 06 to 07 | Free time: meals and whatever the colony has to offer |
| 22 to 06 | Sleep: on a bed or bedroll if there's one free, otherwise out of sight inside a house or the storehouse |

Everyone keeps their own hours around these: early birds and night owls, some
hungrier than others. Guards keep watch around the clock, prisoners are locked
up outside working hours, and an alarm wakes everybody. Hunger grows slower
overnight. Change the hours in `defs.schedule`.

With no construction to do, laborers and builders lend a hand at a production
site with room left, tidy up, take a stroll, chat with each other or go inside
for a while (`defs.downtime`). Now and then they say something when they start
on a task (`defs.utter`), shown as a bubble over their head with a vanilla
Dunmer sigh or grumble; chatting settlers use vanilla greetings.

**Look at a settler** to see their name, job, what they're doing and how fed
they are.

### Furnishings

The **Furnish** tab of the ledger has the small things that make a colony a
home: campfires, lamp posts, paper lanterns, chairs, benches, tables,
bookshelves, chests, bedrolls, beds, tents, shelters, fences, stone walls and gates.
Laborers and builders make them like anything else, and removing one (look at
it and press **Delete**) gives its materials back.

- **In their free time** settlers use them: they eat and rest by the campfire,
  read a book at the bookshelf, have a drink at the table and take breaks on
  chairs and benches, with what they're using in hand. Each has room for so
  many at a time.
- **Beds and bedrolls** add a bed each, and settlers visibly sleep on them.
  Use one yourself to rest and sleep, as with any bed in the game.
- **Tents** can be walked into, and you can place furniture inside.
- **Shelters** are open hide canopies on poles, like those of Ashlander camps
  and Dunmer markets: a roof over a table, beds or a workplace, open to every
  side.
- **Chests** are real containers. Removing one hands you what's in it.
- The tab has five parts: **Furniture**, **Lights**, **Decor**, **Structures** and **Nature** (trees and groves to plant, see Trees).
- **Stairs, walkways and rope bridges** go on any surface you aim at, roofs
  included. Walkways and bridges start where you aim and run forward, and
  walkway planks snap together at the same height, so you can span from roof
  to roof.
- **Lights and decor** (candles, wall sconces, rugs, tapestries, coats of arms,
  plants, urns, cushions, shrines, a lectern, a loom, a practice dummy, stores)
  are bought with treasury gold and appear at once. Wall pieces go on whatever
  wall you aim at. Removing them refunds the gold. Settlers pray at shrines,
  read at the lectern, weave, and practise on the dummy.
- **Fences, walls and gates** snap together end to end, and bend around the
  joint with Z and X, keeping the bend for the next piece: walls can curve. Routes go around stone
  walls and through gates, but they don't see fences: settlers who walk into
  one climb over after a few seconds.

### Trade

| Building | Cost | Does |
|---|---|---|
| Market Stall | 25 Timber, 2 Ingots | 2 traders carry surplus here and sell it |

- The ledger's **Trade** tab sets how much of each resource to **keep**:
  traders only sell what's above that, most valuable first.
- **Prices drop** with every unit sold and recover over time, so flooding the
  market doesn't pay. Ingots sink fastest.
- **Caravans** visit a market every two days or so, walking in with a pack guar
  and staying about 10 hours. They pay 25% more and sell whatever is on your
  **buy up to** list, up to 30 of each, at a markup. Talk to their trader for the
  Trade tab.
- Gold goes to the colony's **treasury**: take it as real septims, or put money in
  to pay for what you buy.

### Houses

Hlaalu houses, the Timber House and the Dunmer Shack have a working door. Their
rooms copy the architecture of real Morrowind houses, and come with the one bed
the original house had. A house's beds are the ones in its room: add beds and
bedrolls to house more settlers. (The Stilt House can't be entered yet and has 4
beds of its own.) Identical
houses share a floor plan but each keeps its own furniture.

- Open the **Furnish** tab while inside and place furniture on the floor. Settlers
  bring the materials to the door and make it inside.
- Beds and bedrolls indoors count as beds. While you're inside, you'll find
  settlers there: asleep in the beds at night, using the furniture in their free
  time, and building what's being made. New arrivals walk in through the door,
  and everyone goes back outside when you leave. Beds that come with a house
  have no furniture to show, so to see people sleep, give them one.
- Demolishing a house removes its room. Furniture materials come back, and what
  was in its chests goes to you.

### Defense

| Building | Cost | Does |
|---|---|---|
| Guard Post | 15 Timber, 4 Ingots | 2 guard jobs; guards get a sword, chitin armour and training |
| Stockade | 40 Timber, 6 Ingots | holds 4 prisoners |

- When a settler (or you, near the colony) is attacked, the alarm goes up:
  settlers run for the storehouse, guards fight the nearest attacker.
- With room in the stockade, attacking NPCs are **taken alive**: blows that
  would take them below 40% health knock them out instead. They wake up as
  prisoners, without their weapons, locked up in the stockade.
- Put prisoners to **forced labour** in the Ore Vein or Woodcutter's Camp
  from the Workers tab. They don't need beds.
- Creatures, and attackers when the stockade is full, are fought to the death.

### Building on slopes

OpenMW can't change terrain at runtime, so slopes are *leveled* instead:
the building sits level, sunk into the uphill side, and timber pilings
hold up the downhill side. The steeper the spot, the more **foundation
timber** and **leveling work** it needs (shown while placing). Sites show
*Leveling the ground* before *Under construction*. Only ground that would
bury too much of the building is refused (taller buildings may sink deeper).

## How it works

```
scripts/tomorrowind/
  defs.lua          buildings, resources, timings (tune the game here)
  core/colony.lua   pure-Lua simulation: task planner, reservations,
                    hauling, construction, hunger, arrivals, off-screen sim
  core/terrain.lua  slope analysis: floor level, foundation cost
  records.lua       runtime records: tools, buildings, unique settlers
  interiors.lua     generated: the architecture of the houses' rooms
  captive.lua       on attackers: turns lethal blows into a knockout
  global.lua        connects the core to the world: spawns settlers and
                    buildings, sends each settler its next step, save/load
  worker.lua        on each settler: walk (navmesh + stuck recovery),
                    swing tools, wait, wander, sleep; reports when a step is done
  player.lua        ledger UI, freeform placement (raycast, slope, overlap
                    and reachability checks), hover info
```

- **Task planning.** When a settler is free, the planner picks the most useful
  thing to do: eat if hungry, then their job, otherwise haul materials or build.
  A task is a list of steps (`goto`, `work`, `take`, `store`, `supply`,
  `eat`, `idle`). Effects such as stock changes and building progress happen
  only when a step finishes.
- **Reservations.** Materials are reserved when a task is planned, so two
  haulers never go for the same timber and sites are never over-supplied.
  Cancelling (reassigning, demolishing, reloading) releases everything.
- **Tool swings** reuse the one-handed *chop* attack, played in two halves
  that skip the animation's `Chop Hit` key. A swing can never damage anyone.

## Ideas and bugs

Got an idea or found a bug? [Open an issue](https://github.com/studioroor/tomorrowind/issues).

## Licence

Copyright (C) 2026 Drikus Roor. The code is free software under the GNU General
Public License, version 3: see [LICENSE](LICENSE).

The meshes in `meshes/tomorrowind/` are not covered by that licence. They are
modified copies of meshes from *The Elder Scrolls III: Morrowind* by Bethesda
Softworks, included as a mod for owners of the game. You need your own copy of
Morrowind to play.

## Tests

```sh
luajit tests/run.lua              # simulation core
tools/playtest.sh .playtest/run   # scripted in-game run (sandboxed config)

# other scenes, same harness
TEST_CONTENT=visuals.omwscripts  tools/playtest.sh .playtest/vis   # views for screenshots
TEST_CONTENT=saveload.omwscripts tools/playtest.sh .playtest/sl    # save, reload, compare
TEST_CONTENT=day.omwscripts      tools/playtest.sh .playtest/day   # a day with furnishings (engine screenshots)
TEST_CONTENT=people.omwscripts   tools/playtest.sh .playtest/ppl   # settlers in a room through a day
TEST_CONTENT=home.omwscripts     tools/playtest.sh .playtest/home  # rooms, furniture per house, trade, caravans
TEST_CONTENT=doors.omwscripts    tools/playtest.sh .playtest/doors # each house's door against open sky
TEST_CONTENT=life.omwscripts     tools/playtest.sh .playtest/life  # board, rising, downtime, leaving, door traffic
TEST_CONTENT=fit.omwscripts      tools/playtest.sh .playtest/fit   # bending walls, height, models, talking, rising
TEST_CONTENT=photo.omwscripts    tools/playtest.sh .playtest/photo # bare shelf heights, side-on building photos
TEST_CONTENT=measure.omwscripts  tools/playtest.sh .playtest/size  # log sizes of vanilla models
TEST_CONTENT=tent.omwscripts     tools/playtest.sh .playtest/tent  # doorway rays, tent floor height, views
TEST_CONTENT=gallery.omwscripts  tools/playtest.sh .playtest/gal   # look at vanilla models
TEST_CONTENT=probe.omwscripts    tools/playtest.sh .playtest/probe # measure model sizes
TEST_CONTENT=probe_map.omwscripts tools/playtest.sh .playtest/map Pelagiad # map trees and rocks
TEST_CONTENT=trees.omwscripts SHOTS="" tools/playtest.sh .playtest/trees Pelagiad # felling, regrowth, a grove
TEST_CONTENT=crops.omwscripts SHOTS="" tools/playtest.sh .playtest/crops Pelagiad # harvest, planting, tending, regrowth
tools/make_timelapse.sh .playtest/tl     # a village going up, as a looping GIF
tools/music/studio.py                    # the music studio: chords, melodies, synths, instruments (music/README.md)
TEST_CONTENT=ambient_scout.omwscripts SHOTS="" tools/playtest.sh .playtest/scout Pelagiad
tools/ambient_scout.py .playtest/scout   # the candidate cameras, and a map of where settlers walk
tools/film_ambient.sh .playtest/amb      # a living colony along the road, from the chosen cameras
tools/make_ambient.py .playtest/amb      # ... cut into seamless loops and stills (trailer/ambient)
tools/film_opentw.sh .playtest/otf       # OpenTW: levelled plots, roads, the landscaping tool (docs/opentw.md)
tools/make_opentw_film.py .playtest/otf  # ... cut with captions (--music a WAV from the studio)
tools/make_banners.py <still.jpg>       # banner, social preview, square (art/)
```

The trailer is made here too: `tools/film_trailer.sh .playtest/take` films it
with scripted cameras (the engine saves every frame, no screen recording), and
`tools/make_trailer.py .playtest/take trailer/` cuts it, adding captions in
MysticCards (OpenMW's Morrowind-style font) and sound (needs ffmpeg, Pillow and
numpy; `--music file` replaces the generated music). The 0.2 trailer, about
what's new in that version, is `tools/film_trailer.sh .playtest/take2 trailer2`
and `tools/make_trailer.py .playtest/take2 trailer/ --cut 0.2`; its bridge set
can be arranged by hand first with `tools/stage_trailer.sh`.

`tools/make_interiors.py` generates `Tomorrowind.omwaddon` and `interiors.lua` from
your `Morrowind.esm` (ids and positions only, no game assets).

`meshes/tomorrowind/` holds the tent, made from the game's own Ashlander tent
by `tools/make_tent_meshes.py` (see the script for what it changes and why).

Runs are silent: the sandbox sets the master volume to 0.
