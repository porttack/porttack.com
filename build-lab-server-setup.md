---
layout: page
title: "Build Lab Server Setup on a Mac"
permalink: /build-lab-server-setup/
---

<!-- DRAFT NOTES (delete before publishing)
Companion to /2026/12/02/egaming-build-lab.html. Steps 1-6 were run end to end on an Apple Silicon Mac: the container starts, loads VoxeLibre
0.92.4 on Luanti 5.18.0 and listens on UDP 30000. NOT tested: joining from a client, the pmset and firewall steps, the backup and restore
commands, and adding mods. Docker Desktop licensing for a school district is not something I checked. -->

How to get the [Build Lab](/2026/12/02/egaming-build-lab.html) server running on one Mac with Docker, copy and paste. About 20 minutes, most of it downloads.

You need: a Mac on the classroom network (wired is best), an admin password, and the student Macs on the same network. Everything below runs in Terminal.

**Versions matter.** The client and the server must be the same Luanti version, or students get "protocol version mismatch" and can't join. This page pins the server to 5.18.0 because that is what `brew install --cask luanti` installed at the time of writing. Check `brew info --cask luanti` and change the tag in step 4 if it has moved.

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
    image: lscr.io/linuxserver/luanti:5.18.0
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
EOF

sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data/worlds/world/world.mt

docker compose up -d
```

What each does:

- `name = teacher` makes that account the server owner with every privilege. Change it to whatever name you'll log in with, and **join as that name first, before any student does**, so nobody else claims it.
- `default_privs = interact` leaves out the `shout` privilege, so in-game text chat is off. Students can build but not type to each other.
- `creative_mode = true` and `enable_damage = false` give every student every block and no mobs hurting anyone. The sed line edits the world file because those two are stored there, not in the config.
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

On each student Mac:

```
brew install --cask luanti
```

Open Luanti, go to the Join Game tab, and enter the server address, port `30000`, and a name and password. The first time a name connects, Luanti asks to confirm the password and creates the account. Names are first name plus last initial, as in the main post.

Don't update the client Macs without updating the server to the same version first.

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

## Upgrading

Pick the new version, change the tag in `compose.yaml`, install the same version on every client, then run `docker compose pull && docker compose up -d`. Do the clients and the server on the same day.

## When it doesn't work

| What you see | Probably |
|---|---|
| "Protocol version mismatch" | Client and server are on different versions. Check About in the client against the tag in `compose.yaml` |
| Connection timed out | Wrong address, different network from the server, or the firewall prompt was denied. Check `docker compose ps` and that port `30000/udp` is listed |
| Server shows as running but exits right away | `docker compose logs` usually says why. A typo in `minetest.conf` is the usual cause |
| Students can chat | `default_privs` wasn't applied. Check the line is in `data/main-config/minetest.conf` and restart. Existing accounts keep the privileges they were created with |
| Everything resets after a restart | The `volumes` line is wrong, so the world isn't being saved to your folder |
| Laggy with a full class | Wired network for the server, close other apps, and see the config notes in the main post |

## What this doesn't do yet

This gets a working server. It does not yet give each student a protected plot, restrict who can join, or install WorldEdit and the Lua blocks. Those are mods: download each from [ContentDB](https://content.luanti.org), unzip it into `data/mods/`, and enable it with a `load_mod_<name> = true` line in `data/worlds/world/world.mt`. The mods the plan uses are `areas`, `whitelist`, `worldedit` and `mesecons`. They are listed with their purposes in [Appendix A of the main post](/2026/12/02/egaming-build-lab.html#appendix-a-technical-setup).

Until `areas` is installed, anyone can build anywhere, so run the first pilot with the plots spaced far apart as described in the post.
