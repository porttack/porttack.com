---
layout: page
title: "Build Lab Server Setup on a Mac"
permalink: /build-lab/server-setup/
redirect_from:
  - /build-lab-server-setup/
---

<!-- DRAFT NOTES (delete before publishing)
UPDATE: the first version of this page had not been played in. Mobs, night and a creative mode that only works after restart were missing and have been added. Still unverified in-game: creative_mode behavior, that mobs_spawn=false stops all hostile mobs, and time_speed=0.
Companion to /build-lab/. Steps 1-6 were run end to end on an Apple Silicon Mac: the container starts, loads VoxeLibre
0.92.4 on Luanti 5.15.0 and listens on UDP 30000. NOT tested: joining from a client, the pmset and firewall steps, the backup and restore
commands, and adding mods. Docker Desktop licensing for a school district is not something I checked. -->

How to get the [Build Lab](/build-lab/) server running on one Mac with Docker, copy and paste. About 20 minutes, most of it downloads.

You need: a Mac on the classroom network (wired is best), an admin password, and the student Macs on the same network. Everything below runs in Terminal.

**Versions matter.** The client and the server must be the same Luanti version, or students get "protocol version mismatch" and can't join. This page pins the server to 5.15.0 to match the client our IT installs on the student Macs. Find the client's version in Luanti's About screen (or ask IT), and if it ever changes, change the tag in step 4 to match.

## 1. Install Docker

```
brew install --cask docker
open -a Docker
```

Accept the prompts and wait for the whale icon in the menu bar to stop animating. In Docker Desktop's settings, turn on "Start Docker Desktop when you sign in" so the server comes back after a reboot. Confirm it works:

```
docker info | grep "Server Version"
```

## 2. Make a folder

```
mkdir -p ~/luanti/data/games
cd ~/luanti
```

Everything lives in this one folder, including the world, so backing it up is copying it.

## 3. Download the game

The server image comes with a bare test game. The Minecraft-style game is VoxeLibre, which you put in the folder yourself:

```
curl -L -o /tmp/voxelibre.zip https://cdn.content.luanti.org/uploads/3e11bd7181.zip
shasum -a 256 /tmp/voxelibre.zip
unzip -q /tmp/voxelibre.zip -d data/games
ls data/games
```

The checksum should start with `6215d4da`. The last command should print `mineclone2`, which is VoxeLibre's internal name (it used to be called MineClone2).

## 4. Write the config file

```
cat > compose.yaml <<'EOF'
services:
  luanti:
    image: lscr.io/linuxserver/luanti:5.15.0
    container_name: luanti
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=America/Los_Angeles
      - CLI_ARGS=--gameid mineclone2
    volumes:
      - ./data:/config/.minetest
    ports:
      - 30000:30000/udp
    restart: unless-stopped
EOF
```

`restart: unless-stopped` brings the server back when Docker starts. The port is UDP only. Change `TZ` if you're not on Pacific time.

## 5. Start it

```
docker compose up -d
```

The first start downloads the image (a minute or two) and generates the world. Wait about 30 seconds, then:

```
docker compose logs | tail -5
```

You want to see `Server for gameid="mineclone2" listening on [::]:30000`. It works on Apple Silicon and Intel Macs.

## 6. Set it up for a classroom

Stop the server, then add the settings. The config file Luanti reads is `data/main-config/minetest.conf` (the container creates it on first start, full of commented-out examples), and a few settings live in the world's own file instead.

```
docker compose stop

cat >> data/main-config/minetest.conf <<'EOF'

# ---- Build Lab ----
name = teacher
server_announce = false
max_users = 60
motd = Build Lab. Your plot is your plot.
disallow_empty_password = true
default_privs = interact
enable_pvp = false
enable_rollback_recording = true
strict_protocol_version_checking = true
creative_mode = true
enable_damage = false
mobs_spawn = false
time_speed = 0
EOF

sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data/worlds/world/world.mt

docker compose up -d
```

If you have already played in the world before changing these, the mobs and clock already in it stay. For a clean start on a world with nothing in it worth keeping, run `docker compose stop`, then `rm -rf data/worlds/world`, start it once, wait 45 seconds, stop it, run the sed line again, and start.

What each does:

- `name = teacher` makes that account the server owner. The owner gets some privileges automatically (changing privileges, kick, ban, passwords) but **not** teleport, bring, fly, setting the time, rollback or give. Change the name to whatever you'll log in with, **join as that name first, before any student does** so nobody else claims it, and then type `/grantme all` in chat once. That gives your account every privilege and it is saved with the account.
- `default_privs = interact` leaves out the `shout` privilege, so in-game text chat is off. Students can build but not type to each other.
- `creative_mode = true` and `enable_damage = false` give every student every block and no mobs hurting anyone. The sed line edits the world file because those two are stored there, not in the config.
- `creative_mode = true` and `enable_damage = false` are also set in the world file by the sed line above, and set here as a second place. VoxeLibre reads creative mode when the server starts, so changes only count after a restart and a rejoin.
- `mobs_spawn = false` turns off naturally spawning mobs. Without it, zombies and skeletons spawn at night and can kill a player even in creative mode, because VoxeLibre applies its own damage that `enable_damage` doesn't block. Use `only_peaceful_mobs = true` instead to keep cows and remove the hostile ones.
- `time_speed = 0` stops the day and night cycle. After your first join as `teacher`, type `/time 6000` in chat to set it to midday and it will stay there.
- `enable_rollback_recording` logs who placed and removed blocks, which is what makes griefing traceable.
- `disallow_empty_password` means every account has a password.
- `strict_protocol_version_checking` rejects clients on the wrong version.

## 7. Find the Mac's address

```
ipconfig getifaddr en0
```

That is the address students type. If it prints nothing, you're probably on Ethernet; look under System Settings, Network. Ask IT for a reserved address for this Mac, or set one manually, so it doesn't change between classes.

Stop the Mac from sleeping, or the server disappears mid-class:

```
sudo pmset -a sleep 0
```

If macOS asks whether to let Docker accept incoming connections, click Allow.

## 8. Connect a student Mac

The student Macs already have Luanti installed by IT (5.15.0). If you're setting up a Mac yourself, install the same version as the server; the default `brew install --cask luanti` gives the newest, which won't match.

Open Luanti, go to the Join Game tab, and enter the server address, port `30000`, and a name and password. The first time a name connects, Luanti asks to confirm the password and creates the account. Names are first name plus last initial, as in the main post.

Don't update the client Macs without updating the server to the same version first. Pushed updates from IT are the likeliest way this breaks, so ask them to tell you before they change the Luanti version.

## Before class: check it as a student

Do this with two Macs, one as `teacher` and one as a plain student name like `TestS`. It takes five minutes and catches what the steps above can't.

1. As `teacher`, type `/grantme all` once (if you haven't already), then `/time 6000`. The time should become midday.
2. As `TestS`, you should have every block in your inventory, be able to fly (double-tap the jump key), and not be able to take damage. Stand still for a minute and in the dark if you can.
3. Look around the spawn area. No animals attacking, no zombies.
4. As `TestS`, press `T` and type something. Chat should be refused.
5. Break a block and place one. Check the log shows it: `docker compose logs | tail`.

If any of these fails, don't run the class on it yet.

A second class can have its own world on the same Mac; see [a second world for another class](/build-lab/second-world/). For the first lesson itself, see the [Day 1 run sheet](/build-lab/day-1/).

All of the commands on this page, ready to copy, are on [one plain page](/build-lab/commands/).

## Everyday commands

Run these from `~/luanti`.

| To do this | Run |
|---|---|
| See if it's running | `docker compose ps` |
| Watch the log | `docker compose logs -f` |
| Stop / start | `docker compose stop` / `docker compose start` |
| Restart (after editing the config) | `docker compose restart` |
| Back up the world | `docker compose stop && tar czf ~/luanti-backup-$(date +%F).tgz data/worlds && docker compose start` |
| Restore a backup | stop, replace `data/worlds` with the unpacked copy, start |

For a nightly backup without stopping the server, copy `data/worlds` with cron. A copy taken mid-write can be inconsistent, so test restoring one before you rely on it.

## When the client version changes

The server has to match the student Macs. If IT upgrades or downgrades Luanti on the clients (or you move to a different set of Macs), change the server to match. Do this before the next class, not during it.

**1. Find the two versions.**

- Client: open Luanti and look at the About tab (or ask IT what they deployed).
- Server: `cd ~/luanti && docker compose logs | grep -m1 "___"` prints the banner line ending in the server's version. The tag in `compose.yaml` is the other place to look.

If they match, there's nothing to do. If a student sees "protocol version mismatch", this is why.

**2. Check that a server image exists for the client's version.**

```
docker manifest inspect lscr.io/linuxserver/luanti:5.15.0 > /dev/null && echo yes || echo no
```

Put the client's exact version in place of `5.15.0`. If it prints `no`, the image isn't published under that tag. Look at the tags list on [the image's GitHub releases](https://github.com/linuxserver/docker-luanti/releases) for the closest one, and ask IT whether the client can move to a version that has a matching image.

**3. Back up the world first.**

```
docker compose stop
tar czf ~/luanti-backup-$(date +%F).tgz data
```

**4. Change the tag and restart.**

```
sed -i '' 's/luanti:[0-9.]*/luanti:NEWVERSION/' compose.yaml
docker compose pull
docker compose up -d
docker compose logs | grep -m1 "___"
```

Replace `NEWVERSION` with the client's version, for example `5.15.0`. The last line should now show it. Join from one student Mac to confirm before anyone else tries.

**Going to a newer version is normally safe.** Luanti upgrades an existing world when the newer server opens it.

**Going to an older version is not.** A world last opened by a newer Luanti can fail to load or behave oddly in an older one. If IT rolls the clients back, restore a backup taken before the newer version first touched the world, or delete `data/worlds` and start over. Keep a dated backup before every version change for this reason.

**5. Check the game and mods still fit.** VoxeLibre 0.92.4 requires Luanti 5.10 or newer, so any client from 5.10 up works with it. If you ever install a newer VoxeLibre, check its minimum Luanti version on its ContentDB page before upgrading it, and the same for each mod. A mod that needs a newer Luanti than your clients have will fail to load, and the log will say so.

**If IT upgrades clients on a schedule,** ask them to tell you the version and the date, and set a calendar reminder to run the steps above that same week. Updating the server without being asked by anyone is the other way to break it: the pinned tag means `docker compose pull` won't change versions on its own, which is the point.

## When it doesn't work

| What you see | Probably |
|---|---|
| "Protocol version mismatch" | Client and server are on different versions. Check About in the client against the tag in `compose.yaml` |
| Connection timed out | Wrong address, different network from the server, or the firewall prompt was denied. Check `docker compose ps` and that port `30000/udp` is listed |
| Server shows as running but exits right away | `docker compose logs` usually says why. A typo in `minetest.conf` is the usual cause |
| Students can chat | `default_privs` wasn't applied. Check the line is in `data/main-config/minetest.conf` and restart. Existing accounts keep the privileges they were created with |
| Everything resets after a restart | The `volumes` line is wrong, so the world isn't being saved to your folder |
| Laggy with a full class | Wired network for the server, close other apps, and see the config notes in the main post |

## Roster-only access (optional)

The server can refuse any name that isn't on your class list. Students still choose their own password the first time they join. This uses the `whitelist` mod from ContentDB (MIT license, works with Luanti 5.0 or newer). It loads without errors on the 5.15.0 server image. I haven't tested that a name off the list is actually refused, so check that yourself.

Put your class list in a text file called `roster.txt` in `~/luanti`, one student per line, like `Eric Brown`. Then, in `~/luanti`:

```
mkdir -p data/mods
curl -L -o /tmp/whitelist.zip https://cdn.content.luanti.org/uploads/6d94bdf87e.zip
unzip -q /tmp/whitelist.zip -d data/mods
docker compose stop
echo "load_mod_whitelist = true" >> data/worlds/world/world.mt
tr -d '\r' < roster.txt | awk 'NF>=2 {print toupper(substr($1,1,1)) tolower(substr($1,2)) toupper(substr($NF,1,1))}' > data/worlds/world/whitelist.txt
echo "TestS" >> data/worlds/world/whitelist.txt
sort data/worlds/world/whitelist.txt | uniq -d
docker compose start
```

- Each name is the first name with a capital first letter and the rest lowercase, plus the capital first letter of the last word, so `Eric Brown` becomes `EricB`, and `MARIA De La Cruz` becomes `MariaC` (the last word is used, not the whole last name). Check the file by eye.
- The `sort | uniq -d` line prints any name that appears twice, such as two `EricB`s. Fix those by hand in the file, for example `EricB2`, and tell the students.
- Names must be typed with the exact capital letters. One name per line, no spaces at the end.
- Your `teacher` account always gets in. The file is re-read every time someone tries to join, so you can edit it without restarting.
- Test: join with a name that is **not** on the list. You should see "Server access is restricted to whitelisted players only." Then join as `TestS` and set a password.
- In class: `/whitelist add NAME` adds someone, and `/whitelist` shows the list.
- Accounts that already exist, from earlier tests, aren't deleted. They just can't join unless their names are listed.

## Lua coding blocks (optional)

The Luacontroller is a block students program in Lua inside the game. VoxeLibre already includes its own copy of Mesecons (buttons, pressure plates, doors, pistons, note blocks), but not the Luacontroller. Do **not** install the full Mesecons package from ContentDB. It uses the same mod names as VoxeLibre's copy and will clash. Install only two folders from it, which is all the Luacontroller needs.

I tested that the server starts with these two folders on the 5.15.0 image and that the Luacontroller blocks register. I haven't placed or programmed one from a client yet, so try that before relying on it.

```
cd ~/luanti
curl -L -o /tmp/mesecons.zip https://cdn.content.luanti.org/uploads/ba03802a66.zip
unzip -q -o /tmp/mesecons.zip -d /tmp/mesecons
cp -R /tmp/mesecons/mesecons/mesecons_luacontroller data/mods/
cp -R /tmp/mesecons/mesecons/mesecons_gamecompat data/mods/
echo "load_mod_mesecons_luacontroller = true" >> data/worlds/world/world.mt
echo "load_mod_mesecons_gamecompat = true" >> data/worlds/world/world.mt
docker compose restart luanti
sleep 30
docker compose logs luanti | tail -5
```

For the second world, use `data2`, `data2/worlds/world/world.mt` and `luanti2`. The restart disconnects everyone in that world.

To try it, join as `teacher`, open the creative inventory with `I`, and search for "Luacontroller". Place one, right-click it to open the code window, and type `port.a = true`. A lamp or door wired to port A should react.

## What this doesn't do yet

This gets a working server. It does not yet give each student a protected plot or install WorldEdit and the Lua blocks. Restricting who can join to a class list is the optional section above. Those are mods: download each from [ContentDB](https://content.luanti.org), unzip it into `data/mods/`, and enable it with a `load_mod_<name> = true` line in `data/worlds/world/world.mt`. The mods the plan uses are `areas`, `whitelist`, `worldedit` and `mesecons`. They are listed with their purposes in [Appendix A of the main post](/build-lab/#appendix-a-technical-setup).

Until `areas` is installed, anyone can build anywhere, so run the first pilot with the plots spaced far apart as described in the post.
