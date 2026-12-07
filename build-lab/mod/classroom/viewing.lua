-- Viewing: ways to look at other students' plots.
--
--   /visit NAME        anyone: go and look at a classmate's plot
--   /gallery           staff: send every student to the next classmate's plot
--   /gallery N         staff: shift everyone N plots along (so /gallery 3 skips ahead)
--   /gallery stop      staff: send everyone back to their own plot
--   /grade             staff: go to the plot you were last at (the first, to start)
--   /grade next, /grade prev, /grade NAME, /grade list
--
-- Plots are visited in roster order (by class row, then computer number). Looking is
-- all a visitor can do: the plots stay protected from everyone but their owner and
-- anyone invited. Students land high above the plot and fall to the ground.

return function(C)
	local shift = 0 -- how far the gallery has moved everyone
	local grade_at = {} -- staff name -> index into the ordered list

	-- Roster students who have a plot, in a fixed order.
	local function ordered()
		local list = {}
		for _, name in ipairs(C.roster_names()) do
			local e = C.roster_get(name)
			if e.computer then
				list[#list + 1] = { name = name, z = e.z, computer = e.computer }
			end
		end
		table.sort(list, function(a, b)
			if a.z ~= b.z then
				return a.z < b.z
			end
			if a.computer ~= b.computer then
				return a.computer < b.computer
			end
			return a.name < b.name
		end)
		return list
	end

	local function index_of(list, name)
		for i, e in ipairs(list) do
			if e.name == name then
				return i
			end
		end
	end

	-- Whose plot a student sees when the gallery is shifted by k.
	function C.gallery_target(name, k)
		local list = ordered()
		local i = index_of(list, name)
		if not i then
			return nil
		end
		return list[((i - 1 + k) % #list) + 1].name
	end

	-- Which student /grade goes to. arg is "", "next", "prev", or a name. Returns
	-- name, position and total, or nil and a message.
	function C.grade_pick(caller, arg)
		local list = ordered()
		if #list == 0 then
			return nil, "No students with a computer number are on the roster."
		end
		local i = grade_at[caller]
		if arg == "next" then
			i = i and (i % #list) + 1 or 1
		elseif arg == "prev" then
			i = i and ((i - 2) % #list) + 1 or #list
		elseif arg ~= "" then
			i = index_of(list, arg)
			if not i then
				return nil, arg .. " has no plot on the roster."
			end
		else
			i = i or 1
		end
		grade_at[caller] = i
		return list[i].name, i, #list
	end

	local function go(player, name)
		if player:get_attach() then
			return false
		end
		local pos = C.spot_pos(name)
		if not pos then
			return false
		end
		player:set_pos(pos)
		return true
	end

	core.register_chatcommand("visit", {
		params = "<name>",
		description = "Go and look at a classmate's plot",
		func = function(caller, param)
			local target = param:match("^%s*(%S+)")
			if not target then
				return false, "Usage: /visit NAME"
			end
			local player = core.get_player_by_name(caller)
			if not player then
				return false, "You are not online."
			end
			if not C.spot_pos(target) then
				return false, target .. " has no plot. Check the spelling and capital letters."
			end
			if not go(player, target) then
				return false, "You can't move right now."
			end
			return true, "You are at " .. target .. "'s plot. Look, but don't change anything. "
				.. "/spot takes you back to yours."
		end,
	})

	core.register_chatcommand("gallery", {
		params = "[N | stop]",
		description = "Send every student to the next classmate's plot (stop to return them)",
		privs = { server = true },
		func = function(_, param)
			local arg = param:match("^%s*(%S*)")
			local list = ordered()
			if #list < 2 then
				return false, "The gallery needs at least two students with computer numbers on the roster."
			end
			if arg == "stop" then
				shift = 0
			elseif tonumber(arg) then
				shift = math.floor(tonumber(arg))
			else
				shift = shift + 1
			end
			if shift % #list == 0 and arg ~= "stop" then
				shift = shift + 1 -- never leave a student at their own plot
			end
			local sent = 0
			for _, player in ipairs(core.get_connected_players()) do
				local name = player:get_player_name()
				if not C.is_staff(name) and index_of(list, name) then
					local target = arg == "stop" and name or C.gallery_target(name, shift)
					if go(player, target) then
						sent = sent + 1
						if arg == "stop" then
							core.chat_send_player(name, "Back at your own plot.")
						else
							core.chat_send_player(name, "Gallery: you are at " .. target
								.. "'s plot. Look, but don't change anything.")
						end
					end
				end
			end
			if arg == "stop" then
				return true, "Gallery over. Sent " .. sent .. " students back to their own plots."
			end
			return true, "Gallery step " .. shift .. ": moved " .. sent .. " students."
		end,
	})

	core.register_chatcommand("grade", {
		params = "[next | prev | list | NAME]",
		description = "Walk to each student's plot in turn",
		privs = { server = true },
		func = function(caller, param)
			local arg = param:match("^%s*(%S*)")
			if arg == "list" then
				local lines = {}
				for i, e in ipairs(ordered()) do
					lines[#lines + 1] = string.format("%d  %s  (computer %d, row %d)%s", i, e.name,
						e.computer, e.z, core.get_player_by_name(e.name) and "  online" or "")
				end
				if #lines == 0 then
					return false, "No students with a computer number are on the roster."
				end
				return true, table.concat(lines, "\n")
			end
			local name, i, total = C.grade_pick(caller, arg)
			if not name then
				return false, i
			end
			local player = core.get_player_by_name(caller)
			if not player then
				return false, "You are not online."
			end
			local pos = C.spot_pos(name)
			player:set_pos(pos)
			return true, string.format("%d of %d: %s, computer %d (X %d, Z %d). Press K to fly. /grade next for the next one.",
				i, total, name, C.roster_get(name).computer, pos.x, pos.z)
		end,
	})
end
