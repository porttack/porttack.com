-- Roster: only names on the class list can join, so students cannot create
-- accounts of their own. The list lives in <world>/roster.txt, one student per
-- line:  Name computer [z]
--
--   EricB 7        computer 7, in this world's default row (classroom_default_z)
--   MariaC 12 100  computer 12, in the row at z = 100
--
-- Lines starting with # are ignored. Names must match exactly, capitals included.
-- A student who is on the list chooses their own password the first time they join.
-- Staff (the "server" privilege, and the server owner) can always join.
-- If roster.txt is missing or empty, the roster is switched off and anyone can join.

return function(C)
	local path = core.get_worldpath() .. "/roster.txt"
	local default_z = tonumber(core.settings:get("classroom_default_z")) or 50
	local roster = {} -- name -> { computer = number or nil, z = number }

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
				local name, comp, z = line:match("^(%S+)%s*(%d*)%s*(%-?%d*)$")
				if name then
					roster[name] = { computer = tonumber(comp), z = tonumber(z) or default_z }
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
			if e.computer then
				f:write(string.format("%s %d %d\n", name, e.computer, e.z))
			else
				f:write(name .. "\n")
			end
		end
		f:close()
		return true
	end

	C.roster_load = load
	C.roster_get = function(name)
		return roster[name]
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

	core.register_chatcommand("roster", {
		params = "[add <name> [computer [z]] | remove <name> | reload]",
		description = "Show or change the class list that controls who can join",
		privs = { server = true },
		func = function(caller, param)
			local action, rest = param:match("^(%S*)%s*(.*)$")
			if action == "" then
				local names = C.roster_names()
				if #names == 0 then
					return true, "The roster is empty, so anyone can join. /roster add NAME 7 to start one."
				end
				return true, #names .. " names: " .. table.concat(names, ", ")
			elseif action == "reload" then
				return true, "Loaded " .. load() .. " names from roster.txt."
			elseif action == "add" then
				local name, comp, z = rest:match("^(%S+)%s*(%d*)%s*(%-?%d*)$")
				if not name then
					return false, "Usage: /roster add NAME [computer [z]]"
				end
				roster[name] = { computer = tonumber(comp), z = tonumber(z) or default_z }
				local ok, err = save()
				if not ok then
					return false, "Could not save roster.txt: " .. tostring(err)
				end
				return true, "Added " .. name .. "."
			elseif action == "remove" then
				local name = rest:match("^(%S+)")
				if not name or not roster[name] then
					return false, "That name is not on the roster."
				end
				roster[name] = nil
				local ok, err = save()
				if not ok then
					return false, "Could not save roster.txt: " .. tostring(err)
				end
				return true, "Removed " .. name .. "."
			end
			return false, "Usage: /roster, /roster add NAME [computer [z]], /roster remove NAME, /roster reload"
		end,
	})
end
