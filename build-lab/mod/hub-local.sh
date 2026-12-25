#!/bin/bash
# hub-local.sh: run the Build Lab hub world on THIS Mac, without Docker.
#
#   bash hub-local.sh                 set up (the first time) and run it
#   bash hub-local.sh reset           save a backup, wipe the world, set up again, run
#   bash hub-local.sh setup           set everything up but don't start the server
#
# Everything lives in one folder, ~/luanti-hub, and your normal Luanti data is not
# touched. The server runs in this Terminal window. Close the window, or press
# Control-C, to stop it.
#
# Settings you can change with environment variables:
#   PORT=30000          the port students join (default 30000)
#   HUB_DIR=~/luanti-hub
#   CLASS=class.txt     a class list to turn into the roster (optional)
#   TERMINAL=1          run with a text console you can type server commands into
#
# Commands:  bash hub-local.sh               run in this window
#            bash hub-local.sh autostart     run in the background, start at login, restart if it stops
#            bash hub-local.sh stop-autostart  turn that off
#
# What the hub world is: students start on neutral ground in the sky and walk through
# a portal into one of three areas: creative (your own 100 x 100 plot), survival, or
# survival with PvP. See https://porttack.com/build-lab/hub-world/

set -e
action="${1:-run}"
dir="${HUB_DIR:-$HOME/luanti-hub}"
port="${PORT:-30000}"
class="${CLASS:-class.txt}"
base="${BASE_URL:-https://porttack.com/build-lab/mod}"
world="$dir/world"
udata="$dir/home/Library/Application Support/minetest"
game_url="https://cdn.content.luanti.org/uploads/3e11bd7181.zip"
game_sha="6215d4da27900874959ff586fb266091be3d4161b9d4f5d27ce0d0cdc49f1af2"

mkdir -p "$dir"

# 1. the Luanti app (the same program is the server)
app="${LUANTI_APP:-}"
if [ -z "$app" ]; then
  for c in "$dir/luanti.app" "$HOME/Applications/luanti.app" "/Applications/luanti.app"; do
    [ -x "$c/Contents/MacOS/luanti" ] && app="$c" && break
  done
fi
if [ -z "$app" ]; then
  case "$(uname -m)" in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
  echo "Downloading Luanti 5.15.0 ($arch) into $dir ..."
  curl -fsSL -o "$dir/luanti.zip" "https://github.com/luanti-org/luanti/releases/download/5.15.0/luanti_5.15.0-macos12.3_$arch.zip"
  unzip -q -o "$dir/luanti.zip" -d "$dir"
  rm -f "$dir/luanti.zip"
  rm -rf "$dir/__MACOSX"
  app="$dir/luanti.app"
fi
bin="$app/Contents/MacOS/luanti"
echo "Using $("$bin" --version | head -1) at $app"

# 2. the game (VoxeLibre), kept inside this folder
if [ ! -d "$udata/games/mineclone2" ]; then
  echo "Downloading the VoxeLibre game ..."
  mkdir -p "$udata/games"
  curl -fsSL -o "$dir/voxelibre.zip" "$game_url"
  got="$(shasum -a 256 "$dir/voxelibre.zip" | cut -d' ' -f1)"
  [ "$got" = "$game_sha" ] || { echo "The VoxeLibre download did not match its checksum. Not using it."; exit 1; }
  unzip -q -o "$dir/voxelibre.zip" -d "$dir/voxelibre-tmp"
  mv "$dir/voxelibre-tmp/mineclone2" "$udata/games/mineclone2"
  rm -rf "$dir/voxelibre-tmp" "$dir/voxelibre.zip"
fi

# 3. wipe, if asked, after a backup
if [ "$action" = "reset" ] && [ -d "$world" ]; then
  backup="$HOME/luanti-hub-backup-$(date +%F-%H%M).tgz"
  tar czf "$backup" -C "$dir" world
  echo "Backup saved: $backup"
  rm -rf "$world"
  rm -f "$dir/minetest.conf"
fi

# 4. the world, the mod and the settings
if [ ! -d "$world" ]; then
  mkdir -p "$world/worldmods"
  cat > "$world/world.mt" <<'EOF'
gameid = mineclone2
world_name = Build Lab Hub
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
mod_storage_backend = sqlite3
creative_mode = false
enable_damage = true
load_mod_classroom = true
EOF
fi
mkdir -p "$world/worldmods/classroom"
for f in init.lua activity.lua roster.lua plots.lua spots.lua viewing.lua areas.lua portals.lua ocean.lua pregen.lua mobs.lua limits.lua mod.conf; do
  curl -fsSL -o "$world/worldmods/classroom/$f" "$base/classroom/$f" || { echo "Could not download $f from $base."; exit 1; }
done
echo "Installed the classroom mod."

if [ ! -f "$dir/minetest.conf" ]; then
  cat > "$dir/minetest.conf" <<'EOF'
# Build Lab hub world. Edit this file and restart the server to change a setting.
name = teacher
server_announce = false
max_users = 120
motd = Build Lab. Start at the hub and walk through a portal.
disallow_empty_password = true
default_privs = interact
strict_protocol_version_checking = true
enable_rollback_recording = true

# Survival is the default game mode. The areas switch players to creative where it belongs.
creative_mode = false
enable_damage = true
enable_pvp = true
mcl_keepInventory = true
static_spawnpoint = 0,201,-2
time_speed = 0

# Peaceful animals only, few of them, and nothing that breaks blocks. VoxeLibre has no cap per
# chunk. It caps mobs near each player by type, mcl_mob_cap_player allows that many per player
# online, and mcl_mob_cap_total is the most in the whole world.
mobs_spawn = true
only_peaceful_mobs = true
mobs_griefing = false
mcl_explosions_griefing = false
mcl_mob_cap_total = 100
mcl_mob_cap_hostile = 10
mcl_mob_cap_non_hostile = 30
mcl_mob_cap_player = 10

max_block_send_distance = 8
max_block_generate_distance = 6
active_block_range = 2
mcl_game_music = false
vl_cavesounds = false
flame_sound = false

# The classroom mod
classroom_hub = true
classroom_hub_y = 200
classroom_max_computer = 100
classroom_plot_width = 100
classroom_plot_length = 100
classroom_plot_columns = 6
classroom_default_z = 50
classroom_item_mode = allowlist
classroom_allowed_items = group:building_block
EOF
fi

# 5. the roster, if there is a class list
if [ -f "$class" ]; then
  curl -fsSL -o "$dir/make-roster.sh" "$base/make-roster.sh"
  bash "$dir/make-roster.sh" "$class" data "$world" || echo "The roster was not made. Fix $class and run this again."
else
  echo "No $class here, so there is no roster yet and anyone could join. To make one: put class.txt beside you and run again."
fi

[ "$action" = "setup" ] && { echo "Set up. Run: bash hub-local.sh"; exit 0; }

# Run it in the background, start it at login and restart it if it stops (launchd).
label="com.porttack.buildlab"
plist="$HOME/Library/LaunchAgents/$label.plist"
if [ "$action" = "stop-autostart" ]; then
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  rm -f "$plist"
  echo "Stopped, and it will no longer start at login."
  exit 0
fi
if [ "$action" = "autostart" ]; then
  mkdir -p "$HOME/Library/LaunchAgents"
  cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key>
  <array>
    <string>$bin</string>
    <string>--server</string><string>--gameid</string><string>mineclone2</string>
    <string>--world</string><string>$world</string>
    <string>--config</string><string>$dir/minetest.conf</string>
    <string>--port</string><string>$port</string>
    <string>--logfile</string><string>$dir/server.log</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict><key>HOME</key><string>$dir/home</string></dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>15</integer>
  <key>StandardOutPath</key><string>$dir/run.log</string>
  <key>StandardErrorPath</key><string>$dir/run.log</string>
</dict>
</plist>
PLIST
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$plist"
  echo "The hub now runs in the background, starts when you log in, and restarts if it stops."
  echo "It must be the only copy running (stop any Control-C session first). Log: $dir/server.log"
  echo "To turn it off: bash hub-local.sh stop-autostart"
  echo "A closed lid still puts the Mac to sleep: use sudo pmset -a disablesleep 1, or clamshell mode."
  exit 0
fi

# 6. run it
args=(--server --gameid mineclone2 --world "$world" --config "$dir/minetest.conf" --port "$port" --logfile "$dir/server.log")
[ "$TERMINAL" = "1" ] && args+=(--terminal)
echo
echo "Starting the hub world on port $port. The first start builds the hub and takes about a minute."
echo "Join from the Luanti app: Join Game, address localhost (or this Mac's address), port $port,"
echo "name teacher. Then type /grantme all. Press Control-C here to stop the server."
echo "Log: $dir/server.log"
echo
echo $$ > "$dir/server.pid"
HOME="$dir/home" exec "$bin" "${args[@]}"
