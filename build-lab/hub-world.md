---
layout: page
title: "Build Lab: The Hub World"
permalink: /build-lab/hub-world/
---

<!-- DRAFT NOTES (delete before publishing)
One world with a neutral hub and four places reached by portals, run natively on a Mac with no Docker (build-lab/mod/hub-local.sh).
Tested with REAL Luanti 5.15.0 clients on macOS, scripted by a test mod, in scratch folders: a student walked through every portal and a teacher (staff) account
walked through three of them. About 70 checks pass. The one check that failed was a wrong expectation in the test (the layer below an exhibit floor), re-checked directly.
NOT tested: how it looks (nobody has seen the platform, portals or labels by eye), walking into a portal by hand (the test moved the player into it), two real students
fighting, arrows, hunger and death, a whole class at once, the load of generating map in the survival and PvP areas, and the --terminal console. -->

One world on one port. Students start on neutral ground in the sky, the **hub**, and walk through one of five gates. Each place has its own rules, and the rules follow the student. A text label for each portal is shown on the screen of anyone standing in the hub, so you don't have to know the colors.

| Place | Portal | Game mode | Building | Fighting | Items |
|---|---|---|---|---|---|
| **Hub** | | creative | nobody builds | none | building blocks only |
| **Creative** | blue | creative | only in your own 100 × 100 plot, on a flat grass floor | none | building blocks only |
| **Ocean** | teal | creative | only in your own 100 × 100 plot, on the sea floor under 24 blocks of water | none | building blocks only |
| **Survival** | green | survival | dig and build anywhere | none between students | everything except spawn eggs, TNT, the lava bucket, spawners and bedrock |
| **Survival with PvP** | red | survival | dig and build anywhere | students can hurt each other | same as survival |
| **Museum** | gold | creative | look only | none | building blocks only |

- **Landings are always on solid ground,** never a drop from the sky. The creative portal puts a student in the middle of their own plot if they're on the roster with a computer number, and in the middle of the creative area if not. The survival portals find a spot on land, away from the sea and beaches, and prefer high ground.
- **The creative area is a flat grass floor** in the sky at height 250, so every plot is level and dry. Natural terrain can be sea or mountain, which is no place to build.
- **Every creative plot has a visible border:** a line of stone brick around the edge of the plot with a glowstone block at each corner, laid in the floor layer. A student can see where their plot ends before the game refuses a block. The server adds the border on its own the first time it starts after the creative floor is built or grows, and only touches the floor layer, so students' builds are not affected. The border blocks are inside the student's own plot, and neighbouring plots show a double line.
- **The sea floor is a habitat map, not a flat sand sheet.** Large patches of coral reef (living, with about a third bleached and dead, to talk about what bleaching does), rocky ground with gravel and sea pickles, seagrass meadow, kelp forest (4 to 15 blocks tall), and hydrothermal vent chimneys of basalt and blackstone with magma on top. These follow the kinds of environments the MATE manuals ask students to know. The 11 × 11 patch in the middle of every plot stays clear sand, so a plot starts flat. Fish, salmon, squid and glow squid spawn near students in the ocean, topped up every 15 seconds. VoxeLibre has no crabs, basket stars, turtles or whales, so those are not here. The setting `classroom_ocean_wildlife` (default 10) is how many animals to keep near each student; 0 turns them off.
- **The ocean is the same layout under water.** Each student's plot is on a sand floor with 24 blocks of water above it, held in by an invisible wall. Blocks can be placed in water, and in creative mode students can't drown. They land on the sea floor in the middle of their own plot.
- **Walking from one place to another swaps the student's inventory,** so what they carry in survival stays in survival, and what they built up in creative is there when they come back. The survival area and the PvP area each keep their own.
- **Staff are switched too,** so you see what a student sees, and survival really is survival for you. But you're never held in an area or limited in what you can build. `/gamemode creative` changes yours.
- A student found outside every place is sent back to the hub, and `/hub` takes anyone home.

This runs on a Mac with no Docker. The Luanti app you already have is the server.

## 1. Run it

On the Mac that will run the server, in Terminal:

```
mkdir -p ~/luanti-hub && cd ~/luanti-hub
curl -fsSL -o hub-local.sh https://porttack.com/build-lab/mod/hub-local.sh
bash hub-local.sh
```

The first time it downloads what it needs (the Luanti app if you don't have one, and the VoxeLibre game, checked against a known checksum), builds the world, and starts the server in that Terminal window. It takes a minute or two, and the hub, the museum and the creative floor are built on the first start. Everything lives in the folder `~/luanti-hub`, and your normal Luanti data isn't touched. Press Control-C, or close the window, to stop it.

- **A different port:** `PORT=30001 bash hub-local.sh`. The default is 30000.
- **A class list for the roster:** put `class.txt` in the folder you run it from, one student per line, like `Eric Brown 7`. The script builds the roster, so only your students can join, and the computer number decides each plot. Without one, anyone who can reach the server can join.
- **Starting over:** `bash hub-local.sh reset` saves a backup in your home folder, wipes the world, and sets it up again.
- **Keep the Mac awake** while it runs, or the server stops: `caffeinate -i bash hub-local.sh`.
- **Updating the mod** after a change on this site: run `bash hub-local.sh` again. It downloads the latest files and restarts the server. If the hub layout changed, it rebuilds the hub by itself.

## 2. Join it and look around

1. Open the Luanti app. Go to Join Game, enter `localhost` and the port (or the Mac's network address, from other computers), and the name `teacher`. Choose a password.
2. In the game chat, type `/grantme all`. The owner account doesn't get teleport, time or rollback until you do.
3. You're standing at the middle of a round hub platform. Five gates stand on an arc in front of you, like a semicircle, about 24 blocks away. Each is an upright iron ring with nine glowing chevrons and a glowing disc across the middle, in the style of a Stargate: blue for creative, teal for the ocean, green for survival, red for survival with PvP, gold for the museum. The name of each is shown on your screen.
4. Walk into a portal. `/hub` goes home. `/area creative`, `/area ocean`, `/area survival`, `/area pvp` and `/area museum` take you straight to a place. `/hub status` says how many students are in each. `/world list` shows which places are open. `/world close ocean` closes a place: its gate is labelled CLOSED, students can't enter, and any inside go back to the hub within a second. `/world open ocean` opens it again, and `all` works for both. Staff can still enter a closed place with `/area`. Other names work everywhere a place is named: build for creative, sea, reef or underwater for ocean, wild or adventure for survival, arena or fight for pvp, gallery or exhibit for museum. The closed list is saved with the world. `/world send STUDENT` brings one student back to the hub, and `/world send STUDENT ocean` takes them somewhere else. `/world ban STUDENT ocean` keeps one student out of a place (`all` for every place): if they are inside they go home, and the gate turns them away after that. `/world unban STUDENT ocean` lifts it, and `/world unban STUDENT` lifts all of that student's bans. `/world bans` lists who is banned from what. Bans are saved with the world and apply to students only, not staff. `/hub build` rebuilds the platform if you break it. The museum, creative and ocean floors are built once and then left alone, because students' work lives there. `/hub rebuild ocean` (or `museum`, `creative`) erases that floor and builds it again.

## 3. The museum

The museum is a gallery of good builds. For now it copies creative plots, not ocean plots. Students can walk and fly around it and look, but they can't build, break or change anything. You put builds in by copying a student's plot.

```
/museum add EricB My Dragon
```

That copies EricB's plot (everything from the lowest ground in it up to the highest build, at most 120 blocks tall) into the next free exhibit, and puts "EricB: My Dragon" on the screen of anyone in the museum. The build lines up with the museum floor. It takes a few seconds. Notes:

- The student has to be on the roster with a computer number, because that's how the plot is found.
- Blocks and their rotation are copied. **Chest contents and sign text are not.** Neither are animals or other moving things.
- There are 36 exhibits, each 100 × 100, in a grid of 6, with a plaza at the entrance and a return portal to the hub.
- `/museum list` shows what's in it. `/museum go` takes you to the plaza, and `/museum go 3` to exhibit 3. `/museum remove 3` clears exhibit 3. The student's own plot is not changed by any of this.

## 4. Test it as a student

Staff aren't limited, so to see the building and item rules you need a non-staff account. The easiest is a second Luanti window on the same Mac with its own settings, so it doesn't disturb your teacher window:

```
mkdir -p ~/luanti-hub/testclient
HOME=~/luanti-hub/testclient ~/Applications/luanti.app/Contents/MacOS/luanti
```

(Use the path to your Luanti app if it isn't in `~/Applications`.) A second Luanti opens. Join as a name that isn't `teacher`, such as `TestS`. If you made a roster, the server will refuse the name until you add it, so in your teacher window type `/roster add TestS 1`.

Then walk the student through this list:

1. **Hub.** You start on the platform, in creative mode. You can fly. You can't place or break anything. Try a sword or a potion: it says "That item is not allowed here." Look for the five text labels.
2. **Creative portal.** You land on the grass floor, in the middle of your plot. You can place building blocks in your plot only, and not outside it.
   **Ocean portal.** You land on the sea floor under water, in the middle of your plot. Place some blocks. They replace the water. You can swim up to the surface, and you can't drown.
3. **`/hub`, then the survival portal.** You land on land somewhere in the survival area, after a moment while the map is made. You're in survival mode: no flying, an empty inventory, and the creative items are not with you.
4. Dig and place something. Check that a sword and food work. Spawn eggs and TNT shouldn't.
5. **`/hub` again.** Your creative inventory is back, and the survival things are gone.
6. **The PvP portal.** Same as survival, with a separate inventory. With a second student account in this area, you should be able to hurt each other. In the survival area you shouldn't.
7. **The museum portal.** You can look and fly, and nothing can be changed. After you've copied a plot in with `/museum add`, its exhibit and label are there.
8. Fly or walk out of an area's edge. You should be sent back to the hub.

## Where students are, mobs, and dying

- `/where` opens a window (not chat, which keeps only about ten lines) listing everyone online: name, class, place and X, Z, sorted by place, with a count per place at the top. Click a name, then **Send to hub** or **Go to student**. Double-click goes to the student. **Refresh** updates the list.
- `/killmobs` removes every spawned mob that is loaded, `/killmobs survival` only those in one place. Mobs that are in unloaded map are not touched, and animals spawn again over time. The ocean's fish are topped up within a minute: set `classroom_ocean_wildlife = 0` to stop that.
- VoxeLibre has no limit per chunk. It limits mobs near each player, by kind, and in total. `mcl_mob_cap_player = 10` allows 10 mobs per player online, `mcl_mob_cap_total = 100` is the most in the whole world, and `mcl_mob_cap_hostile = 10` and `mcl_mob_cap_non_hostile = 30` cap each kind. VoxeLibre reads these once at startup, so changing them needs a restart.
- `/mobs` shows whether natural spawning is on, how many mobs are out and the server lag. `/mobs off` and `/mobs on` switch spawning live, with no restart. `/mobs near` lists the students with the most mobs within 60 blocks of them. A lag watcher does the same job on its own: when the server lag stays above `classroom_lag_high` (default 0.4 seconds) for about 6 seconds and at least `classroom_lag_min_players` (default 4) are online, it removes the hostile mobs, turns spawning off and tells staff in chat. After about 30 seconds below `classroom_lag_ok` (0.15) it turns spawning back on. If you typed `/mobs off` it leaves spawning off. `classroom_lag_watch = false` turns the watcher off.
- **Students can't walk off the edge of survival and PvP.** Each class's survival and PvP world is a square 600 blocks across (`classroom_play_radius = 300` blocks from the middle). A student who reaches the edge is put back where they stood a moment earlier and told "That is the edge of this world. Turn around." Landing spots from the portals are kept well inside it. The point is the server: terrain that nobody has visited has to be generated while the class waits, and that was the main load when a class explored survival and PvP. Staff are never held. `classroom_play_radius = 0` removes the edge.
- **`/pregen` makes the map ahead of time.** `/pregen all` generates survival and PvP for every class on the roster (and class 0), out to the edge plus 120 blocks, because the server makes map a little beyond where a student stands. `/pregen survival 1` or `/pregen pvp 0` does one world, `/pregen status` shows progress and `/pregen stop` stops it after the current strip. Ground that already exists is not touched. Run it with no students on, because it lags the server. The first run took about two and a half minutes for four 840 × 840 worlds on the Mac, and added about 120 MB to the map. There is no console on the background server, so to run it without being in the game, add `classroom_pregen_on_start = true` to `minetest.conf`, start the server, and take the line out again afterward. Run `/pregen all` again after you add a class or change the radius.
- A student who dies in the PvP area drops everything where they died, and anyone can pick it up. A death anywhere else keeps the inventory. `classroom_pvp_drops = false` turns the drop off.
- For 100 students, `classroom_max_computer = 100` makes room for 100 plots in creative and in the ocean. When you raise it, the new rows are added on the next restart and nothing already built is erased.

## Adding students and classes

Only names on the roster can join (`~/luanti-hub/world/roster.txt`). Until there is a roster, anyone who can reach the server can join. A line is `Name computer [z] [cN]`, for example `MariaC 12 c3`: computer 12, class 3. Class numbers run 0 to 10, and 0 (or nothing) means no class.

The class number picks which copy of the survival and PvP worlds a student is sent to. Each class has its own copy of both, 2500 blocks apart: class 0 is the original, class 1 is 2500 blocks to the side, and so on. Students in different classes can't see each other's builds there, can't dig them up and can't steal from them. A student found in another class's copy goes back to the hub. Creative, ocean and the museum are shared by all classes, so students' plots there come from their computer number. Staff can enter any class's copy with `/area survival 3` or `/area pvp 3`.

To swap in a fresh survival world for a class, move the class to an unused number: `/roster class 6 MariaC ...`. The old world stays on disk under the old number. Class 0 also has a world, so you can park a class there when you're done with it.

To load a class from a text file, one line per student like `Eric Brown 7`:

```
CLASSNUM=3 ADD=1 bash make-roster.sh period3.txt data ~/luanti-hub/world
```

`CLASSNUM=3` puts everyone in class 3. `ADD=1` keeps the names already on the roster, so you can load one class at a time. The old roster is saved as `roster.txt.bak`. `/roster add NAME 12 c3` adds one student, `/roster list` shows who is in which class, and `/roster check` finds two students who share a computer number, because they would share a creative plot. If a class has the same computer numbers as another class, give the second class different numbers, or the two classes will share plots.

## What's tested

Real Luanti clients joined the server and a test mod walked them through the portals, checking each step. A student account went through all five portals, and a staff account through the creative, survival and ocean ones. About 85 checks pass, covering:

- the starting spot, the round platform and wall, the five gates (ring, chevrons and a two-thick disc, with the end two facing sideways), and the five text labels with the right names
- the game mode in every place, flying on and off, and the inventory swap in both directions
- landing on solid ground with no fall damage, in the creative area (on the flat floor, in the middle of the student's own plot), and in survival and PvP (on land, in plains, savanna and forest biomes)
- the ocean (a real client saw salmon, squid and tropical fish arrive near a student, and a saved-map read showed all five habitats, kelp heights 4 to 15, and clear landing patches): landing under water on the sand floor, the water being 24 deep with air above it, the invisible wall, no damage under water, building only in your own ocean plot, and a block replacing water
- who can build where, the item rules in each place, and the rule against fighting outside the PvP area
- copying a built plot into the museum, with blocks, rotation and the floor in the right place
- the museum being look-only
- a student outside every place being sent back to the hub
- staff being switched into each place's mode like a student
- the survival and PvP edge: a real client placed inside a class's PvP world, then moved past the edge twice, was put back inside each time and told once. `/pregen` was checked on a scratch world (the ground is solid to the edge and nothing beyond it is made), and then run for real

What isn't tested yet: how any of it looks (nobody has seen the platform, the portals or the labels), walking into a portal by hand (the test moved the player into it, which runs the same code), two real students fighting, arrows, hunger and death, a whole class joining at once, and how heavy it is for the server when 30 students are spread over the survival and PvP areas.

## Where things are

| | |
|---|---|
| Hub | a round platform 68 blocks across at height 200 around X 0, Z 0, with an invisible wall round it |
| Creative area | X 40 to 660, Z −10 to 610, a flat grass floor at height 250 with your 100 × 100 plots in a grid of 6 |
| Survival area | X 3000 to 5000, Z −1000 to 1000, natural terrain |
| PvP area | X 7000 to 9000, Z −1000 to 1000, natural terrain |
| Museum | X 11900 to 12800, Z −50 to 800, a flat floor at height 250 |
| Ocean | X 15040 to 15660, Z −10 to 610, a sand floor at height 250 under 24 blocks of water |

The settings are in `~/luanti-hub/minetest.conf`: `classroom_hub` (on), `classroom_hub_y` (200), `classroom_creative_y` (250), `classroom_ocean_depth` (24), `classroom_ocean_wildlife` (10), `classroom_max_computer` (36), `classroom_play_radius` (300), and the plot and item settings from the [classroom mod page](/build-lab/classroom-mod/#settings). Restart the server after you change one. The server log is `~/luanti-hub/server.log`.

## Later: ocean work, submarines and robots

**Building under water works now.** In VoxeLibre, blocks can be placed in water, and creative players take no drowning damage. Things that don't work yet: clearing air pockets (a sponge soaks up water, but sponges may not be on the allowed list), and anything that moves.

**Submarines and robots are possible, but they're new work, and VoxeLibre doesn't have them.** It has boats and minecarts and pistons that push blocks, but no submarines and nothing programmable that moves. Here is the path I'd take, in order, and what each needs:

1. **A drivable submarine or ROV.** A vehicle the student sits in or flies by hand: forward and back, turn, up and down, slow underwater, and stopped by blocks. I can write that as a new thing in the mod. It's a moderate piece of work, and the risks are that it stays smooth over a network and doesn't get stuck in builds.
2. **A tethered ROV with a camera view,** driven from a control seat, with tasks to complete (inspect a pipe, collect an object, place something on a marker). That fits your ROV class directly. Camera views are harder, and I haven't checked what the game can do.
3. **A programmable robot.** A student writes short Lua that moves it (`forward(3)`, `turn()`, `grab()`), running in a sandbox with limits, the way the Luacontroller already does for doors. It's the most valuable and the most work, and the sandbox has to be safe so one student's code can't hurt the server.

Latitude and longitude, state names and countries, from your earlier list, could each be an area on a map with labelled places. An underwater settlement area could be the ocean with a seabed built to look like a site. None of these is built.

If you want a text console for the server, start it with `TERMINAL=1 bash hub-local.sh`. That console isn't tested here.
