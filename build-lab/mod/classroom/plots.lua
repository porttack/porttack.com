-- Plots: each student can place and dig only inside their own plot. A plot comes
-- from the roster entry (computer number, and the class row z): it is 20 blocks wide
-- around x = computer * 20, and 100 blocks long around z. With the default row
-- z = 50 the plot runs from z = 0 to z = 99. Everything outside a student's own
-- plot is protected from them, including other students' plots, the spawn area and
-- open ground. Staff are never limited.
--
-- Two classes in one world need rows at least 100 apart (for example z = 50 and
-- z = 150), or their plots overlap. Classes in separate worlds can all use z = 50.
-- Settings (in minetest.conf): classroom_plot_width (default 20),
-- classroom_plot_length (default 100), classroom_plot_columns (default 0, one long
-- row; use 6 for a grid), and classroom_plots = false to switch plots off (for a free-build or survival world where students need to dig anywhere).
--
-- A student can let one classmate build in their plot with /invite NAME, and take it
-- back with /uninvite NAME. Invitations are forgotten when the server restarts.

return function(C)
	local WIDTH = tonumber(core.settings:get("classroom_plot_width")) or 20
	local LENGTH = tonumber(core.settings:get("classroom_plot_length")) or 100
	local plots_on = core.settings:get_bool("classroom_plots", true)

	-- How many plots sit side by side before starting a new row. 0 (the default)
	-- puts every computer in one long row along x. With a value like 6, computers
	-- 1 to 6 are the first row, 7 to 12 the next, and so on, which keeps a class of
	-- 30 in a compact block instead of a very long line.
	local COLUMNS = tonumber(core.settings:get("classroom_plot_columns")) or 0

	-- The x and z of the middle of a student's plot.
	-- xoff moves the whole layout east, for a second area that has the same plots (the ocean).
	function C.plot_center(entry, xoff)
		local n = entry.computer
		xoff = xoff or 0
		if COLUMNS > 0 then
			local col = ((n - 1) % COLUMNS) + 1
			local row = math.floor((n - 1) / COLUMNS)
			return col * WIDTH + xoff, entry.z + row * LENGTH
		end
		return n * WIDTH + xoff, entry.z
	end

	-- The plot (a list of one rectangle) for a roster entry. Empty if the student
	-- has no computer number yet.
	local function plots_of(entry, xoff)
		if not entry or not entry.computer then
			return {}
		end
		local cx, cz = C.plot_center(entry, xoff)
		local x1 = cx - math.floor(WIDTH / 2)
		local z1 = cz - math.floor(LENGTH / 2)
		return { { x1 = x1, x2 = x1 + WIDTH - 1, z1 = z1, z2 = z1 + LENGTH - 1 } }
	end

	local function inside_any(pos, plots)
		for _, r in ipairs(plots) do
			if pos.x >= r.x1 and pos.x <= r.x2 and pos.z >= r.z1 and pos.z <= r.z2 then
				return true
			end
		end
		return false
	end

	C.plots_of = plots_of
	C.plot_width = WIDTH
	C.plot_length = LENGTH
	C.plot_columns = COLUMNS

	local invited = {} -- guest name -> { owner name = true }

	-- True if the player may place or dig at pos, judged by plots alone.
	function C.plot_allows(pos, name, xoff)
		if not plots_on or not C.roster_active() then
			return true -- plots switched off, or no roster, so no plots
		end
		if C.is_staff(name) then
			return true
		end
		if inside_any(pos, plots_of(C.roster_get(name), xoff)) then
			return true
		end
		for owner in pairs(invited[name] or {}) do
			if inside_any(pos, plots_of(C.roster_get(owner), xoff)) then
				return true
			end
		end
		return false
	end

	-- True if the player may place or dig at pos. In a hub world, the area the
	-- position is in decides (see areas.lua). Otherwise it is the plots.
	function C.can_build(pos, name)
		if C.hub_mode then
			return C.region_can_build(pos, name)
		end
		return C.plot_allows(pos, name)
	end

	local last_warned = {}
	core.register_on_protection_violation(function(pos, name)
		local now = core.get_us_time()
		if last_warned[name] and now - last_warned[name] < 3000000 then
			return
		end
		last_warned[name] = now
		core.chat_send_player(name, core.colorize("#ffdd55",
			"That is not your spot. You can build only in your own plot, or one you were invited to."))
	end)
	core.register_on_leaveplayer(function(player)
		last_warned[player:get_player_name()] = nil
	end)

	core.register_chatcommand("invite", {
		params = "<name>",
		description = "Let a classmate build in your plot",
		func = function(owner, param)
			local guest = param:match("^%s*(%S+)")
			if not guest then
				return false, "Usage: /invite NAME"
			end
			if guest == owner then
				return false, "That is you."
			end
			if not C.roster_get(guest) then
				return false, guest .. " is not on the class list. Check the spelling and capital letters."
			end
			invited[guest] = invited[guest] or {}
			invited[guest][owner] = true
			core.chat_send_player(guest, owner .. " invited you to build in their plot.")
			return true, guest .. " can now build in your plot. /uninvite " .. guest .. " to undo."
		end,
	})

	core.register_chatcommand("uninvite", {
		params = "<name>",
		description = "Take back an invitation",
		func = function(owner, param)
			local guest = param:match("^%s*(%S+)")
			if not guest then
				return false, "Usage: /uninvite NAME"
			end
			if invited[guest] then
				invited[guest][owner] = nil
			end
			return true, guest .. " can no longer build in your plot."
		end,
	})

	core.register_chatcommand("clearinvites", {
		description = "Forget every invitation",
		privs = { server = true },
		func = function()
			invited = {}
			return true, "All invitations cleared."
		end,
	})
end
