#!/bin/bash
# new-world.sh: create a fresh Build Lab world, or wipe one and start over.
#
#   cd ~/luanti
#   bash new-world.sh luanti2 class.txt
#
# The first argument is the server: luanti (data, port 30000) or luanti2 (data2, port
# 30001). The survival world (luanti3) has its own page and is not made by this script.
# The second argument is your class list (optional).
# If that server already has a world, ALL of its builds and accounts are deleted,
# after a backup is saved in your home folder. It installs the classroom mod, applies
# the classroom settings (100 x 100 plots in a grid of 6), builds the roster from your
# class list, and starts the server. Students start over with new accounts.
#
# For testing: LUANTI_DIR changes the folder (default ~/luanti), BASE_URL changes where
# the files come from, and NEW_WORLD_YES=1 skips the confirmation question.

set -e
svc="$1"
class="${2:-class.txt}"
dir="${LUANTI_DIR:-$HOME/luanti}"
base="${BASE_URL:-https://porttack.com/build-lab/mod}"

case "$svc" in
  luanti)  data=data;  port=30000 ;;
  luanti2) data=data2; port=30001 ;;
  *) echo "Usage: bash new-world.sh luanti|luanti2 [class.txt]"; exit 1 ;;
esac

cd "$dir" || { echo "I can't find $dir."; exit 1; }
[ -f compose.yaml ] || { echo "There is no compose.yaml in $(pwd). Run this from your luanti folder."; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker isn't running. Open Docker Desktop and try again."; exit 1; }
[ -d data/games/mineclone2 ] || { echo "I need data/games/mineclone2 (the game) to copy. Is the first world set up?"; exit 1; }

# 1. the game folder and the compose entry
mkdir -p "$data/games" "$data/mods/classroom"
[ -d "$data/games/mineclone2" ] || cp -R data/games/mineclone2 "$data/games/"
if ! grep -q "^  $svc:" compose.yaml; then
  cat >> compose.yaml <<EOF

  $svc:
    image: lscr.io/linuxserver/luanti:5.15.0
    container_name: $svc
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=America/Los_Angeles
      - CLI_ARGS=--gameid mineclone2
    volumes:
      - ./$data:/config/.minetest
    ports:
      - $port:30000/udp
    restart: unless-stopped
EOF
  echo "Added $svc (port $port) to compose.yaml."
fi

# 2. wipe the old world, after a backup
if [ -d "$data/worlds/world" ]; then
  echo "The world in $dir/$data already exists."
  echo "Continuing DELETES all of its builds and ALL of its accounts. A backup is saved first."
  if [ "$NEW_WORLD_YES" != "1" ]; then
    read -r -p "Type yes to delete it and start over: " answer </dev/tty
    [ "$answer" = "yes" ] || { echo "Nothing was changed."; exit 1; }
  fi
  docker compose stop "$svc" >/dev/null 2>&1 || true
  backup="$HOME/luanti-backup-$(date +%F-%H%M)-$data.tgz"
  tar czf "$backup" "$data/worlds"
  echo "Backup saved: $backup"
  rm -rf "$data/worlds/world"
fi

# 3. the classroom mod
for f in init.lua activity.lua roster.lua plots.lua spots.lua viewing.lua limits.lua mod.conf; do
  curl -fsSL -o "$data/mods/classroom/$f" "$base/classroom/$f" || { echo "Could not download $f from $base."; exit 1; }
done
echo "Installed the classroom mod."

# 4. start once so the new world and its config file are created
docker compose up -d "$svc" >/dev/null
echo "Creating the new world (about 45 seconds)..."
sleep 45
docker compose stop "$svc" >/dev/null
[ -d "$data/worlds/world" ] || { echo "The world was not created. Check: docker compose logs $svc"; exit 1; }

# 5. settings: replace any earlier block from this script, then add a new one
conf="$data/main-config/minetest.conf"
sed -i '' '/^# ---- Build Lab (new-world.sh) ----$/,/^# ---- end Build Lab ----$/d' "$conf"
cat >> "$conf" <<'EOF'

# ---- Build Lab (new-world.sh) ----
name = teacher
server_announce = false
max_users = 60
motd = Build Lab. Your plot is your plot.
disallow_empty_password = true
default_privs = interact, fly
enable_pvp = false
enable_rollback_recording = true
strict_protocol_version_checking = true
creative_mode = true
enable_damage = false
mobs_spawn = false
time_speed = 0
mobs_griefing = false
mcl_explosions_griefing = false
mcl_mob_cap_total = 40
mcl_mob_cap_hostile = 10
mcl_mob_cap_non_hostile = 30
mcl_mob_cap_player = 8
max_block_send_distance = 8
max_block_generate_distance = 6
active_block_range = 2
mcl_game_music = false
vl_cavesounds = false
flame_sound = false
classroom_plot_width = 100
classroom_plot_length = 100
classroom_plot_columns = 6
classroom_default_z = 50
classroom_item_mode = allowlist
classroom_allowed_items = group:building_block
# ---- end Build Lab ----
EOF
sed -i '' 's/^creative_mode = false/creative_mode = true/; s/^enable_damage = true/enable_damage = false/' "$data/worlds/world/world.mt"
grep -q "^load_mod_classroom" "$data/worlds/world/world.mt" || echo "load_mod_classroom = true" >> "$data/worlds/world/world.mt"

# 6. the roster
if [ -f "$class" ]; then
  curl -fsSL -o make-roster.sh "$base/make-roster.sh" || { echo "Could not download make-roster.sh."; exit 1; }
  bash make-roster.sh "$class" "$data" || echo "The roster was not made. Fix $class and run: bash make-roster.sh $class $data"
else
  echo "No $class found, so there is no roster yet: anyone could join. Make one, then run: bash make-roster.sh class.txt $data"
fi

# 7. start for real
docker compose start "$svc" >/dev/null
sleep 30
docker compose ps
docker compose logs "$svc" 2>&1 | grep -E "classroom|listening" | tail -3
echo
echo "Done. Join port $port as teacher before any student, then type /grantme all."
