---
layout: page
title: "Build Lab: Create or Reset a World"
permalink: /build-lab/second-world/
redirect_from:
  - /build-lab-second-world/
---

<!-- DRAFT NOTES (delete before publishing)
Replaces the earlier hand-pasted second-world steps with one script (build-lab/mod/new-world.sh). Tested on the real 5.15.0 image in a scratch folder: a fresh create (compose entry,
mod, settings, roster, start), a refusal to delete without confirmation, and a confirmed wipe that saves a backup first and leaves one settings block. NOT tested: joining the new world from a
client, or how 100 x 100 plots in a grid of 6 feel to students. -->

How to make a new world for a class, or wipe one and start over, with one command. It's meant for a class that should have its own world, such as class 2, so the other class's builds stay untouched. You need the [Mac server setup](/build-lab/server-setup/) done and your first server working.

Each world is its own server on its own port. Students join the same address with that world's port. Accounts, builds and settings are separate, and both worlds can run at the same time.

| Server | Port | Folder |
|---|---|---|
| `luanti` | 30000 | `~/luanti/data` |
| `luanti2` | 30001 | `~/luanti/data2` |

The survival world (`luanti3`, port 30002) has [its own page](/build-lab/survival-world/).

## What the script does

- Wipes the world if there is one, **after saving a backup** in your home folder. That deletes every build and **every account**, so students start over and pick new passwords.
- Installs the classroom mod and applies the classroom settings: creative mode, no damage, no mobs, chat off, low mob limits, and **students can place and use only building blocks**. Potions, eggs, redstone, weapons, tools, food and everything else are off. To allow decorations such as fences, panes, torches and doors, see the settings on the [classroom mod page](/build-lab/classroom-mod/#settings).
- Sets the plots to **100 × 100 blocks, in a grid of 6**: computers 1 to 6 are the first row, 7 to 12 the next, and so on. Students type `/spot` to get to theirs, so nobody types coordinates.
- Builds the roster from your class list, so only your students can join.
- Starts the server.

It takes about two minutes. It asks you to type `yes` before it deletes anything.

## 1. Your class list

Put a file called `class.txt` in `~/luanti`, one student per line: first name, last name or last initial, then the computer number.

```
Eric Brown 7
Emma N 10
Maria De La Cruz 12
```

A line with no last name or initial, like `Ava 10`, is skipped, and the script tells you. Names become first name plus last initial with the right capitals: `EricB`, `EmmaN`, `MariaC`. Computer numbers should go up to about 36 for a grid of 6 rows.

## 2. Run it

On the server Mac, in Terminal:

```
cd ~/luanti
curl -fsSL -o new-world.sh https://porttack.com/build-lab/mod/new-world.sh
bash new-world.sh luanti2 class.txt
```

Use `luanti` instead of `luanti2` to rebuild the world on port 30000. If the world already exists, it says so and asks you to type `yes`. Anything else cancels and nothing changes. When it's done, it prints the port to join.

If the roster couldn't be built, it says why and what to run. You can run that part on its own at any time:

```
cd ~/luanti
curl -fsSL -o make-roster.sh https://porttack.com/build-lab/mod/make-roster.sh
bash make-roster.sh class.txt data2
```

It tells you if it can't find `class.txt` or the world folder, lists the lines it skipped, and warns about duplicate names such as two `EricB`s. Fix those by hand with `nano data2/worlds/world/roster.txt`.

## 3. Set yourself up

Join with the server's address and the new port as `teacher`, before any student does. Pick a password. In the game chat, type these two commands, one at a time:

```
/grantme all
```

```
/time 6000
```

`/grantme all` gives your account every privilege. Without it the owner account can't use `/rollback`, `/time` and a few others. Then type `/roster` to see your class names.

## 4. Tell the class

- **Address:** the same as before.
- **Port:** the new one (30001 for `luanti2`).
- Students join with their first name and last initial, with the same capitals as the roster. They choose a password the first time. The first time a name connects, Luanti asks them to confirm it.
- Once in, each student types `/spot` to land on their own plot.

## How the 100 × 100 grid is laid out

With the settings above, a student's plot is 100 blocks wide and 100 long. Computer `n` sits in column `((n − 1) mod 6) + 1` and row `(n − 1) ÷ 6`. Its middle is at X = column × 100 and Z = 50 + row × 100. So computer 1 is at X = 100, Z = 50, which means its plot runs from X = 50 to 149 and Z = 0 to 99. Computer 7 is straight north of it, at Z = 150. A class of 30 fills a block about 600 across and 500 deep. Plots never overlap, and everything else is off limits to students.

To change the layout later, edit `data2/main-config/minetest.conf` and restart that world. The settings are `classroom_plot_width`, `classroom_plot_length` and `classroom_plot_columns` (use `0` for one long row). They're explained on the [classroom mod page](/build-lab/classroom-mod/#settings).

## Keep other classes out

Luanti remembers the last server a Mac joined, so a student might type the old port by habit. The surest way to keep a class out of a world is to turn that server off while the other class is in the room. Its world is saved.

```
cd ~/luanti
docker compose stop luanti
docker compose start luanti
```

Use `luanti2` for the world on 30001. Avoid `docker compose restart` and `docker compose up -d` with no name after them, since they apply to every server.

## Starting over later

Run the same command again. It backs up the world first, then wipes it, so you can recover it from the backup in your home folder if you need to. The backup's name looks like `luanti-backup-2026-12-07-0853-data2.tgz`.
