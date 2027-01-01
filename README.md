> [!WARNING]
> **This is a personal project, made only for myself, for fun.** It isn't meant to be released, and it isn't stable yet: expect bugs, and saves that may stop working.

<div align="center">

# PokéWild Crystal

**Pokémon Crystal, turned into an open world that is different in every save file.**

<img src="docs/readme/fly.gif" width="480" alt="Flying over a deep forest, a graveyard, grassland, the cliffs of a snowfield and a savanna">

A Game Boy Color take on [PokéWilds](https://github.com/sheerst/pokewilds), built on the [pret disassembly of Pokémon Crystal](https://github.com/pret/pokecrystal).

[The world](#a-new-world-for-every-save) ·
[Above and below](#three-layers-to-explore) ·
[Living in it](#living-in-the-wild) ·
[Building](#build-a-home) ·
[Legendary Pokémon](#legendary-pokémon) ·
[Interface](#a-new-interface) ·
[Build it](#building-the-rom) ·
[Credits](#credits)

</div>

There are no gyms, no badges and no story. You wake up at a camp, a wild Pokémon joins you, and the rest is up to you: explore, harvest, craft, build a home, and look for 250 of the 251 Pokémon (Unown doesn't live here yet).

## A new world for every save

Each new game draws a seed and generates a world of 1024×1024 steps, about sixteen times the size of Kanto and Johto's towns and routes put together. It wraps around at the edges, so you can walk in one direction and come back to your camp.

![The maps of four save files, fully explored](docs/readme/worlds.png)

It has eleven biomes and the sea, each with its own trees, Pokémon and materials.

![The biomes: grassland, forest, deep forest, savanna, swamp, graveyard, desert, volcano, snowfield, highlands, beach and sea](docs/readme/biomes.png)

### Mountains

Snowfields, highlands and volcanoes rise in terraces, one cliff above the other, while plains, forests and beaches stay flat. Ride a Pokémon to climb the cliffs, or jump down them on foot.

<img src="docs/readme/mountains.gif" width="320" alt="Riding up the terraces of a snowy mountain">

The higher you go, the stronger the wild Pokémon are, and some species only live high up. The highest snowy peaks have a crystal to smash, with a treasure or a guardian in it. Volcanoes have lava in their craters, and the map shades the ground by its height.

### Life in the world

- **Wild Pokémon are visible.** Some are calm, some run away, and some chase you. A few are friendly and join you when you talk to them.
- **Abra** can turn up anywhere, but rarely. It teleports as soon as it sees you, and leaves for good after a few times. Sneak up behind its back to surprise it in its sleep.
- **Ditto** is just as rare, and disguised as another Pokémon. One of its colors may be wrong, it wobbles now and then, or it does everything you do. Talk to it to unmask it: if you walk into it instead, it slips away.
- **What lives where** depends on the biome, the time of day and the distance from your camp. Levels rise as you go farther.
- **Every biome has a family of its own,** which lives nowhere else but there and in the caves like it: Sandshrew in the desert, Doduo in the savanna, Gastly in the graveyard... Each kind of sky island has one, too, such as Dratini on the palm islands and flower meadows.
- **The ground matters.** Swamps are flooded with shallow water, quicksand slows you down until only your head sticks out, and cliffs hide the entrances of caves. Shallow water can be crossed on foot.
- **A day takes 24 minutes.** The colors change with the time, and so do the Pokémon you meet.
- **Weather** comes and goes: rain, snow, sandstorms and strong sun.
- **Each biome has its music,** and a calmer one for the night, all from the original game.
- **Shiny Pokémon** already have their other colors in the world, before the battle. Craft the Shiny Charm to find three times as many, also in eggs and when fishing. They stay shiny in the original games after a trade.
- **No two look quite the same.** The colors of each Pokémon vary a little with its stats, in battle, in your party and when it follows you.
- **Count the trees in the forest.** One of the small ones may be a Sudowoodo, which sneaks closer whenever you look away. It attacks if you try to cut it, and leaves an item and wood behind once you've beaten it. If your first Pokémon is a Water type, it runs away.
- **Repels** ask if you want to use another one when they wear off.

## Three layers to explore

![Maps of the sky, the surface and the underground of the same world](docs/readme/maps.png)

### Above the clouds

Fly over the shadow of a cloud and press A to go up. The sky has several kinds of floating islands, each with its own plants and Pokémon.

![The sky islands: palm islands, flower meadows, jungle islands, magnetic islands, ice islands and the Sky Pavilion](docs/readme/sky-islands.png)

- **Palm islands and flower meadows** have beaches, lagoons, grottoes and waterfalls.
- **Jungle islands** are rainforests in terraces, where a giant flower turns out to be a Vileplume once a week. Watch for bushes that twitch: they're hidden Victreebel, which swallow you and only spit you out, with an item from their belly, once you've beaten them. They leave you alone if your first Pokémon is a Grass type.
- **Magnetic islands** are dark rock with crystals, also in terraces. A Magneton in line with you hums, sparks and then drags you into a battle, even off a terrace, unless you step aside. If your first Pokémon is a Steel type, it pulls you faster, and across the gaps between islands.
- **Ice islands** have terraces and cracked ice, which breaks if you stop on it or come back over it, and you fall to the ground below.
- **Storm islands** are orange rock with burnt forests, where it always rains. A shadow blinks where lightning is about to strike: trees burn down to charcoal, and if you don't step away, your first Pokémon is paralyzed, or charged up if it's an Electric type.
- **Fire islands** are cracked black rock around lava lakes. When the ground shakes and the cracks glow, climb a terrace: lava floods everything low, and Fire Pokémon come out of it. If it catches you, it burns your first Pokémon, or heals it if it's a Fire type. Once it drains, look for what it left behind.
- **Three shrines,** one on an ice, a storm and a fire island, are home to the legendary birds.
- **The Sky Pavilion,** where Mew lives, is hidden in thick clouds somewhere among them.

<table>
<tr>
<td align="center"><img src="docs/readme/sky.gif" width="320" alt="Flying up through an opening in the clouds, and over a sky island"><br>The way up</td>
<td align="center"><img src="docs/readme/mew.gif" width="320" alt="Flying over the Sky Pavilion to Mew"><br>The Sky Pavilion</td>
</tr>
</table>

### Under the ground

All caves lead to one giant underground of rooms and tunnels. It has ten biomes of its own, each with its water, trees and plants, including a primeval cave where fossil Pokémon survived.

![The ten biomes of the underground: acid, jungle, crystal, lava, spring, desert, ice, swamp, rock and the primeval cave](docs/readme/underground.png)

Most kinds of rooms also come as giant caverns, with stronger Pokémon and pits. Jump down the ledge of a pit, smash the boulders at the bottom for rare items or a fight, and leave by the stairs. The acid caverns bubble and have geysers.

<table>
<tr>
<td align="center"><img src="docs/readme/acid.gif" width="320" alt="Walking past geysers and a pit in an acid cavern"><br>An acid cavern</td>
<td align="center"><img src="docs/readme/pit.gif" width="320" alt="Jumping into a pit in a jungle cavern, smashing a boulder and leaving by the stairs"><br>A pit in a jungle cavern</td>
</tr>
</table>

### On and under the sea

You surf on your own Pokémon, and in the water everyone is only seen from the waterline up. Where it's deep, DIVE takes you to the sea floor, with its own Pokémon, clams with treasure, and sunken ruins.

<table>
<tr>
<td align="center"><img src="docs/readme/surf.gif" width="320" alt="Wading into the sea, then surfing on Lapras"><br>Out to sea on Lapras</td>
<td align="center"><img src="docs/readme/dive.gif" width="320" alt="Diving to the sea floor"><br>The sea floor</td>
</tr>
</table>

## Living in the wild

<table>
<tr>
<td align="center" width="50%"><img src="docs/readme/craft.gif" width="320" alt="Smashing a rock and crafting a Poké Ball"></td>
<td align="center" width="50%"><img src="docs/readme/follow.gif" width="320" alt="Pikachu follows the player and rolls in the grass"></td>
</tr>
<tr>
<td valign="top"><b>Harvest and craft.</b> Press A in front of a tree, a rock or loose ground to gather materials, then make balls, medicine and tools anywhere. There are more than 50 recipes, most of them based on Pokémon Legends: Arceus.</td>
<td valign="top"><b>Bring a friend.</b> Any Pokémon of your party that can walk can follow you. Talk to it to see how it feels, or let it live in a place it likes, where it finds gifts for you and may have eggs. The surface, the sky and the underground have room for 20 each.</td>
</tr>
<tr>
<td align="center"><img src="docs/readme/campfire.gif" width="320" alt="Cyndaquil lights a campfire at night, and the player sleeps until the morning"></td>
<td align="center"><img src="docs/readme/battle.gif" width="320" alt="A battle between Charizard and Pinsir"></td>
</tr>
<tr>
<td valign="top"><b>Camp at night.</b> Fire Pokémon can light a campfire, also in caves, underground and in the sky. Sleep next to it to heal your party and wait for the morning. Fire, Electric and Ghost Pokémon also glow in the dark.</td>
<td valign="top"><b>See more in battle.</b> The move menu shows the category, type, effectiveness, power and accuracy of each move. Battles also start faster than in the original game.</td>
</tr>
</table>

The bag has room for every item, up to 255 of each. It sorts them by itself into medicine, balls, berries, materials, other items and key items.

To play faster, set FIELD MOVES to FAST in the options. Your Pokémon then use their moves right away, without questions or text, and what you get is shown for a moment at the top right while you keep walking.

Your Pokémon help you get around, whatever moves they know: depending on their species and type, they can let you ride, fly, surf or dive, light up the night, or keep wild Pokémon away.

They get better at it when they evolve:

| | Cut, smash, dig, headbutt | Ride, fly, surf, dive | Repel |
|---|---|---|---|
| **First stage** | Small things: bushes, small trees, single rocks, soft ground | Slowest | Wild Pokémon up to its own level |
| **Second stage**, or never evolves | Also tall trees, piles of rocks, harder ground | Faster | Up to 10 levels above its own |
| **Last stage**, or legendary | Everything: giant trees, veins, treasures | Fastest | All |

Some are faster than others of their stage. Dragonite flies a third faster than you run, and nobody can keep up with it.

## Build a home

Trees give wood and rocks give stone. Choose BUILD in the START menu to use them anywhere on the surface. Taking something back returns all of what it cost.

**Teleport pads** connect up to 16 places on the surface. Give each one a name, then press A on a pad and choose another one. You need a Pokémon in your party that can use Teleport, such as an Abra.

<table>
<tr>
<td align="center" width="50%"><img src="docs/readme/build.gif" width="320" alt="Building an L-shaped house piece by piece, furnishing its L-shaped room, and houses in two other styles"></td>
<td align="center" width="50%"><img src="docs/readme/home.gif" width="320" alt="Two Pokémon in a fenced yard, picking a berry in a garden, and the lamps of a house at night"></td>
</tr>
<tr>
<td valign="top"><b>Houses of any shape.</b> Put roofs, walls, windows and doors one by one. They look like the biome, or like the one of three styles you choose. Walk in through a door: the room has the shape of the building.</td>
<td valign="top"><b>And what goes around them.</b> Fences, hedges, paths, gates that only you can go through, gardens, lamps that light up the night, and teleport pads.</td>
</tr>
</table>

- **Furniture:** a bed heals your party and is where you wake up after losing, a PC opens your boxes, and a link machine leads to the Cable Club. There are also tables, shelves, rugs, plants and more.
- **Gardens:** plant a berry, and pick 3 to 6 of them two days later (48 minutes). A card tells what grows there and how long it takes.
- **Yards:** wild Pokémon don't appear behind a closed fence. Those of yours that live there gather wood and stone for you.
- **Houses are on the map,** so you find your way back.

## Legendary Pokémon

Each world hides one of each. Some wait at the bottom of a dungeon, some at a shrine in the sky, and some have to be called.

- **Articuno, Zapdos and Moltres** each have a shrine on one ice, storm or fire island. You hear their cry when you're close.
- **Raikou, Entei and Suicune** live below the last floor of a cave, a volcano and an ice cave. It's silent above their lairs.

<table>
<tr>
<td align="center"><img src="docs/readme/articuno.gif" width="320" alt="Meeting Articuno at its shrine on an ice island"><br>Articuno at its shrine in the sky</td>
<td align="center"><img src="docs/readme/celebi.gif" width="320" alt="Celebi appears at its shrine"><br>Celebi at its forest shrine</td>
</tr>
</table>

## A new interface

The menus are pages of a notebook, like in PokéWilds: the Pokédex tells where each species lives in your world, the bag sorts itself into six pockets, and the PC shows the box and your party as small sprites on one page.

![The START menu, the Pokédex, the page of a species, where it lives, the party, the stats of a Pokémon, the bag and crafting](docs/readme/menus.png)

SELECT has four shortcuts, one for each direction of the D-pad, like the registered items of Omega Ruby and Alpha Sapphire. Each one uses an item, such as the map, or an ability of a Pokémon in your party, such as FLY or RIDE. They are small bubbles around your character: the Pokémon, with a symbol for its ability.

<img src="docs/readme/select.png" width="320" alt="The SELECT menu, with the map, FLY, DIVE and CAMPFIRE in small bubbles around the player">

## Controls

| Button | What it does |
|---|---|
| Hold B | Run |
| A | Talk, harvest, surf, dive, pick berries, sleep at a campfire |
| A or B while flying | Land, or go back down from the sky |
| A while flying over the shadow of a cloud | Go up to the sky (B still lands) |
| SELECT, then a direction | Use a shortcut, or choose one if it's empty. The map is on UP |
| SELECT twice, then a direction | Change a shortcut |
| START | Pokédex, party, pack, crafting, building and saving |
| While building: A, START, SELECT | Place a piece (or take one back with REMOVE), choose another, stop |
| A Pokémon in the party menu | FLY, RIDE, CAMPFIRE, FOLLOW and its other abilities |

## Building the ROM

No ROM is provided here. You need `make`, `gcc`, `git` and [**rgbds 1.0.4**](https://rgbds.gbdev.io/install); [INSTALL.md](INSTALL.md) explains how to install them on each system.

```bash
git clone https://github.com/WashmaButt/pokewildcrystal
cd pokewildcrystal
make
```

This makes `pokecrystal.gbc`, which runs in emulators that support the Game Boy Color and MBC5 with 128 KB of save data (see below). `make compare` is of no use here, since the game no longer matches the original.

## Good to know

- **Save files:** they have 128 KB, four times as much as in the original game, so the emulator or cartridge has to support MBC5 with 128 KB of RAM. Saving and loading was tested with Gambatte, mGBA and SameBoy. The game says so and stops if there's less room. Save files of older versions still work, but those from before the world was made larger get a new one: what was built is paid back, and the Pokémon that lived outside wait at the camp.
- **Time:** the game has its own clock, which doesn't depend on the cartridge or the emulator. A day takes 24 minutes, and the time only goes on while you're playing.
- **Compatibility:** the data of Pokémon is stored as in the original game. Trades and link battles between two copies of this game were tested in an emulator. An early version also traded with an unmodified Crystal; this hasn't been tested again.
- **Not tested:** real hardware, and the Time Capsule with the first generation.
- **Removed:** the maps, story and trainers of Johto and Kanto can't be played anymore.

## Where the code is

| Files | Contents |
|---|---|
| [`engine/overworld/wild*.asm`](engine/overworld) | World generation, sky, underground, sea, weather, music, harvesting, crafting, followers, legendary Pokémon |
| [`wildbuild.asm`](engine/overworld/wildbuild.asm), [`wildhouse.asm`](engine/overworld/wildhouse.asm), [`wildgarden.asm`](engine/overworld/wildgarden.asm), [`wildpen.asm`](engine/overworld/wildpen.asm), [`wildpads.asm`](engine/overworld/wildpads.asm) | Building, houses, gardens, yards and teleport pads |
| [`wildstages.asm`](engine/overworld/wildstages.asm), [`wild_mon_stages.asm`](data/wild/wild_mon_stages.asm) | What each evolution stage can do, and how fast each Pokémon is |
| [`home/wild_page.asm`](home/wild_page.asm) | Coordinates in the 1024×1024 world |
| [`engine/overworld/select_menu.asm`](engine/overworld/select_menu.asm) | The shortcuts of SELECT |
| [`data/wild/`](data/wild) | Which Pokémon live where, harvests, recipes, lines and gifts |
| [`engine/pokedex/notebook.asm`](engine/pokedex/notebook.asm) | The notebook style of the Pokédex |
| [`engine/battle/battle_ui.asm`](engine/battle/battle_ui.asm) | The battle interface |

[`docs/free_ram.md`](docs/free_ram.md) lists the memory that is still free. For the parts that come from the original game, see pret's [documentation](https://pret.github.io/pokecrystal/), [wiki](https://github.com/pret/pokecrystal/wiki) and [FAQ](FAQ.md).

## Credits

- [**pret/pokecrystal**](https://github.com/pret/pokecrystal), the disassembly this is built on, and the tutorials of its wiki. You can find pret on [Discord](https://discord.gg/d5dubZ3).
- [**PokéWilds**](https://github.com/sheerst/pokewilds) by sheerst and its artists, for the idea, many rules and a large part of the tiles, such as those of the ice and storm islands.
- [**Polished Crystal**](https://github.com/Rangi42/polishedcrystal) by Rangi42 and contributors, for the battle interface, icons, berry trees, Navel Rock, the ground of the volcano and the idea of colors that vary with stats.
- [**Pokémon Orange**](https://github.com/PiaCarrot/pokeorange) by PiaCarrot and contributors, for the tiles of the sky islands, with the cracked rock of the fire islands, and the shrines of Articuno, Zapdos and Moltres.
- [**Black and White 3: Genesis**](https://github.com/AzureKeys/PolishedBW3G) (Polished Crystal version) by AzureKeys and contributors, for the water and some trees of the underground, the flames of the fire islands, and the flower box for houses.
- [**Polished Coral**](https://github.com/pkmncoraldev/polishedcoral) by pkmncoraldev, Nuuk and the other artists in its credits, for the other trees, corals, cacti and giant flowers of the underground, and the lamps, rugs and potted plants for houses.
- The artists of the overworld sprites, listed in [`gfx/wild_mons.asm`](gfx/wild_mons.asm), and of the party icons, listed in [`gfx/icons.asm`](gfx/icons.asm).

This project isn't affiliated with Nintendo, Creatures, GAME FREAK or The Pokémon Company, who own Pokémon.
