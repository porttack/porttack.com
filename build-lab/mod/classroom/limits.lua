-- Limits: what students are allowed to place and use. Staff are never limited.
--
-- The default is an ALLOWLIST: a student can place and use only items on the allowed
-- list, and everything else is off, whatever it is. That covers potions, spawn eggs,
-- redstone, weapons, tools, food, buckets and whatever turns up next, without anyone
-- having to think of it first. Students can still pick items up and still dig with
-- their hands. They just can't place or use anything not allowed.
--
-- Settings (in minetest.conf):
--
--   classroom_item_mode = allowlist   (the default)
--       Only items in classroom_allowed_items work for students.
--   classroom_item_mode = blocklist
--       The old way: everything works except items in classroom_blocked_items.
--       Use this for a survival world, where students need tools and food.
--   classroom_item_mode = off
--       No item rules at all.
--
--   classroom_allowed_items = group:building_block
--       Item names and groups that count as allowed. VoxeLibre marks its plain
--       building blocks (stone, wood, glass, wool, slabs, stairs, concrete...) with the
--       group building_block, which is the default. To also allow decorations such as
--       fences, glass panes, torches, ladders, signs and flowers, add group:deco_block.
--       Anything can be added by name, for example mcl_blackstone:blackstone.
--
--   classroom_blocked_items = group:spawn_egg, mcl_tnt:tnt, mcl_buckets:bucket_lava,
--                             mcl_mobspawners:spawner, mcl_core:bedrock
--       Never allowed, even if it is on the allowed list. Always applied.
--
-- In a hub world (see areas.lua) the rule follows the area: building blocks only in
-- the hub and the creative area, and only the never-allowed list in the survival
-- areas, where students need tools and food.
--
-- This stops a student's own placing and using. It does not stop redstone-style
-- machines (a dispenser can still fire an egg) or items a student already placed.

return function(C)
	local mode = core.settings:get("classroom_item_mode") or "allowlist"
	local allowed_setting = core.settings:get("classroom_allowed_items") or "group:building_block"
	local blocked_setting = core.settings:get("classroom_blocked_items")
		or "group:spawn_egg, mcl_tnt:tnt, mcl_buckets:bucket_lava, mcl_mobspawners:spawner, mcl_core:bedrock"

	C.blocked = {} -- name -> true for every item that is restricted in some area
	C.vetoed = {} -- name -> true for items that are never allowed
	C.notallowed = {} -- name -> true for items that are off where only building blocks work
	C.item_mode = mode

	local function parse(setting)
		local list = { names = {}, groups = {} }
		if setting:match("^%s*none%s*$") then
			return list
		end
		for entry in setting:gmatch("[^,]+") do
			entry = entry:match("^%s*(.-)%s*$")
			local group = entry:match("^group:(.+)$")
			if group then
				list.groups[#list.groups + 1] = group
			elseif entry ~= "" then
				list.names[entry] = true
			end
		end
		return list
	end

	local function matches(name, def, list)
		if list.names[name] then
			return true
		end
		for _, g in ipairs(list.groups) do
			if def.groups and (def.groups[g] or 0) > 0 then
				return true
			end
		end
		return false
	end

	local function refuse(itemstack, user)
		core.chat_send_player(user:get_player_name(), core.colorize("#ffdd55",
			"That item is not allowed here. You can build with blocks."))
		return itemstack
	end

	-- The rule that applies to this player right now.
	local function rule_for(user)
		if C.hub_mode then
			return C.region_items_rule(user)
		end
		return mode
	end

	-- May this player use this item? Staff always may.
	local function may_use(name, user)
		if not user or not user.is_player or not user:is_player() then
			return true -- a mod or machine, not a student
		end
		if C.is_staff(user:get_player_name()) then
			return true
		end
		if C.vetoed[name] then
			return false
		end
		return not (rule_for(user) == "allowlist" and C.notallowed[name])
	end

	C.may_use = may_use

	-- Make an item unusable for students where it is not allowed: placing it, and
	-- using it where it has an action of its own (tools, food, potions, and the like).
	local function restrict(name, def)
		C.blocked[name] = true
		local old_place = def.on_place
		local old_secondary = def.on_secondary_use
		local old_use = def.on_use
		core.override_item(name, {
			on_place = function(itemstack, placer, pointed_thing, ...)
				if not may_use(name, placer) then
					return refuse(itemstack, placer)
				end
				if old_place then
					return old_place(itemstack, placer, pointed_thing, ...)
				end
				return core.item_place(itemstack, placer, pointed_thing, ...)
			end,
			on_secondary_use = old_secondary and function(itemstack, user, pointed_thing, ...)
				if not may_use(name, user) then
					return refuse(itemstack, user)
				end
				return old_secondary(itemstack, user, pointed_thing, ...)
			end or nil,
			on_use = old_use and function(itemstack, user, pointed_thing, ...)
				if not may_use(name, user) then
					return refuse(itemstack, user)
				end
				return old_use(itemstack, user, pointed_thing, ...)
			end or nil,
		})
	end

	core.register_on_mods_loaded(function()
		if mode ~= "allowlist" and mode ~= "blocklist" then
			return
		end
		local allow = parse(allowed_setting)
		local veto = parse(blocked_setting)
		local use_allowlist = mode == "allowlist" or C.hub_mode
		local started = core.get_us_time()
		local kept, restricted = 0, 0
		for name, def in pairs(core.registered_items) do
			-- Never touch the empty hand, air, or the engine's placeholders.
			if name ~= "" and name ~= "air" and name ~= "ignore" and name ~= "unknown"
					and def.type ~= "none" then
				local vetoed = matches(name, def, veto)
				local notallowed = not matches(name, def, allow)
				if vetoed then
					C.vetoed[name] = true
				end
				if notallowed then
					C.notallowed[name] = true
				end
				if vetoed or (use_allowlist and notallowed) then
					restrict(name, def)
					restricted = restricted + 1
				else
					kept = kept + 1
				end
			end
		end
		core.log("action", string.format(
			"[classroom] item rules (%s%s): %d allowed, %d restricted somewhere, in %d ms",
			mode, C.hub_mode and ", follows the area" or "", kept, restricted,
			math.floor((core.get_us_time() - started) / 1000)))
	end)
end
