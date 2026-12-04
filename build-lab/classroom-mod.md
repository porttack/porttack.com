---
layout: page
title: "Build Lab: Classroom Mod (freeze, lock, pause)"
permalink: /build-lab/classroom-mod/
redirect_from:
  - /build-lab-classroom-mod/
---

<!-- DRAFT NOTES (delete before publishing)
Source is in /build-lab/mod/classroom/. Tested on the real 5.15.0 server image: the mod loads, all seven commands register, and the lock logic behaves (a student name
is protected while locked, a blank name passes). NOT tested, because it needs a real connected player: the freeze itself (attaching a player to an invisible entity), the on-screen banner,
and whether a locked player can still use VoxeLibre spawn eggs. Try /freeze and /lock with one student account first. -->

A small server mod for classroom control. It adds commands for you, as the teacher, to hold students in place and to stop them placing or breaking blocks. It runs on the server only, so the student Macs need nothing installed. The source is short and readable, in [build-lab/mod/classroom/init.lua](/build-lab/mod/classroom/init.lua).

## What it does

| Command | What it does |
|---|---|
| `/freeze` | Holds every student in place. They can still look around. |
| `/unfreeze` | Lets them move again. |
| `/lock` | Stops students placing and digging blocks. |
| `/unlock` | Lets them build again. |
| `/pause` | Freeze and lock together, with a banner on every student's screen. |
| `/resume` | Undoes `/pause`. |
| `/classroom` | Shows whether it's frozen or locked, and how many students and staff are online. |

Staff are never frozen or locked. **Staff means any account with the `server` privilege.** The server owner has it automatically. To make another teacher staff, run `/grant THEIRNAME server` (or `/grant THEIRNAME all`). Students don't have that privilege, so they can't run the commands.

Everything resets when the server restarts, so a restart always leaves the class unfrozen and unlocked.

## Install it

Run on the server Mac. This is for the world on port 30000. Use `data2` and `luanti2` for the world on 30001.

```
cd ~/luanti
mkdir -p data/mods/classroom
curl -L -o data/mods/classroom/init.lua https://porttack.com/build-lab/mod/classroom/init.lua
curl -L -o data/mods/classroom/mod.conf https://porttack.com/build-lab/mod/classroom/mod.conf
grep -q "load_mod_classroom" data/worlds/world/world.mt || echo "load_mod_classroom = true" >> data/worlds/world/world.mt
docker compose restart luanti
sleep 30
docker compose logs luanti | tail -5
```

For the second world:

```
cd ~/luanti
mkdir -p data2/mods/classroom
curl -L -o data2/mods/classroom/init.lua https://porttack.com/build-lab/mod/classroom/init.lua
curl -L -o data2/mods/classroom/mod.conf https://porttack.com/build-lab/mod/classroom/mod.conf
grep -q "load_mod_classroom" data2/worlds/world/world.mt || echo "load_mod_classroom = true" >> data2/worlds/world/world.mt
docker compose restart luanti2
sleep 30
docker compose logs luanti2 | tail -5
```

The restart disconnects everyone in that world, so do it between classes.

To check it loaded, join as `teacher`, press `T`, and type `/classroom`. You should see "Frozen: no. Locked: no." If it says the command doesn't exist, the mod didn't load. Look at the log for the word `classroom`.

## Try it with one student first

You haven't used this on a real student yet. Before relying on it in class, join with a student account on a second Mac and check:

1. As `teacher`, type `/freeze`. The student shouldn't be able to walk, jump or fly, but can look around. `/unfreeze` should release them.
2. Type `/lock`. The student shouldn't be able to place or break a block. `/unlock` should give it back.
3. Type `/pause`. A banner should appear near the top of the student's screen. `/resume` should clear it.
4. Try placing a VoxeLibre spawn egg or TNT while locked, to see whether lock blocks them.

If something doesn't work, tell me what you saw and I'll fix it.

## Taking it out

```
cd ~/luanti
rm -rf data/mods/classroom
sed -i '' '/load_mod_classroom/d' data/worlds/world/world.mt
docker compose restart luanti
```

## How it works, briefly

- **Freeze** attaches each student to an invisible object. Luanti doesn't let an attached player walk, but it does let them look around.
- **Lock** takes over the check Luanti makes before any player places or digs a block, and refuses it for non-staff names while locked. Actions by mods and explosions have no player name and aren't affected.
- **The banner** is a line of text on each student's screen. Staff don't see it.

It's about 150 lines of Lua, so it would also make a good project for the high school mod unit in the [plan](/build-lab/): students could add commands, such as sending everyone to their spot or silencing a student.
