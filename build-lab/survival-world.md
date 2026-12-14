---
layout: page
title: "Build Lab: A Survival World for Fun"
permalink: /build-lab/survival-world/
---

<!-- DRAFT NOTES (delete before publishing)
Optional copy-and-paste page for a survival-mode world, run alongside the graded worlds. The block was run end to end on the real 5.15.0 image (with the mod copied in and different ports): the server
starts, the world is created in survival mode with damage on, and the classroom mod loads with the item limits. NOT tested, because it needs a real connected player: how survival plays for students
(hunger, crafting, respawning), and whether peaceful mobs alone keep the server light. -->

For free time or a change of pace. This is a **separate world** on its own port (30002), and it leaves your graded worlds alone. Don't switch an existing world to survival: students have builds in it, and the plots would stop them from mining and gathering.

What's different from the build-lab worlds:

- **Survival mode.** Students have to gather materials, craft and eat. Nothing is handed to them in a menu, and damage is on.
- **Peaceful mobs only.** Animals appear, hostile ones don't. The mob limits are low, 40 in the world and 8 per player.
- **No plots.** Plots would block students from digging anywhere but their own strip, which defeats survival. Everyone can dig anywhere. Treat anything built here as unprotected, and say so up front.
- **Still controlled.** The classroom mod is installed, so `/freeze`, `/lock`, `/pause`, `/who` and the activity log work. Survival needs tools and food, so the item rule here is a short never-allowed list (spawn eggs, TNT, the lava bucket, mob spawners and bedrock) and not the building-blocks-only list from the other worlds, and explosions and mobs can't break blocks. Chat is still off, and the roster still decides who can join if you give the world one.

This matches the "sandbox" idea in the [plan](/build-lab/): a place for free time that isn't graded, kept apart from the graded work so it can never be used as a reward or a punishment.

## 1. Create the survival world: one paste

On the server Mac. It takes about two minutes and doesn't touch your other worlds. Run it once.

```
cd ~/luanti
mkdir -p data3/games data3/mods/classroom
cp -R data/games/mineclone2 data3/games/
for f in init.lua activity.lua roster.lua plots.lua spots.lua viewing.lua limits.lua mod.conf; do
  curl -L -o data3/mods/classroom/$f https://porttack.com/build-lab/mod/classroom/$f
done

grep -q "^  luanti3:" compose.yaml || cat >> compose.yaml <<'EOF'

  luanti3:
    image: lscr.io/linuxserver/luanti:5.15.0
    container_name: luanti3
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=America/Los_Angeles
      - CLI_ARGS=--gameid mineclone2
    volumes:
      - ./data3:/config/.minetest
    ports:
      - 30002:30000/udp
    restart: unless-stopped
EOF

docker compose up -d luanti3
sleep 45
docker compose stop luanti3

cat >> data3/main-config/minetest.conf <<'EOF'

# ---- Survival world ----
name = teacher
server_announce = false
max_users = 60
motd = Survival world. Be kind.
disallow_empty_password = true
default_privs = interact
enable_pvp = false
enable_rollback_recording = true
strict_protocol_version_checking = true
creative_mode = false
enable_damage = true
mobs_spawn = true
only_peaceful_mobs = true
mobs_griefing = false
mcl_explosions_griefing = false
mcl_mob_cap_total = 40
mcl_mob_cap_player = 8
max_block_send_distance = 8
max_block_generate_distance = 6
active_block_range = 2
mcl_game_music = false
vl_cavesounds = false
flame_sound = false
classroom_plots = false
classroom_item_mode = blocklist
classroom_blocked_items = group:spawn_egg, mcl_tnt:tnt, mcl_buckets:bucket_lava, mcl_mobspawners:spawner, mcl_core:bedrock
EOF

echo "load_mod_classroom = true" >> data3/worlds/world/world.mt
docker compose start luanti3
sleep 30
docker compose ps
docker compose logs luanti3 | grep -E "classroom|listening" | tail -3
```

When it finishes, `docker compose ps` should list `luanti3` as running, and the log should show "blocked items for students" and "listening on [::]:30000".

## 2. Limit who can join (do this)

With no `roster.txt` in this world, anyone on the network who knows the address and port can join and create an account. Copy a class list from another world, so only your students can get in:

```
cd ~/luanti
cp data2/worlds/world/roster.txt data3/worlds/world/roster.txt && cat data3/worlds/world/roster.txt
```

Use `data` instead of `data2` if your list is in the world on port 30000. If `cp` says the file isn't there, build the roster first from the [commands page](/build-lab/commands/#build-the-roster-from-classtxt). The plots part is switched off in this world, so the computer numbers in the file don't matter here. The same rules apply as in your other worlds: only listed names can join, a second login under the same name is refused, and `/logins` shows who came and went.

## 3. Set yourself up

Join with the server's address and port **30002** as `teacher`, before any student does. Then, in the game, type `/grantme all`. Accounts aren't shared between worlds, so you register again here.

Students join the same address with port 30002. They have no `fly` or `teleport`, and `default_privs` is just `interact`, because flying over everything isn't survival.

## Things to know

- **Survival has a big skill gap.** A student with a thousand hours is geared up in minutes while a new player is still punching a tree. The norm "nobody comments on anyone's skill" matters more here than anywhere else.
- **Anyone can dig anyone's work.** With plots off, a student who wrecks another's shelter is hard to stop in the moment. Rollback and the activity log are your tools: `/rollback NAME 300`. Say at the start that nothing here is protected.
- **Day and night happen.** With peaceful mobs only, night is dark but not dangerous. If you want it always light, add `time_speed = 0` to the settings and run `/time 6000`.
- **Starting over.** To reset the survival world, stop it, delete `data3/worlds/world`, and run the first world-creating steps again. Students' accounts go with it.
- **To close it down:** `docker compose stop luanti3`. The world is saved. Your other worlds are unaffected.

I haven't had a student play in survival here yet, so treat it as a first try. If something works differently from what I describe, tell me.
