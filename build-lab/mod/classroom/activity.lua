-- Activity: a plain log of who joined, left or was refused, with the network
-- address each came from, plus an alert to staff when a student's name turns up
-- from an address it hasn't used before.
--
-- /logins shows the latest events in a readable form ("3 min ago", problems marked with !),
-- and /activity shows the raw lines with full times.
--
-- The log is <world>/activity.log. Luanti already refuses a second login under a
-- name that is currently connected, and its own server log (docker compose logs)
-- records every join and leave with the address too. This file keeps a cleaner,
-- permanent copy and adds refusals and address changes.
--
-- An address change is a clue, not proof: a Mac can get a new address from the
-- school network, and a student can sit at a different computer. Look at who it
-- was and ask.

return function(C)
	local path = core.get_worldpath() .. "/activity.log"
	local storage = core.get_mod_storage()
	local joined_at = {} -- name -> time of join

	function C.log(kind, name, detail)
		local f = io.open(path, "a")
		if not f then
			return
		end
		f:write(string.format("%s %-8s %s %s\n", os.date("%Y-%m-%d %H:%M:%S"), kind, name or "", detail or ""))
		f:close()
	end

	-- Remember every address a name has joined from (the last ten). Returns true
	-- if this is a new address for a name that already had at least one.
	function C.note_address(name, ip)
		local key = "addr:" .. name
		local list = {}
		for a in storage:get_string(key):gmatch("[^,]+") do
			list[#list + 1] = a
		end
		local known = false
		for _, a in ipairs(list) do
			if a == ip then
				known = true
			end
		end
		local changed = #list > 0 and not known
		if not known then
			list[#list + 1] = ip
			while #list > 10 do
				table.remove(list, 1)
			end
			storage:set_string(key, table.concat(list, ","))
		end
		return changed, list
	end

	local function alert_staff(msg)
		for _, p in ipairs(core.get_connected_players()) do
			local n = p:get_player_name()
			if C.is_staff(n) then
				core.chat_send_player(n, core.colorize("#ff9966", msg))
			end
		end
	end

	local function address_of(name)
		local info = core.get_player_information(name)
		return info and info.address or "unknown"
	end

	core.register_on_joinplayer(function(player)
		local name = player:get_player_name()
		local ip = address_of(name)
		joined_at[name] = os.time()
		C.log("JOIN", name, ip)
		if not C.is_staff(name) then
			local changed, list = C.note_address(name, ip)
			if changed then
				C.log("NEWADDR", name, ip .. " (before: " .. table.concat(list, ", ") .. ")")
				alert_staff("Check: " .. name .. " joined from a new address (" .. ip .. "). "
					.. "It could be a new seat, or someone using their name. /who shows who is on.")
			end
		end
	end)

	core.register_on_leaveplayer(function(player, timed_out)
		local name = player:get_player_name()
		local mins = joined_at[name] and math.floor((os.time() - joined_at[name]) / 60) or 0
		C.log("LEAVE", name, mins .. " min" .. (timed_out and " (timed out)" or ""))
		joined_at[name] = nil
	end)

	core.register_chatcommand("who", {
		description = "Show who is online, with their addresses and how long they have been on",
		privs = { server = true },
		func = function()
			local lines = {}
			for _, p in ipairs(core.get_connected_players()) do
				local name = p:get_player_name()
				local mins = joined_at[name] and math.floor((os.time() - joined_at[name]) / 60) or 0
				lines[#lines + 1] = string.format("%s  %s  %d min", name, address_of(name), mins)
			end
			table.sort(lines)
			if #lines == 0 then
				return true, "No one is online."
			end
			return true, #lines .. " online:\n" .. table.concat(lines, "\n")
		end,
	})

	core.register_chatcommand("activity", {
		params = "[how many lines]",
		description = "Show the most recent joins, leaves and refusals",
		privs = { server = true },
		func = function(_, param)
			local n = math.min(tonumber(param) or 15, 40)
			local f = io.open(path, "r")
			if not f then
				return true, "Nothing logged yet."
			end
			local lines = {}
			for line in f:lines() do
				lines[#lines + 1] = line
				if #lines > 200 then
					table.remove(lines, 1)
				end
			end
			f:close()
			local out = {}
			for i = math.max(1, #lines - n + 1), #lines do
				out[#out + 1] = lines[i]
			end
			return true, table.concat(out, "\n")
		end,
	})

	-- Turn a log line into { t = time, kind = "JOIN", rest = "name address" }.
	local function parse_line(line)
		local y, mo, d, h, mi, sec, kind, rest =
			line:match("^(%d+)%-(%d+)%-(%d+) (%d+):(%d+):(%d+) (%S+)%s*(.*)$")
		if not y then
			return nil
		end
		local t = os.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d),
			hour = tonumber(h), min = tonumber(mi), sec = tonumber(sec) })
		return { t = t, kind = kind, rest = rest }
	end

	local function ago(seconds)
		if seconds < 60 then
			return "just now"
		end
		local m = math.floor(seconds / 60)
		if m < 60 then
			return m .. " min ago"
		end
		local h = math.floor(m / 60)
		if h < 48 then
			return h .. " h ago"
		end
		return math.floor(h / 24) .. " days ago"
	end

	core.register_chatcommand("logins", {
		params = "[how many]",
		description = "The most recent joins, leaves and problems, newest first",
		privs = { server = true },
		func = function(_, param)
			local n = math.max(1, math.min(tonumber(param) or 10, 30))
			local f = io.open(path, "r")
			if not f then
				return true, "Nothing logged yet."
			end
			local events = {}
			for line in f:lines() do
				local e = parse_line(line)
				if e then
					events[#events + 1] = e
					if #events > 300 then
						table.remove(events, 1)
					end
				end
			end
			f:close()
			local now = os.time()
			local out = {}
			for i = #events, math.max(1, #events - n + 1), -1 do
				local e = events[i]
				local flag = (e.kind == "REFUSED" or e.kind == "NEWADDR") and "!" or " "
				out[#out + 1] = string.format("%s %-12s %-8s %s", flag, ago(now - e.t), e.kind, e.rest)
			end
			if #out == 0 then
				return true, "Nothing logged yet."
			end
			local online = #core.get_connected_players()
			return true, string.format("%d online now. Last %d events, newest first (! means look at this):\n%s",
				online, #out, table.concat(out, "\n"))
		end,
	})

	core.register_chatcommand("resetaddress", {
		params = "<name>",
		description = "Forget the addresses a name has joined from",
		privs = { server = true },
		func = function(_, param)
			local name = param:match("^%s*(%S+)")
			if not name then
				return false, "Usage: /resetaddress NAME"
			end
			storage:set_string("addr:" .. name, "")
			return true, "Forgot the addresses for " .. name .. "."
		end,
	})
end
