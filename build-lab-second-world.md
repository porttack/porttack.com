---
layout: page
title: "Build Lab: A Second World for Another Class"
permalink: /build-lab-second-world/
---

<!-- DRAFT NOTES (delete before publishing)
Optional companion to /build-lab-server-setup/. The two-server compose file was run on an Apple Silicon Mac: both containers start, each listens
inside on 30000, and each generated its own world. NOT tested: joining the second server from a client, or the settings block on the second world. -->

Optional. Use this when a second class should have its own world, so the first class's builds stay untouched. You need the [Mac server setup](/build-lab-server-setup/) finished first.

Luanti runs one world per server. A second world means a second server running next to the first, on a different port. Students in the second class join the same IP address with port `30001` instead of `30000`. Accounts, builds and settings are completely separate. The two classes don't overlap in time, so one Mac handles both.

Run everything below on the server Mac, in `~/luanti`.

## 1. Add the second server

```
cd ~/luanti
mkdir -p data2/games
cp -R data/games/mineclone2 data2/games/

cat >> compose.yaml <<'EOF'

  luanti2:
    image: lscr.io/linuxserver/luanti:5.15.0
    container_name: luanti2
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=America/Los_Angeles
      - CLI_ARGS=--gameid mineclone2
    volumes:
      - ./data2:/config/.minetest
    ports:
      - 30001:30000/udp
    restart: unless-stopped
EOF
```

The first server isn't changed. `30001:30000` means students connect to port 30001, while the server inside the container keeps its usual 30000. Keep the image tag the same as the first server's, and change both together when the client version changes.

## 2. Start it once so it makes its world

```
docker compose up -d
sleep 45
docker compose stop luanti2
```

## 3. Apply the classroom settings

```
cat >> data2/main-config/minetest.conf <<'EOF'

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
max_block_send_distance = 8
max_block_generate_distance = 6
active_block_range = 2
mcl_game_music = false
vl_cavesounds = false
flame_sound = false
EOF

sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data2/worlds/world/world.mt
docker compose start luanti2
```

These are the same settings as the first world, with the load and sound settings included.

## 4. Join and set it up

Join with the server's address and port `30001`, as `teacher`, before any student does. Accounts aren't shared between the two worlds, so register `teacher` again, then type `/time 6000` in chat. Every student registers a name on this server too.

## Keeping both

- `docker compose ps` should list `luanti` and `luanti2`.
- Back up each world separately: `data/worlds` and `data2/worlds`.
- Test the UDP path to port 30001 the same way you tested 30000 (`nc -u -l 30001` on the server, then `echo hello | nc -u -w1 SERVER-IP 30001` from another Mac). School networks sometimes open ports one at a time.
- To restart one without touching the other: `docker compose restart luanti2`.
- When the client version changes, change the tag on both services, then run `docker compose pull && docker compose up -d`.

## Starting a world over

Don't do this with real student work in it. To reset the second world:

```
docker compose stop luanti2
rm -rf data2/worlds/world
docker compose start luanti2
sleep 45
docker compose stop luanti2
sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data2/worlds/world/world.mt
docker compose start luanti2
```

Students' accounts go away with the world, so they register again.
