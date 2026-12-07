-- Limits: items that students may not place or use, because they can flood a
-- world with mobs, flames or lava and slow the server. Staff are exempt.
--
-- The list is the setting classroom_blocked_items in minetest.conf. It is a comma
-- separated list of item names and groups, for example:
--
--   classroom_blocked_items = group:spawn_egg, mcl_tnt:tnt, mcl_buckets:bucket_lava
--
-- That is also the default. Set it to the single word "none" to block nothing.
-- This stops a student's own placing and using. It does not stop redstone-style
-- machines (a dispenser can still fire an egg) or items a student already placed.

return function(C)
	local default_list = "group:spawn_egg, mcl_tnt:tnt, mcl_buckets:bucket_lava"
	local setting = core.settings:get("classroom_blocked_items") or default_list
	C.blocked = {}

	local function allowed(user)
		if not user or not user.is_player or not user:is_player() then
			return true -- a mod or machine, not a student
		end
		return C.is_staff(user:get_player_name())
	end

	local function refuse(itemstack, user)
		core.chat_send_player(user:get_player_name(), core.colorize("#ffdd55",
			"That item is not allowed in this class."))
		return itemstack
	end

	local function block(name)
		local def = core.registered_items[name]
		if not def or C.blocked[name] then
			return
		end
		C.blocked[name] = true
		local old_place = def.on_place
		local old_secondary = def.on_secondary_use
		core.override_item(name, {
			on_place = function(itemstack, placer, pointed_thing, ...)
				if not allowed(placer) then
					return refuse(itemstack, placer)
				end
				if old_place then
					return old_place(itemstack, placer, pointed_thing, ...)
				end
				return core.item_place(itemstack, placer, pointed_thing, ...)
			end,
			on_secondary_use = old_secondary and function(itemstack, user, pointed_thing, ...)
				if not allowed(user) then
					return refuse(itemstack, user)
				end
				return old_secondary(itemstack, user, pointed_thing, ...)
			end or nil,
		})
	end

	core.register_on_mods_loaded(function()
		if setting:match("^%s*none%s*$") then
			return
		end
		for entry in setting:gmatch("[^,]+") do
			entry = entry:match("^%s*(.-)%s*$")
			local group = entry:match("^group:(.+)$")
			if group then
				for name, def in pairs(core.registered_items) do
					if def.groups and (def.groups[group] or 0) > 0 then
						block(name)
					end
				end
			elseif entry ~= "" then
				block(entry)
			end
		end
		local n = 0
		for _ in pairs(C.blocked) do
			n = n + 1
		end
		core.log("action", "[classroom] blocked items for students: " .. n)
	end)
end
