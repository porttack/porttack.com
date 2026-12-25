---
layout: page
title: "Build Lab: Classroom Mod (roster, plots, spots, freeze, lock, pause)"
permalink: /build-lab/classroom-mod/
redirect_from:
  - /build-lab-classroom-mod/
---

<!-- DRAFT NOTES (delete before publishing)
Source is in /build-lab/mod/classroom/ (init.lua, activity.lua, roster.lua, plots.lua, spots.lua, viewing.lua, limits.lua, mod.conf). Tested on the real 5.15.0 server image against a copy of the period 1 backup
world: about 70 checks pass (roster refuses unlisted names and wrong capitals, staff are recognised from the real accounts, the edges of the plot to the block, invite and uninvite,
lock beats plots, roster add and remove update roster.txt, refusals reach the activity log, address changes are noticed). NOT tested, because each needs a real connected player: freeze, the banner, /spot, /spotall, /visit, /gallery, /grade, /who, the activity log's JOIN and LEAVE lines, the staff alert for a new address, the "not your spot" message, the real right-click on a blocked item, whether VoxeLibre
honours the protection for every kind of placing and digging, and whether students without the shout privilege can use /invite and /spot. Try them with one student account first. -->

A server mod for classroom control. It runs on the server only, so the student Macs need nothing installed. The source is short and readable, in [build-lab/mod/classroom](/build-lab/mod/classroom/init.lua).

## What it does

**Who can join (roster).** Only names on your class list can join, so students can't create accounts of their own. A student on the list chooses their own password the first time they join. Staff can always join. If there's no list, anyone can join.

**Where students can build (plots).** Each student has one plot and can place and dig only there. A plot is 20 blocks wide (east and west) around X = computer number × 20, and 100 blocks long (north and south), centered on the class row Z. With the default row Z = 50, it runs from Z = 0 to Z = 99. The long direction gives advanced students room to build big. Everything else is off limits to a student: other students' plots, the spawn area, open ground. A student who tries gets a message, and nothing changes. Staff are never limited. Explosions and mods aren't affected, so keep `mcl_explosions_griefing = false`.

Classes in separate worlds can all use Z = 50. Two classes in one world need rows at least 100 apart, such as Z = 50 and Z = 150, or their plots overlap. You can change the size in `data/main-config/minetest.conf` with `classroom_plot_width` (default 20) and `classroom_plot_length` (default 100).

**Getting to a spot.** `/spot` sends a student to their plot, so they don't type coordinates or need the teleport privilege.

**Looking at each other's work.** `/visit NAME` lets anyone go and look at a classmate's plot, and the plot stays protected, so looking is all they can do. `/gallery` is a gallery walk: each press sends every student to the next classmate's plot, so the whole class moves through the room's builds together. `/grade` is for you: it takes you to each student's plot in turn, with the student's name and a count, so you can walk the class and grade.

**What students can place and use (an allowlist).** Students can place and use only building blocks. Everything else is off by default: potions, spawn eggs, redstone parts, weapons, tools, food, buckets, TNT, and whatever turns up next. You don't have to think of each one, because anything not on the allowed list doesn't work for a student. They can still dig with their hands and still pick items up, and a student who tries to use something else gets "That item is not allowed in this class." Staff are exempt.

VoxeLibre labels its plain building blocks (stone, wood, glass, wool, slabs, stairs, concrete and so on), about 1,000 of them, and that label is the default allowed list. The label is deliberately strict. It leaves out decorations, so fences, glass panes, torches, ladders, signs, flowers, doors and beds won't work until you allow them. Add one line to `data/main-config/minetest.conf` to allow all of those:

```
classroom_allowed_items = group:building_block, group:deco_block
```

`group:deco_block` also covers a few things you may not want, like mob spawners and anvils, so a short never-allowed list always wins. It's the setting `classroom_blocked_items`, and by default it holds spawn eggs, TNT, the lava bucket, mob spawners and bedrock. You can allow any single item by name, such as `mcl_blackstone:blackstone` (blackstone and basalt aren't labelled as building blocks). It stops a student's own placing and using. It doesn't stop a machine, so a dispenser wired up with redstone can still fire an egg.

To go back to the old behavior, where everything works except a list, set `classroom_item_mode = blocklist`. That's right for a survival world, where students need tools and food. `classroom_item_mode = off` removes the item rules altogether.

**Who's on, and who was.** The mod keeps a log of every join, leave and refusal with the network address each came from. If a student's name turns up from an address it hasn't used before, any staff member online gets an alert. `/who` shows who is on now.

**Class control.** Freeze, lock and pause, as before.

| Command | Who | What it does |
|---|---|---|
| `/roster` | staff | Show the class list. |
| `/roster list [CLASS]` | staff | The class list grouped by class number, or just one class. |
| `/roster add NAME [computer] [cN]` | staff | Add a name, with a computer number and a class, for example `/roster add MariaC 12 c3`. |
| `/roster class N NAME ...` | staff | Put one or more students in class N (0 to 10; 0 means no class). |
| `/roster check` | staff | Lists computer numbers used by more than one student. They share a creative plot. |
| `/roster remove NAME` | staff | Take a name off the list. |
| `/roster reload` | staff | Read `roster.txt` again after you edit it by hand. |
| `/spot` | anyone | Go to your plot. |
| `/spot NAME` | staff | Send one student to their plot. |
| `/spotall` | staff | Send every student to their plot. |
| `/visit NAME` | anyone | Go and look at a classmate's plot. |
| `/gallery` | staff | Send every student to the next classmate's plot. Press again for the next one. |
| `/gallery N` | staff | Shift everyone N plots along. |
| `/gallery stop` | staff | Send everyone back to their own plot. |
| `/grade` | staff | Go to your first student's plot, or the one you were last at. |
| `/grade next`, `/grade prev` | staff | Step through the plots. Wraps at the ends. |
| `/grade NAME` | staff | Go to one student's plot. |
| `/grade list` | staff | The students in order, with their computer and row, and who is online. |
| `/who` | staff | Who is online, with addresses and how long. |
| `/logins [n]` | staff | The latest n joins, leaves and problems (10 by default), newest first, as "3 min ago". A `!` marks a refused name or a new address. |
| `/activity [n]` | staff | The same events as raw log lines, with full times. |
| `/resetaddress NAME` | staff | Forget the addresses a name has used. |
| `/invite NAME` | anyone | Let a classmate build in your plot. |
| `/uninvite NAME` | anyone | Take that back. |
| `/clearinvites` | staff | Forget every invitation. |
| `/freeze`, `/unfreeze` | staff | Hold students in place, or let them move. |
| `/lock`, `/unlock` | staff | Stop all student building, or allow it again. |
| `/pause`, `/resume` | staff | Freeze and lock together, with a banner. |
| `/classroom` | staff | Show whether it's frozen or locked, and who is online. |

**Staff means any account with the `server` privilege.** The server owner has it automatically. To make another teacher staff, run `/grant THEIRNAME server` (or `/grant THEIRNAME all`). Freeze, lock and invitations reset when the server restarts. The roster and the plots come from the file, so they don't.

## The roster file

The list is a plain text file called `roster.txt` in the world folder. One student per line, with the computer number and, optionally, the Z row:

```
# name computer [z]
EricB 7
MariaC 12
AvaL 3 100
```

- Names must match exactly, capital letters included. Lines starting with `#` are ignored.
- Without a Z, the student gets the default row, 50. Change it with `classroom_default_z = 50` in `data/main-config/minetest.conf`. A class that shares the world but uses another row puts its Z on each line.
- A name with no computer number can join but has no strip, so they can't build until you add one. In class, `/roster add EricB 7` does it in seconds.
- The file is read again every time someone tries to join, so you can edit it without a restart.

To make the roster from a class list, put it in `~/luanti/class.txt`, one student per line: first name, last name or last initial, then the computer number. This replaces the whole roster file. Run it from `~/luanti`, and use `data` instead of `data2` for the world on 30000:

```
curl -fsSL -o make-roster.sh https://porttack.com/build-lab/mod/make-roster.sh
bash make-roster.sh class.txt data2
```

It writes `EricB 7`, `EmmaN 10` and `MariaC 12` from `Eric Brown 7`, `Emma N 10` and `Maria De La Cruz 12`. If it can't find a file, it says so. It lists any line it skipped and warns about duplicates. Fix duplicate names by hand, for example `EricB2`. To make a whole new world with a roster, see [Create or Reset a World](/build-lab/second-world/).

Don't also run the separate `whitelist` mod. The roster does the same job.

## Install it

Run on the server Mac. This is for the world on port 30000. Use `data2` and `luanti2` for the world on 30001.

```
cd ~/luanti
mkdir -p data/mods/classroom
for f in init.lua activity.lua roster.lua plots.lua spots.lua viewing.lua limits.lua mod.conf; do
  curl -L -o data/mods/classroom/$f https://porttack.com/build-lab/mod/classroom/$f
done
grep -q "load_mod_classroom" data/worlds/world/world.mt || echo "load_mod_classroom = true" >> data/worlds/world/world.mt
```

Add your roster (see above), then restart:

```
docker compose restart luanti
sleep 30
docker compose logs luanti | tail -5
```

For the second world:

```
cd ~/luanti
mkdir -p data2/mods/classroom
for f in init.lua activity.lua roster.lua plots.lua spots.lua viewing.lua limits.lua mod.conf; do
  curl -L -o data2/mods/classroom/$f https://porttack.com/build-lab/mod/classroom/$f
done
grep -q "load_mod_classroom" data2/worlds/world/world.mt || echo "load_mod_classroom = true" >> data2/worlds/world/world.mt
docker compose restart luanti2
```

The restart disconnects everyone in that world, so do it between classes. To confirm it loaded, join as `teacher`, press `T` and type `/roster`.

**Before you turn the roster on,** make sure `teacher` and any other staff can still get in. The server owner (`name = teacher` in the config) always can. Another teacher needs the `server` privilege on an account that already exists.

**Accounts from earlier classes.** Anyone who already has an account but isn't on the roster is refused after you add the file. That includes test accounts. Add them with `/roster add NAME` if you need them.

## Settings

These all go in `data/main-config/minetest.conf` (or `data2/...`), and need a restart of that world.

| Setting | Default | What it does |
|---|---|---|
| `classroom_default_z` | 50 | The class row for roster lines with no Z. |
| `classroom_plot_width` | 20 | How wide a plot is, and the spacing between plots. |
| `classroom_plot_length` | 100 | How long a plot is. |
| `classroom_plot_columns` | 0 | Plots per row. `0` puts every computer in one long row along X. With `6`, computers 1 to 6 are the first row, 7 to 12 the next, and so on, which keeps a class in a compact block. The new-world script uses 6. |
| `classroom_hub` | false | Turn on the [hub world](/build-lab/hub-world/): a neutral hub and creative, survival and PvP areas reached by portals. |
| `classroom_hub_y` | 200 | Height of the hub platform. |
| `classroom_creative_y` | 250 | Height of the flat grass floor the plots sit on in a hub world. |
| `classroom_ocean_depth` | 24 | How deep the water is in the ocean area of a hub world. |
| `classroom_ocean_wildlife` | 10 | Fish and squid to keep near each student in the ocean area. 0 turns them off. |
| `classroom_max_computer` | 36 | The highest computer number, which sizes the creative area in a hub world. |
| `classroom_play_radius` | 300 | How far from the middle of their class's survival or PvP world a student can walk, in blocks. 0 means no edge. Run `/pregen all` after changing it. |
| `classroom_pregen_on_start` | false | Run `/pregen all` about 20 seconds after the server starts. For a run with no console: set it, start the server, then remove it. |
| `classroom_lag_watch` | true | The lag watcher: when the server lags and there are hostile mobs, it removes them and turns spawning off until it recovers. `false` turns it off. |
| `classroom_lag_high`, `classroom_lag_ok`, `classroom_lag_min_players` | 0.4, 0.15, 4 | Seconds of lag that trip the watcher, seconds that count as recovered, and the fewest players online for it to act. |
| `classroom_plots` | true | Set to `false` to switch plots off, for a world where students need to dig anywhere, such as a [survival world](/build-lab/survival-world/). The roster, the lock and the other tools still work. |
| `classroom_item_mode` | `allowlist` | `allowlist`: students can use only the allowed items. `blocklist`: everything works except the never-allowed list (for survival). `off`: no item rules. |
| `classroom_allowed_items` | `group:building_block` | What counts as allowed in allowlist mode. Item names and `group:` entries, separated by commas. Add `group:deco_block` for decorations. |
| `classroom_blocked_items` | spawn eggs, TNT, lava bucket, mob spawner, bedrock | Never allowed, even if the allowed list covers it. `none` for nothing. |

## Gallery walk and grading

**A gallery walk.** Plots are visited in roster order, by class row and then computer number. A good routine:

1. Tell students to stop building and type `/lock` as teacher, so nobody changes anything while looking.
2. Type `/gallery`. Every student lands above the next classmate's plot, with a message naming whose it is.
3. Give them a few minutes to look and write one specific observation, as on the exit ticket. Then type `/gallery` again to move everyone along one more plot. `/gallery 3` jumps ahead.
4. When you're done, `/gallery stop` sends everyone back to their own plot, and `/unlock` lets them build again.

A student never lands at their own plot, so everyone sees someone else's work each step. Students who are absent still have a plot, so their work gets seen too.

**Grading.** Type `/grade` to go to the first student's plot. The message tells you the student, the computer number, and where you are, such as "3 of 18: EricB, computer 7." Then `/grade next` for the following one and `/grade prev` to go back. `/grade EricB` goes to one student, and `/grade list` shows the whole order. You land high above the plot, so press `K` to fly and look around. You can also use `/spot NAME` to send a student to you, if you want to talk about their build with them.

**On their own.** `/visit NAME` lets a student go and look at a classmate's work, for example during a work session when a student wants to see how someone else built something. If you'd rather not allow that during a class, `/freeze` stops it.

## Logins, logs and shared passwords

Here is what `/logins` looks like:

```
2 online now. Last 4 events, newest first (! means look at this):
  1 min ago    LEAVE    DanB 12 min
! 3 min ago    NEWADDR  EricB 10.0.0.9 (before: 10.0.0.5)
  3 min ago    JOIN     EricB 10.0.0.9
! 9 min ago    REFUSED  Stranger 10.0.0.31 not on the class list
```

- **Two logins at once.** Luanti already refuses a second login under a name that is currently connected, and it logs the attempt as "tried to connect, but player with same name is already connected." You don't have to set anything up.
- **What's recorded.** Luanti's own server log has a line for every join (with the address) and every leave. To see them, run `docker compose logs luanti | grep -E "joins game|leaves game|same name"`. The mod keeps a cleaner, permanent copy in the world folder at `data/worlds/world/activity.log`, with refusals and address changes added. In the game, `/logins` shows the last ten events with how long ago each was and a `!` on anything to look at, `/activity 20` shows the raw lines, and `/who` shows who is on now.
- **Someone using another student's name.** A password can't be stopped from being shared, and the server can't see which student is at the keyboard. What the server can do is notice. If a name joins from an address it hasn't used before, the staff alert says so. A new address isn't proof, because a Mac can get a new address from the school network and a student can change seats. It tells you whom to ask. If it's a false alarm, `/resetaddress NAME` clears the history.
- **While the real student is offline,** only a password stops someone else. That's why the norm "keep it to yourself" matters, and why you can reset a password with `/setpassword NAME newpassword` as soon as there's a doubt.

## Students no longer need to type coordinates

With the roster in place, a student types `/spot` and lands in their plot. You can send the whole class at once with `/spotall`. This also means you can stop giving new accounts the `teleport` privilege. In `data/main-config/minetest.conf`, change the line to `default_privs = interact, fly` and restart. Students who already have `teleport` keep it, and you can take it back with `/revoke NAME teleport`.

## Try it with student accounts first

None of this has been used by a real student yet. Before class, join as `teacher` on one Mac and as a student on another, and check:

1. **Roster.** Try to join with a name that isn't on the list. You should be refused, with a message about the class list. A listed name should get in and choose a password.
2. **Spot.** As the student, type `/spot`. You should land high above your strip and fall to the ground. A student with no computer number gets a message telling them to ask the teacher.
3. **Plots.** Place and break a block inside your plot. It should work. Walk outside it and try again. It should refuse, with a message saying it isn't your spot. Also try a spot about 80 blocks along the plot, which should work.
4. **Invite.** From a second student, `/invite` the first. The first should now be able to build in the second's plot.
5. **Lock.** As teacher, `/lock`. The student shouldn't be able to build anywhere, even in their own strip. `/unlock` should restore it.
6. **Freeze and pause.** `/freeze` should hold the student in place. `/pause` should add a banner. `/resume` should undo both.
7. **Who is on.** As teacher, type `/who`, `/logins` and `/activity 10`. You should see the student, the address and the joins. Then join as the same student name from a different Mac. You should get an alert about a new address.
8. **Gallery and grading.** With two or more students on the roster, `/lock`, then `/gallery`. Each student should land at the next classmate's plot. Try `/gallery stop`. Then, as teacher, try `/grade`, `/grade next` and `/grade list`.
9. **Allowed and not allowed.** As a student, place a stone block, a slab and a glass block. They should work. Then try a torch, a sword, a spawn egg, TNT and a lava bucket. Each should be refused with "That item is not allowed in this class." Try eating or drinking something too. As teacher, all of those should work.
10. **Anything unusual.** If you find another way to flood the world with something, tell me which.

If any step doesn't work, tell me what you saw and I'll fix it.

## Taking it out

```
cd ~/luanti
rm -rf data/mods/classroom
sed -i '' '/load_mod_classroom/d' data/worlds/world/world.mt
docker compose restart luanti
```

## How it works, briefly

- **Roster.** Before anyone joins, the mod checks their name against `roster.txt` and refuses names that aren't on it. Creating an account only happens after that check, so unlisted names never get one.
- **Plots.** The engine asks `core.is_protected` before any player digs or places a node. The mod answers "protected" unless the position is inside that student's plot, or one they were invited to.
- **Spots.** `/spot` moves the player to X = computer × 20 at your row's Z, at height 150.
- **Activity.** The mod writes a line to the log on every join, leave and refusal, and remembers the last ten addresses each name has joined from.
- **Freeze** attaches each student to an invisible object, which stops walking but not looking around. **The banner** is a line of text on each student's screen.

It's a few hundred lines of Lua across six short files, so it would also make a good project for the high school mod unit in the [plan](/build-lab/).
