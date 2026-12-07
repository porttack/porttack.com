-- Spots: /spot sends a student to their own plot, so they do not have to type
-- coordinates or have the teleport privilege. The coordinates come from the roster:
-- X = computer number * 20 (the plot width), Z = the class row. Students land at
-- height 150 and fall to the ground.
--
--   /spot          go to your plot
--   /spot NAME     staff only: send a student to their plot
--   /spotall       staff only: send every student to their plot

return function(C)
	local SPOT_Y = 150

	-- Position of a student's spot, or nil if they have no computer number.
	function C.spot_pos(name)
		local e = C.roster_get(name)
		if not e or not e.computer then
			return nil
		end
		return { x = e.computer * C.plot_width, y = SPOT_Y, z = e.z }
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
