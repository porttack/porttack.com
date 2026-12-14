-- Roster: only names on the class list can join, so students cannot create
-- accounts of their own. The list lives in <world>/roster.txt, one student per
-- line:  Name computer [z]
--
--   EricB 7        computer 7, in this world's default row (classroom_default_z)
--   MariaC 12 100  computer 12, in the row at z = 100
--   EricB 7 c3     computer 7, in class 3 (c0 or nothing: no class)
--
-- A class number (0 to 10) picks which copy of the survival and PvP worlds a student
-- is sent to, so classes never touch each other's builds. See areas.lua.
--
-- Lines starting with # are ignored. Names must match exactly, capitals included.
-- A student who is on the list chooses their own password the first time they join.
-- Staff (the "server" privilege, and the server owner) can always join.
-- If roster.txt is missing or empty, the roster is switched off and anyone can join.

return function(C)
	local path = core.get_worldpath() .. "/roster.txt"
	local default_z = tonumber(core.settings:get("classroom_default_z")) or 50
	local roster = {} -- name -> { computer = number or nil, z = number, class = 0..10 }
	local MAX_CLASS = 10

	-- "7", "7 100", "7 c3", "c3" after the name. Returns nil if something doesn't parse.
	local function parse_rest(rest)
		local e = { z = default_z, class = 0 }
		local numbers = {}
		for tok in rest:gmatch("%S+") do
			local c = tok:match("^[cC](%d+)$")
			if c then
				e.class = tonumber(c)
				if e.class > MAX_CLASS then
					return nil, "class numbers go from 0 to " .. MAX_CLASS
				end
			elseif tok:match("^%-?%d+$") then
				numbers[#numbers + 1] = tonumber(tok)
			else
				return nil, "I don't understand '" .. tok .. "'"
			end
		end
		e.computer = numbers[1]
		e.z = numbers[2] or default_z
		if #numbers > 2 then
			return nil, "too many numbers"
		end
		return e
	end

	local function count()
		local n = 0
		for _ in pairs(roster) do
			n = n + 1
		end
		return n
	end

	local function load()
		roster = {}
		local f = io.open(path, "r")
		if not f then
			return 0
		end
		for line in f:lines() do
			line = line:gsub("\r", ""):gsub("#.*$", "")
			line = line:match("^%s*(.-)%s*$")
			if line ~= "" then
				local name, rest = line:match("^(%S+)%s*(.*)$")
				local e = name and parse_rest(rest)
				if e then
					roster[name] = e
				end
			end
		end
		f:close()
		return count()
	end

	local function save()
		local names = {}
		for name in pairs(roster) do
			names[#names + 1] = name
		end
		table.sort(names)
		local f, err = io.open(path, "w")
		if not f then
			return false, err
		end
		for _, name in ipairs(names) do
			local e = roster[name]
			local line = name
			if e.computer then
				line = string.format("%s %d %d", name, e.computer, e.z)
			end
			if e.class and e.class > 0 then
				line = line .. " c" .. e.class
			end
			f:write(line .. "\n")
		end
		f:close()
		return true
	end

	C.roster_load = load
	C.roster_get = function(name)
		return roster[name]
	end
	-- The class number of a student: 0 for staff, students not on the roster and no class.
	C.class_of = function(name)
		local e = roster[name]
		return e and e.class or 0
	end
	C.max_class = MAX_CLASS
	-- Computer numbers used by more than one name. Two students on one computer
	-- number share a creative plot.
	C.roster_duplicates = function()
		local by, out = {}, {}
		for name, e in pairs(roster) do
			if e.computer then
				by[e.computer] = by[e.computer] or {}
				table.insert(by[e.computer], name)
			end
		end
		for comp, names in pairs(by) do
			if #names > 1 then
				table.sort(names)
				out[#out + 1] = { computer = comp, names = names }
			end
		end
		table.sort(out, function(a, b) return a.computer < b.computer end)
		return out
	end
	C.roster_active = function()
		return next(roster) ~= nil
	end
	C.roster_names = function()
		local names = {}
		for name in pairs(roster) do
			names[#names + 1] = name
		end
		table.sort(names)
		return names
	end

	load()

	core.register_on_prejoinplayer(function(name, ip)
		load() -- pick up edits to roster.txt without a restart
		if not C.roster_active() then
			return
		end
		if name == core.settings:get("name") or C.is_staff(name) then
			return
		end
		if roster[name] then
			return
		end
		C.log("REFUSED", name, (ip or "") .. " not on the class list")
		return "Your name is not on the class list. Check your spelling and capital letters, "
			.. "or ask the teacher or another adult."
	end)

	local function save_msg(ok, err, msg)
		if not ok then
			return false, "Could not save roster.txt: " .. tostring(err)
		end
		return true, msg
	end

	local function dup_text()
		local d = C.roster_duplicates()
		if #d == 0 then
			return nil
		end
		local out = {}
		for _, x in ipairs(d) do
			out[#out + 1] = "computer " .. x.computer .. ": " .. table.concat(x.names, ", ")
		end
		return "Shared computer numbers (those students share a creative plot): " .. table.concat(out, "; ")
	end

	core.register_chatcommand("roster", {
		params = "[list [CLASS] | add NAME [computer] [cN] | remove NAME | class N NAME... | check | reload]",
		description = "Show or change the class list that controls who can join, and each student's class number",
		privs = { server = true },
		func = function(caller, param)
			local action, rest = param:match("^(%S*)%s*(.*)$")
			action = action:lower()
			if action == "" or action == "list" then
				local only = tonumber(rest:match("^[cC]?(%d+)$"))
				local names = C.roster_names()
				if #names == 0 then
					return true, "The roster is empty, so anyone can join. /roster add NAME 7 c1 to start one."
				end
				local groups, order = {}, {}
				for _, n in ipairs(names) do
					local c = roster[n].class
					if only == nil or c == only then
						if not groups[c] then
							groups[c] = {}
							order[#order + 1] = c
						end
						table.insert(groups[c], n)
					end
				end
				table.sort(order)
				local out = { #names .. " names on the roster." }
				for _, c in ipairs(order) do
					out[#out + 1] = (c == 0 and "No class" or ("Class " .. c)) .. " (" .. #groups[c] .. "): " .. table.concat(groups[c], ", ")
				end
				return true, table.concat(out, "\n")
			elseif action == "reload" then
				return true, "Loaded " .. load() .. " names from roster.txt."
			elseif action == "check" then
				return true, dup_text() or "No two students share a computer number."
			elseif action == "add" then
				local name, more = rest:match("^(%S+)%s*(.*)$")
				if not name then
					return false, "Usage: /roster add NAME [computer] [cN]   (for example /roster add MariaC 12 c3)"
				end
				local e, why = parse_rest(more)
				if not e then
					return false, why .. ". Usage: /roster add NAME [computer] [cN]"
				end
				roster[name] = e
				local msg = "Added " .. name .. (e.class > 0 and (" to class " .. e.class) or "") .. "."
				local dup = e.computer and dup_text()
				return save_msg(save(), nil, msg .. (dup and ("\n" .. dup) or ""))
			elseif action == "remove" then
				local name = rest:match("^(%S+)")
				if not name or not roster[name] then
					return false, "That name is not on the roster."
				end
				roster[name] = nil
				return save_msg(save(), nil, "Removed " .. name .. ".")
			elseif action == "class" then
				local n, names = rest:match("^[cC]?(%d+)%s+(.+)$")
				n = tonumber(n)
				if not n or n > MAX_CLASS then
					return false, "Usage: /roster class N NAME [NAME ...]   (N is 0 to " .. MAX_CLASS .. ", 0 means no class)"
				end
				local done, missing = {}, {}
				for name in names:gmatch("%S+") do
					if roster[name] then
						roster[name].class = n
						done[#done + 1] = name
					else
						missing[#missing + 1] = name
					end
				end
				if #done == 0 then
					return false, "None of those names are on the roster: " .. table.concat(missing, ", ")
				end
				local msg = "Put " .. #done .. " student(s) in class " .. n .. ". They go to class " .. n .. "'s survival and PvP worlds from now on."
				if #missing > 0 then
					msg = msg .. " Not on the roster: " .. table.concat(missing, ", ") .. "."
				end
				return save_msg(save(), nil, msg)
			end
			return false, "Usage: /roster, /roster list [CLASS], /roster add NAME [computer] [cN], /roster remove NAME, /roster class N NAME..., /roster check, /roster reload"
		end,
	})
end
