---
layout: page
title: "Build Lab: Commands to Copy and Paste"
permalink: /build-lab/commands/
redirect_from:
  - /build-lab-commands/
---

<!-- DRAFT NOTES (delete before publishing)
A plain page of the commands for the server Mac, so they can be copied from a browser there. Everything here is also explained on /build-lab/server-setup/
and /build-lab/day-1/. Run each block in Terminal on the server Mac. -->

Every block below is meant to be copied into Terminal on the server Mac. The first line of each block, `cd ~/luanti`, puts you in the right folder. Explanations are on the [server setup page](/build-lab/server-setup/) and the [Day 1 run sheet](/build-lab/day-1/).

## Turn on teleport for new accounts, then restart

1. See the current setting:

```
cd ~/luanti
grep -n default_privs data/main-config/minetest.conf
```

2. Replace it with one that includes teleport:

```
cd ~/luanti
sed -i '' '/^default_privs/d' data/main-config/minetest.conf
echo "default_privs = interact, fly, teleport" >> data/main-config/minetest.conf
grep -n "^default_privs" data/main-config/minetest.conf
```

The last line should print `default_privs = interact, fly, teleport` and nothing else.

3. Restart the server:

```
cd ~/luanti
docker compose restart
sleep 30
docker compose logs | tail -3
```

You should see `listening on [::]:30000`.

4. Give teleport to accounts that already exist. In the game, as `teacher`, press `T` and type this once per account (change the name):

```
/grant TestS teleport
```

5. Test it. Join as a new student name, press `T`, type this, and press Enter:

```
/teleport 140,150,50
```

You should land in the air and fall to the ground.

## First time you join as teacher

The server owner doesn't automatically get teleport, bring, fly, rollback or time. In the game, as `teacher`, press `T` and type this once:

```
/grantme all
```

It is saved with the account, so you don't repeat it.

## Build the roster from class.txt

Put the class list in `~/luanti/class.txt`, one student per line: first name, last name or last initial, then the computer number.

```
Eric Brown 7
Emma N 10
Maria De La Cruz 12
```

A line with no last name or initial, like `Ava 10`, is skipped, and the command prints a message about it. This **replaces** the whole roster file, so names you added by hand in the game are lost.

For the world on port 30001 (`luanti2`):

```
cd ~/luanti
tr -d '\r' < class.txt | awk 'NF>=2 { comp=""; n=NF; if ($NF ~ /^[0-9]+$/) { comp=$NF; n=NF-1 } if (n<2) { print "NO LAST NAME, skipped: " $0 > "/dev/stderr"; next } name=toupper(substr($1,1,1)) tolower(substr($1,2)) toupper(substr($n,1,1)); print name (comp != "" ? " " comp : "") }' > data2/worlds/world/roster.txt
cat data2/worlds/world/roster.txt
```

For the world on port 30000 (`luanti`):

```
cd ~/luanti
tr -d '\r' < class.txt | awk 'NF>=2 { comp=""; n=NF; if ($NF ~ /^[0-9]+$/) { comp=$NF; n=NF-1 } if (n<2) { print "NO LAST NAME, skipped: " $0 > "/dev/stderr"; next } name=toupper(substr($1,1,1)) tolower(substr($1,2)) toupper(substr($n,1,1)); print name (comp != "" ? " " comp : "") }' > data/worlds/world/roster.txt
cat data/worlds/world/roster.txt
```

Both finish by printing the roster so you can check it. You don't need to restart anything.

## Lower the mob limits

VoxeLibre allows up to 500 mobs at once, which can slow a server badly if students spawn a lot of them. These lower the limits, so there are at most 40 in the world and 8 per player. They replace any older limit lines, so you can run them more than once. I haven't tested whether the limits also stop mobs made with spawn eggs. The classroom mod blocks the eggs themselves, which covers that case.

```
cd ~/luanti
sed -i '' '/^mcl_mob_cap_/d' data/main-config/minetest.conf
printf 'mcl_mob_cap_total = 40\nmcl_mob_cap_hostile = 10\nmcl_mob_cap_non_hostile = 30\nmcl_mob_cap_player = 8\n' >> data/main-config/minetest.conf
docker compose restart luanti
```

For the world on port 30001, the same with `data2` and `luanti2`:

```
cd ~/luanti
sed -i '' '/^mcl_mob_cap_/d' data2/main-config/minetest.conf
printf 'mcl_mob_cap_total = 40\nmcl_mob_cap_hostile = 10\nmcl_mob_cap_non_hostile = 30\nmcl_mob_cap_player = 8\n' >> data2/main-config/minetest.conf
docker compose restart luanti2
```

Each restart disconnects everyone in that world, so do it between classes.

## Check the server

```
cd ~/luanti
docker compose ps
docker compose logs | tail -20
docker stats --no-stream
ipconfig getifaddr en0
```

## Stop, start, restart

```
cd ~/luanti
docker compose stop
docker compose start
docker compose restart
```

## Back up the world

```
cd ~/luanti
docker compose stop
tar czf ~/luanti-backup-$(date +%F).tgz data/worlds
docker compose start
```

## Classroom mod: freeze, lock, pause

Install and test steps are on the [classroom mod page](/build-lab/classroom-mod/). Once installed, in the game as `teacher`:

```
/freeze
/unfreeze
/lock
/unlock
/pause
/resume
/classroom
```

## Keep the Mac awake

```
sudo pmset -a sleep 0
```

## Mobs, daytime and sound

```
cd ~/luanti
printf '\nmobs_spawn = false\ntime_speed = 0\ncreative_mode = true\nenable_damage = false\n' >> data/main-config/minetest.conf
printf '\nmcl_game_music = false\nvl_cavesounds = false\nflame_sound = false\n' >> data/main-config/minetest.conf
docker compose restart
```

## Load settings for a full class

```
cd ~/luanti
printf '\nmax_block_send_distance = 8\nmax_block_generate_distance = 6\nactive_block_range = 2\n' >> data/main-config/minetest.conf
docker compose restart
```

## Teleport check (UDP) from another Mac

On the server Mac:

```
nc -u -l 30001
```

On the other Mac (replace SERVER-IP):

```
echo hello | nc -u -w1 SERVER-IP 30001
```

## In-game commands (type in chat as teacher)

```
/status
/who
/logins
/time 6000
/privs TestS
/grant TestS teleport
/revoke TestS teleport
/teleport TestS
/teleport TestS 140,150,50
/kick TestS
/rollback TestS 300
/setpassword TestS newpassword
/clearobjects
```
