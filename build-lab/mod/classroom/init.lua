-- classroom: teacher tools for a classroom Luanti server.
--
--   /freeze  /unfreeze   hold every student in place (they can still look around)
--   /lock    /unlock     stop students placing and digging blocks
--   /pause   /resume     freeze and lock together, with a banner on screen
--   /classroom           show the current state
--
-- Also loads three more parts (see each file):
--   activity.lua a log of joins, leaves and refusals, address-change alerts, /who
--   roster.lua   only names on the class list can join (no student-made accounts)
--   plots.lua    each student can build only in their own plot, plus /invite
--   spots.lua    /spot sends a student to their plot, /spotall sends everyone
--   viewing.lua  /visit, /gallery (everyone looks at the next plot) and /grade (staff walk the plots)
--   areas.lua    a hub world: neutral ground, and creative / survival / pvp areas
--   ocean.lua    the ocean floor, water, sea life and wildlife
--   mobs.lua     /mobs on|off|near, and a lag watcher that clears hostile mobs and pauses spawning
--   portals.lua  the hub platform, the portals, and walking through them
--   limits.lua   students can place and use only building blocks (an allowlist)
--
-- Staff are never frozen or locked. Staff means any account with the "server"
-- privilege. The server owner has it automatically, and you can give it to another
-- teacher with:  /grant NAME server
-- The commands need the same privilege, so students cannot use them.
-- State resets to "unlocked and unfrozen" whenever the server restarts.

local state = { frozen = false, locked = false }
local anchors = {}  -- player name -> invisible entity holding that player
local huds = {}     -- player name -> banner HUD id

local function is_staff(name)
	return core.check_player_privs(name, { server = true })
end

-- Shared between the parts of this mod.
local C = { state = state, is_staff = is_staff }
classroom = C -- also usable by other mods and tests
local modpath = core.get_modpath(core.get_current_modname())
dofile(modpath .. "/activity.lua")(C)
dofile(modpath .. "/roster.lua")(C)
dofile(modpath .. "/plots.lua")(C)
dofile(modpath .. "/spots.lua")(C)
dofile(modpath .. "/viewing.lua")(C)
dofile(modpath .. "/areas.lua")(C)
dofile(modpath .. "/ocean.lua")(C)
dofile(modpath .. "/portals.lua")(C)
dofile(modpath .. "/pregen.lua")(C)
dofile(modpath .. "/mobs.lua")(C)
dofile(modpath .. "/limits.lua")(C)

-- An invisible entity that a frozen player is attached to. An attached player
-- cannot walk, jump or fly, but can still look around.
core.register_entity("classroom:anchor", {
	initial_properties = {
		visual = "sprite",
		textures = { "blank.png" },
		is_visible = false,
		physical = false,
		pointable = false,
		static_save = false,
	},
})

local function freeze_player(player)
	local name = player:get_player_name()
	if anchors[name] or is_staff(name) or player:get_attach() then
		return
	end
	local obj = core.add_entity(player:get_pos(), "classroom:anchor")
	if not obj then
		return
	end
	player:set_attach(obj, "", { x = 0, y = 0, z = 0 }, { x = 0, y = 0, z = 0 })
	anchors[name] = obj
end

local function unfreeze_player(player)
	local name = player:get_player_name()
	local obj = anchors[name]
	if not obj then
		return
	end
	player:set_detach()
	obj:remove()
	anchors[name] = nil
end

local function banner_text()
	if state.frozen and state.locked then
		return "PAUSED. Hands off the computer, eyes up."
	elseif state.frozen then
		return "Frozen. Eyes up."
	elseif state.locked then
		return "Building is locked. Eyes up."
	end
end

local function update_banner(player)
	local name = player:get_player_name()
	if huds[name] then
		player:hud_remove(huds[name])
		huds[name] = nil
	end
	local text = banner_text()
	if text and not is_staff(name) then
		huds[name] = player:hud_add({
			hud_elem_type = "text",
			position = { x = 0.5, y = 0.1 },
			offset = { x = 0, y = 0 },
			text = text,
			number = 0xFFDD55,
			alignment = { x = 0, y = 0 },
			size = { x = 3, y = 3 },
			z_index = 100,
		})
	end
end

local function apply_all()
	for _, player in ipairs(core.get_connected_players()) do
		if state.frozen then
			freeze_player(player)
		else
			unfreeze_player(player)
		end
		update_banner(player)
	end
end

local function announce(msg)
	core.chat_send_all(core.colorize("#ffdd55", msg))
end

-- Building rules. The engine asks core.is_protected before any player digs or
-- places a node. A node is refused when the building lock is on, or when the
-- player is outside their own plot (see plots.lua). Calls with an empty name
-- (mods, explosions) pass through.
local old_is_protected = core.is_protected
function core.is_protected(pos, name)
	if name and name ~= "" then
		if state.locked and not is_staff(name) then
			return true
		end
		if not C.can_build(pos, name) then
			return true
		end
	end
	return old_is_protected(pos, name)
end

local function command(name, description, func)
	core.register_chatcommand(name, {
		description = description,
		privs = { server = true },
		func = func,
	})
end

command("freeze", "Hold every student in place", function()
	state.frozen = true
	apply_all()
	announce("The teacher has frozen movement. Eyes up.")
	return true, "Students frozen. /unfreeze to release them."
end)

command("unfreeze", "Let students move again", function()
	state.frozen = false
	apply_all()
	announce("Movement is back on.")
	return true, "Students released."
end)

command("lock", "Stop students placing and digging blocks", function()
	state.locked = true
	apply_all()
	announce("Building is locked. Hands off the computer.")
	return true, "Building locked. /unlock to allow it again."
end)

command("unlock", "Let students place and dig blocks again", function()
	state.locked = false
	apply_all()
	announce("Building is back on.")
	return true, "Building unlocked."
end)

command("pause", "Freeze and lock everyone with a banner", function()
	state.frozen = true
	state.locked = true
	apply_all()
	announce("Paused. Hands off the computer, eyes up.")
	return true, "Paused. /resume to continue."
end)

command("resume", "Undo /pause", function()
	state.frozen = false
	state.locked = false
	apply_all()
	announce("Back to work.")
	return true, "Resumed."
end)

command("classroom", "Show the freeze and lock state", function()
	local students, staff = 0, 0
	for _, player in ipairs(core.get_connected_players()) do
		if is_staff(player:get_player_name()) then
			staff = staff + 1
		else
			students = students + 1
		end
	end
	return true, string.format("Frozen: %s. Locked: %s. Online: %d students, %d staff.",
		state.frozen and "yes" or "no", state.locked and "yes" or "no", students, staff)
end)

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	-- Wait a moment so the player has a position before attaching.
	core.after(1, function()
		local p = core.get_player_by_name(name)
		if p then
			if state.frozen then
				freeze_player(p)
			end
			update_banner(p)
		end
	end)
end)

core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	local obj = anchors[name]
	if obj then
		obj:remove()
		anchors[name] = nil
	end
	huds[name] = nil
end)
