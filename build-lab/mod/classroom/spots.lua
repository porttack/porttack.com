-- Spots: /spot sends a student to their own plot, so they do not have to type
-- coordinates or have the teleport privilege. The coordinates come from the roster
-- and the plot settings (see plots.lua). Students land at height 150 and fall to
-- the ground.
--
--   /spot          go to your plot
--   /spot NAME     staff only: send a student to their plot
--   /spotall       staff only: send every student to their plot

return function(C)
	local function spot_y()
		-- in a hub world the plots sit on a flat floor, and you land on it
		return C.creative_y and (C.creative_y + 1) or 150
	end

	-- Position of a student's spot, or nil if they have no computer number. With
	-- area = "ocean" it is the same spot in the ocean area, on the sea floor.
	function C.spot_pos(name, area)
		local e = C.roster_get(name)
		if not e or not e.computer then
			return nil
		end
		local cx, cz = C.plot_center(e, area == "ocean" and C.ocean_offset or 0)
		return { x = cx, y = spot_y(), z = cz }
	end

	core.register_chatcommand("spot", {
		params = "[name]",
		description = "Go to your plot (staff: send a student to theirs)",
		func = function(caller, param)
			local target = param:match("^%s*(%S+)")
			if target and target ~= caller and not C.is_staff(caller) then
				return false, "Only staff can send someone else to a spot."
			end
			target = target or caller
			local player = core.get_player_by_name(target)
			if not player then
				return false, target .. " is not online."
			end
			local pos = C.spot_pos(target)
			if not pos then
				return false, target .. " has no computer number on the roster. Ask the teacher or another adult."
			end
			player:set_pos(pos)
			return true, "Sent " .. (target == caller and "you" or target) .. " to X " .. pos.x .. ", Z " .. pos.z .. "."
		end,
	})

	core.register_chatcommand("spotall", {
		description = "Send every student to their plot",
		privs = { server = true },
		func = function()
			local sent, skipped = 0, 0
			for _, player in ipairs(core.get_connected_players()) do
				local name = player:get_player_name()
				if not C.is_staff(name) then
					local pos = C.spot_pos(name)
					if pos then
						player:set_pos(pos)
						sent = sent + 1
					else
						skipped = skipped + 1
					end
				end
			end
			return true, "Sent " .. sent .. " students to their plots. " .. skipped .. " have no computer number."
		end,
	})
end
