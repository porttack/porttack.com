-- Areas: a hub world. Students start on neutral ground (the hub) and walk through
-- portals into different areas of the same world, each with its own rules.
--
--   hub       neutral ground, in the sky. Creative, nobody can build or fight.
--   creative  creative mode, building only inside your own plot (see plots.lua). The plots
--             sit on a flat grass floor in the sky, so every plot is level and dry.
--   survival  survival mode, building and digging anywhere, no fighting between students.
--   pvp       survival mode, building and digging anywhere, students can fight.
--   museum    a look-only gallery of good builds that staff copy in (see portals.lua).
--   ocean     like creative, but the plots are on the sea floor under 24 blocks of water,
--             so students can build under water.
--
-- One server can only have one world, so the areas are boxes of one big world, far
-- apart. The rules follow the player: whichever box they stand in decides their game
-- mode, their inventory, whether they can build, whether they can be hurt by another
-- student, and which items work. Switching areas swaps the player's inventory, so
-- what they carry in survival stays in survival. Staff are switched too, so a teacher
-- sees what a student sees, but they are never held in or limited. A student found
-- outside every area is sent back to the hub.
--
-- Turn it on with classroom_hub = true in minetest.conf. Settings:
--   classroom_hub_y            height of the hub platform (default 200)
--   classroom_creative_y       height of the flat floor the plots sit on (default 250)
--   classroom_ocean_depth      how deep the water is in the ocean area (default 24)
--   classroom_max_computer     the highest computer number, which sizes the creative
--                              area (default 36)
--   classroom_play_radius      how far from the middle of their class's survival or pvp
--                              world a student can walk (default 300; 0 = no edge)
-- The survival area is centred on x 4000, z 0 and the pvp area on x 8000, z 0, each
-- reaching 1000 blocks in every direction. The museum is at x 11900 to 12800, and the ocean at x 15040 to 15660.

return function(C)
	C.hub_mode = core.settings:get_bool("classroom_hub", false)
	if not C.hub_mode then
		return
	end

	local HUB_Y = tonumber(core.settings:get("classroom_hub_y")) or 200
	local MAX_COMPUTER = tonumber(core.settings:get("classroom_max_computer")) or 36
	local width = C.plot_width
	local length = C.plot_length
	local columns = C.plot_columns
	local rows = columns > 0 and math.ceil(MAX_COMPUTER / columns) or 1
	local cols = columns > 0 and columns or MAX_COMPUTER
	local z0 = tonumber(core.settings:get("classroom_default_z")) or 50

	C.hub_y = HUB_Y
	C.creative_y = tonumber(core.settings:get("classroom_creative_y")) or 250
	C.hub_spawn = { x = 0, y = HUB_Y + 1, z = -2 }

	-- The boxes. Only x and z matter; height is not checked.
	local boxes = {
		hub = { x1 = -50, x2 = 50, z1 = -50, z2 = 50 },
		creative = {
			x1 = 40,
			x2 = cols * width + math.floor(width / 2) + 10,
			z1 = z0 - math.floor(length / 2) - 10,
			z2 = z0 + (rows - 1) * length + math.floor(length / 2) + 10,
		},
		-- Each class has its own copy of survival and pvp, 2500 blocks apart in z: class 0
		-- (no class) at z 0, class 1 at z 2500 and so on. The box covers all of them.
		survival = { x1 = 3000, x2 = 5000, z1 = -1000, z2 = 1000 + 10 * 2500 },
		pvp = { x1 = 7000, x2 = 9000, z1 = -1000, z2 = 1000 + 10 * 2500 },
		museum = { x1 = 11900, x2 = 12800, z1 = -50, z2 = 800 },
	}
	-- The ocean has the same layout as the creative area, moved 15000 blocks east.
	C.ocean_offset = 15000
	C.ocean_depth = tonumber(core.settings:get("classroom_ocean_depth")) or 24
	boxes.ocean = {
		x1 = boxes.creative.x1 + C.ocean_offset, x2 = boxes.creative.x2 + C.ocean_offset,
		z1 = boxes.creative.z1, z2 = boxes.creative.z2,
	}
	C.area_boxes = boxes

	C.CLASS_STEP = 2500
	function C.class_z(class)
		return (class or 0) * C.CLASS_STEP
	end
	-- True if z is inside the given class's own copy of survival or pvp.
	function C.in_class_slice(z, class)
		return math.abs(z - C.class_z(class)) <= 1000
	end

	-- Students in survival and pvp stay within PLAY_RADIUS blocks of the middle of their
	-- class's copy. The server only has to make map where students can walk, and
	-- /pregen makes all of it ahead of time. A student who reaches the edge is put back
	-- where they were standing a moment ago. Staff are never held.
	-- classroom_play_radius = 0 turns the edge off.
	C.PLAY_RADIUS = tonumber(core.settings:get("classroom_play_radius")) or 300
	function C.play_centre(area, class)
		local b = boxes[area]
		return math.floor((b.x1 + b.x2) / 2), C.class_z(class)
	end
	function C.outside_play_area(area, pos, class)
		if C.PLAY_RADIUS <= 0 then
			return false
		end
		local cx, cz = C.play_centre(area, class)
		return math.abs(pos.x - cx) > C.PLAY_RADIUS or math.abs(pos.z - cz) > C.PLAY_RADIUS
	end

	-- What each area allows.
	--   mode   the player's game mode there
	--   inv    which saved inventory they carry (areas with the same name share one)
	--   build  false: nobody builds; "plots": only in their own plot; true: anywhere
	--   pvp    whether students can hurt each other
	--   items  "allowlist": only building blocks work; "blocklist": only the never-allowed list is off
	local rules = {
		hub = { label = "the hub", mode = "creative", inv = "creative", build = false, pvp = false, items = "allowlist" },
		creative = { label = "the creative area", mode = "creative", inv = "creative", build = "plots", pvp = false, items = "allowlist" },
		survival = { label = "the survival area", mode = "survival", inv = "survival", build = true, pvp = false, items = "blocklist" },
		pvp = { label = "the PvP area", mode = "survival", inv = "pvp", build = true, pvp = true, items = "blocklist" },
		museum = { label = "the museum", mode = "creative", inv = "creative", build = false, pvp = false, items = "allowlist" },
		ocean = { label = "the ocean", mode = "creative", inv = "creative", build = "plots", pvp = false, items = "allowlist" },
	}
	C.area_rules = rules

	local order = { "hub", "creative", "survival", "pvp", "museum", "ocean" }

	function C.region_of(pos)
		for _, name in ipairs(order) do
			local b = boxes[name]
			if pos.x >= b.x1 and pos.x <= b.x2 and pos.z >= b.z1 and pos.z <= b.z2 then
				return name
			end
		end
		return nil
	end

	local function region_of_player(player)
		return C.region_of(player:get_pos())
	end

	-- May this player place or dig at pos?
	function C.region_can_build(pos, name)
		if C.is_staff(name) then
			return true
		end
		local r = C.region_of(pos)
		if not r then
			return false
		end
		local b = rules[r].build
		if b == "plots" then
			return C.plot_allows(pos, name, r == "ocean" and C.ocean_offset or 0)
		end
		return b == true
	end

	-- Which item rule applies to this player right now?
	function C.region_items_rule(user)
		local r = region_of_player(user)
		return r and rules[r].items or "allowlist"
	end

	-- Can this player hurt (or be hurt by) another student here?
	local function pvp_here(player)
		local r = region_of_player(player)
		return r ~= nil and rules[r].pvp
	end

	-- Cancel damage between students outside the pvp area. It covers hits, arrows and
	-- fireballs, because VoxeLibre reports all of them with the student as the source.
	function C.pvp_modifier(obj, damage, reason)
		if not obj:is_player() or not reason or not reason.source then
			return
		end
		local src = reason.source
		if src.is_player and src:is_player() and src ~= obj then
			if not (pvp_here(obj) and pvp_here(src)) then
				return 0
			end
		end
	end

	if core.global_exists("mcl_damage") then
		mcl_damage.register_modifier(C.pvp_modifier, 100)
	end

	-- A player who dies in the pvp area drops their inventory where they died, and anyone
	-- can pick it up. A death anywhere else keeps the inventory (mcl_keepInventory, set
	-- in minetest.conf). VoxeLibre asks the keepInventory setting at the moment of death,
	-- so we answer that question by where the player who just died is standing.
	-- classroom_pvp_drops = false turns this off.
	if core.global_exists("vl_tuning") and core.settings:get_bool("classroom_pvp_drops", true) then
		local setting = vl_tuning.setting("gamerule:keepInventory")
		local base_getter = setting.getter
		-- Who is dying right now. Noted when damage would take the hit points to zero,
		-- which happens just before VoxeLibre asks the question. A player who is dead and
		-- has not yet clicked Respawn does not count.
		local dying
		core.register_on_player_hpchange(function(player, change)
			if change < 0 and player:get_hp() + change <= 0 then
				dying = { name = player:get_player_name(), t = core.get_us_time() }
			end
			return change
		end, true)
		function C.dying_in_pvp()
			if not dying or core.get_us_time() - dying.t > 2000000 then
				return false
			end
			local player = core.get_player_by_name(dying.name)
			return player ~= nil and region_of_player(player) == "pvp"
		end
		setting.getter = function()
			if C.dying_in_pvp() then
				return false
			end
			return base_getter()
		end
	end

	---------------------------------------------------------------------------
	-- Saving and loading a player's inventory per group, so that creative items
	-- never follow a student into survival.

	local function save_inventory(player, group)
		local inv = player:get_inventory()
		local data = {}
		for listname, stacks in pairs(inv:get_lists()) do
			local strings = {}
			for i, stack in ipairs(stacks) do
				strings[i] = stack:to_string()
			end
			data[listname] = strings
		end
		player:get_meta():set_string("classroom_inv_" .. group, core.serialize(data))
	end

	local function load_inventory(player, group)
		local inv = player:get_inventory()
		local saved = core.deserialize(player:get_meta():get_string("classroom_inv_" .. group) or "")
		for listname in pairs(inv:get_lists()) do
			local strings = saved and saved[listname]
			if strings then
				local stacks = {}
				for i, str in ipairs(strings) do
					stacks[i] = ItemStack(str)
				end
				inv:set_list(listname, stacks)
			else
				inv:set_list(listname, {})
			end
		end
	end

	-- Change which saved inventory the player is carrying.
	local function swap_inventory(player, group)
		local meta = player:get_meta()
		local last = meta:get_string("classroom_inv_group")
		if last == "" then
			meta:set_string("classroom_inv_group", group) -- first time: what they hold is theirs
			return
		end
		if last == group then
			return
		end
		save_inventory(player, last)
		load_inventory(player, group)
		meta:set_string("classroom_inv_group", group)
	end

	local function set_fly(name, on)
		local privs = core.get_player_privs(name)
		if (privs.fly == true) ~= on then
			privs.fly = on or nil
			core.set_player_privs(name, privs)
		end
	end

	local state = {} -- player name -> { region = "hub" }

	-- Put a student into an area: game mode, flying, inventory, health.
	local function enter(player, region)
		local name = player:get_player_name()
		local rule = rules[region]
		local st = state[name]
		local came_from = st and st.region
		state[name] = { region = region }
		swap_inventory(player, rule.inv)
		if core.global_exists("mcl_gamemode") then
			if mcl_gamemode.get_gamemode(player) ~= rule.mode then
				mcl_gamemode.set_gamemode(player, rule.mode)
			end
		end
		if not C.is_staff(name) then
			set_fly(name, rule.mode == "creative")
		end
		if rule.mode == "survival" and came_from and rules[came_from].mode == "creative" then
			player:set_hp(player:get_properties().hp_max or 20)
		end
		if came_from then
			core.chat_send_player(name, core.colorize("#9fd8ff", "You are in " .. rule.label .. "."))
		end
		core.log("action", string.format("[classroom] %s entered %s (%s, inventory %s)",
			name, region, rule.mode, rule.inv))
	end
	C.area_enter = enter
	C.area_state = state

	local function go_home(player, message)
		player:set_pos(C.hub_spawn)
		if message then
			core.chat_send_player(player:get_player_name(), core.colorize("#ffdd55", message))
		end
	end
	C.go_home = go_home

	-- Check where every player is, twice a second.
	local timer = 0
	local last_inside = {} -- student -> the last spot they stood inside the edge
	local edge_told = {}
	core.register_globalstep(function(dt)
		timer = timer + dt
		if timer < 0.5 then
			return
		end
		timer = 0
		for _, player in ipairs(core.get_connected_players()) do
			local name = player:get_player_name()
			local r = region_of_player(player)
			if not r then
				-- Students are sent home. Staff are left where they are.
				if not C.is_staff(name) then
					go_home(player, "You went outside the areas. Use a portal to go somewhere.")
				end
			elseif (r == "survival" or r == "pvp") and not C.is_staff(name)
					and not C.in_class_slice(player:get_pos().z, C.class_of(name)) then
				go_home(player, "That is another class's world. Use the portal to go to yours.")
			elseif (r == "survival" or r == "pvp") and not C.is_staff(name)
					and C.outside_play_area(r, player:get_pos(), C.class_of(name)) then
				local back = last_inside[name]
				if back then
					player:set_pos(back)
					player:set_velocity(vector.new(0, 0, 0))
				else
					go_home(player, "You were past the edge of this world. Use the portal to come back.")
				end
				local now = core.get_us_time()
				if not edge_told[name] or now - edge_told[name] > 5000000 then
					edge_told[name] = now
					core.chat_send_player(name, core.colorize("#ffdd55",
						"That is the edge of this world. Turn around."))
				end
			elseif not state[name] or state[name].region ~= r then
				-- Staff are switched too, so a teacher sees what a student sees.
				enter(player, r)
			end
			if (r == "survival" or r == "pvp") and not C.outside_play_area(r, player:get_pos(), C.class_of(name)) then
				last_inside[name] = player:get_pos()
			end
		end
	end)

	core.register_on_joinplayer(function(player)
		local name = player:get_player_name()
		core.after(0.2, function()
			local p = core.get_player_by_name(name)
			if p then
				local r = region_of_player(p)
				if not r then
					if C.is_staff(name) then
						return
					end
					go_home(p)
					r = "hub"
				end
				enter(p, r)
			end
		end)
	end)

	core.register_on_newplayer(function(player)
		player:set_pos(C.hub_spawn)
	end)

	core.register_on_leaveplayer(function(player)
		state[player:get_player_name()] = nil
		last_inside[player:get_player_name()] = nil
		edge_told[player:get_player_name()] = nil
	end)

	-- /hub: go back to the neutral ground from anywhere.
	core.register_chatcommand("hub", {
		params = "[build | rebuild NAME | status]",
		description = "Go back to the hub. Staff: rebuild the hub, rebuild a floor, or see who is where",
		func = function(caller, param)
			local arg = param:match("^%s*(%S*)")
			if arg == "build" or arg == "status" or arg == "rebuild" then
				if not C.is_staff(caller) then
					return false, "Only staff can do that."
				end
				if arg == "build" then
					return C.build_hub()
				end
				if arg == "rebuild" then
					return C.rebuild_area(param:match("^%s*%S+%s+(%S+)") or "")
				end
				local counts = { hub = 0, creative = 0, survival = 0, pvp = 0, museum = 0, ocean = 0, elsewhere = 0 }
				for _, player in ipairs(core.get_connected_players()) do
					local r = region_of_player(player)
					counts[r or "elsewhere"] = counts[r or "elsewhere"] + 1
				end
				return true, string.format("hub %d, creative %d, ocean %d, survival %d, pvp %d, museum %d, elsewhere %d",
					counts.hub, counts.creative, counts.ocean, counts.survival, counts.pvp, counts.museum, counts.elsewhere)
			end
			local player = core.get_player_by_name(caller)
			if not player then
				return false, "You are not online."
			end
			go_home(player)
			return true, "Back at the hub."
		end,
	})

	core.log("action", string.format("[classroom] hub world on: hub y %d, creative x %d..%d z %d..%d",
		HUB_Y, boxes.creative.x1, boxes.creative.x2, boxes.creative.z1, boxes.creative.z2))
end
