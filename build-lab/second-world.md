---
layout: page
title: "Build Lab: A Second World for Another Class"
permalink: /build-lab/second-world/
redirect_from:
  - /build-lab-second-world/
---

<!-- DRAFT NOTES (delete before publishing)
Copy-and-paste page for a second world (for example 3rd period) on the same server Mac. The whole block below was run end to end on the real 5.15.0 image
in a scratch folder (with different port numbers, so it didn't touch a running server): the second server starts, loads VoxeLibre, and listens.
NOT tested: joining the second server from a client. -->

For a second class that should have its own world, so the first class's builds stay untouched. You need the [Mac server setup](/build-lab/server-setup/) finished first and your first server working.

Students join the same IP address with port `30001` instead of `30000`. Accounts, builds and settings are completely separate from the first world, and both can run at the same time.

## 1. Create the second world: one paste

Run this on the server Mac. It takes about two minutes. It does **not** stop or change the first server. Run it once.

```
cd ~/luanti
mkdir -p data2/games
cp -R data/games/mineclone2 data2/games/

grep -q "^  luanti2:" compose.yaml || cat >> compose.yaml <<'EOF'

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

docker compose up -d luanti2
sleep 45
docker compose stop luanti2

cat >> data2/main-config/minetest.conf <<'EOF'

# ---- Build Lab ----
name = teacher
server_announce = false
max_users = 60
motd = Build Lab. Your plot is your plot.
disallow_empty_password = true
default_privs = interact, fly, teleport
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
sleep 30
docker compose ps
docker compose logs luanti2 | tail -3
```

When it finishes, `docker compose ps` should list both `luanti` and `luanti2` as running, and the last log line should end with `listening on [::]:30000`.

The settings are the same as the first world, with `teleport` already included for new accounts. If you changed the first world's settings and want this one to match, edit `data2/main-config/minetest.conf` and run `docker compose restart luanti2`.

## Make the second world look like the first (same seed)

Each world gets a random seed, so the second one can look very different, such as a desert or snow with no trees. To give it the same terrain as your first world, recreate it with the first world's seed. This only copies the landscape. It doesn't copy any builds. It deletes the second world, so only do it before anyone has built anything there. The first world isn't touched.

```
cd ~/luanti
SEED=$(grep '^seed' data/worlds/world/map_meta.txt | head -1 | sed 's/.*= *//')
echo "seed is $SEED"
docker compose stop luanti2
rm -rf data2/worlds/world
printf '\nfixed_map_seed = %s\n' "$SEED" >> data2/main-config/minetest.conf
docker compose start luanti2
sleep 45
docker compose stop luanti2
sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data2/worlds/world/world.mt
docker compose start luanti2
sleep 30
docker compose logs luanti2 | tail -3
```

The `echo` line prints the seed so you can see it worked. Accounts in the second world are deleted with it, so join as `teacher` again and run `/grantme all` and `/time 6000`.

## Keep 3rd period out of your first world

Luanti remembers the last server a Mac joined, so a Mac that was on port 30000 in an earlier period may fill in 30000 again. The surest way to stop students from joining the first world is to turn that server off while the new class is in the room. Its world is saved, so nothing is lost.

Before the new class arrives (and after the earlier class has finished):

```
cd ~/luanti
docker compose stop luanti
docker compose ps
```

`ps` should show only `luanti2` running. Anyone who tries port 30000 gets a connection timeout. When the new class is over, turn the first world back on:

```
cd ~/luanti
docker compose start luanti
```

Be careful with `docker compose restart` and `docker compose up -d` with no name after them, because they apply to both servers. To work on only one, name it: `docker compose restart luanti2`.

Also tell students to type the port every time, and put it on the board. The slides now say to use the port from the board. A student who ends up on the wrong port sees an empty world or can't connect, and you'll know from `/status` on each server.

## 2. Set yourself up in the new world

Accounts aren't shared between worlds, so do this again here. Join with the server's address and port **30001**, as `teacher`, before any student does. Pick a password. Then in the game, press `T` and type these two commands, one at a time:

```
/grantme all
```

```
/time 6000
```

`/grantme all` gives your account every privilege, including teleport, rollback and setting the time. Without it the owner account can't do those. It is saved, so you do it once.

## 3. Tell the class

- **Server address:** the same as the first class.
- **Port:** **30001** (this is the one thing that's different).
- **Z:** since this is a separate world, 3rd period can use Z = 50 again. Put it on the board.
- Everything else is the same: names, rules, spots, the teleport command.

## A survival world for free time

For a change of pace there's a separate survival world with no plots, on port 30002. It's on [its own page](/build-lab/survival-world/), so your graded worlds aren't touched.

## Keeping both

- `docker compose ps` should list `luanti` and `luanti2`.
- Back up each world separately: `data/worlds` and `data2/worlds`.
- Test the UDP path to port 30001 the same way you tested 30000: `nc -u -l 30001` on the server, then `echo hello | nc -u -w1 SERVER-IP 30001` from another Mac. School networks sometimes open ports one at a time.
- To restart only this one: `docker compose restart luanti2`.
- When the client version changes, change the tag on both services in `compose.yaml`, then run `docker compose pull && docker compose up -d`.

## Starting this world over

Don't do this with real student work in it. To reset the second world:

```
cd ~/luanti
docker compose stop luanti2
rm -rf data2/worlds/world
docker compose start luanti2
sleep 45
docker compose stop luanti2
sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' data2/worlds/world/world.mt
docker compose start luanti2
```

Students' accounts go away with the world, including yours, so register `teacher` again and run `/grantme all`.
