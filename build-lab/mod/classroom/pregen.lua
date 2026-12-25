-- /pregen: make the map in survival and pvp ahead of time, so students never wait on the
-- server to build ground as they walk.
--   /pregen survival [class]    one class's survival world
--   /pregen pvp [class]         one class's pvp world
--   /pregen all                 survival and pvp for every class on the roster
--   /pregen status              what it is doing now
--   /pregen stop                stop after the strip it is working on
-- It covers the play radius (classroom_play_radius, default 300) plus 120 blocks, because
-- the server sends and makes map a little beyond where a student stands. Ground that
-- already exists is not touched. It works in strips so memory stays small, and it is
-- slow: run it when students are not on, or the game will lag. Nothing is saved
-- between restarts; run it again and it picks up where the map ends.

return function(C)
	if not C.area_boxes or not C.PLAY_RADIUS then
		return
	end
	local PAD = 120
	local STRIP = 80
	local Y1, Y2 = -64, 176

	local queue = {} -- { area, class }
	local job -- the one running: { area, class, strips, done, started }
	local stopping = false

	local function tell(msg)
		core.log("action", "[classroom] pregen: " .. msg)
		for _, p in ipairs(core.get_connected_players()) do
			if C.is_staff(p:get_player_name()) then
				core.chat_send_player(p:get_player_name(), core.colorize("#9fd8ff", "[pregen] " .. msg))
			end
		end
	end

	local function describe(j)
		return string.format("%s class %d", j.area, j.class)
	end

	local next_job
	local function run_strip()
		if stopping then
			tell("stopped at " .. describe(job) .. ", strip " .. job.done .. " of " .. #job.strips)
			job, queue, stopping = nil, {}, false
			return
		end
		local strip = job.strips[job.done + 1]
		if not strip then
			tell(string.format("finished %s in %d minutes", describe(job), math.floor((os.time() - job.started) / 60 + 0.5)))
			return next_job()
		end
		local t0 = os.time()
		core.emerge_area(strip.p1, strip.p2, function(_, _, remaining)
			if remaining > 0 then
				return
			end
			job.done = job.done + 1
			core.log("action", string.format("[classroom] pregen: %s strip %d of %d (%d s)",
				describe(job), job.done, #job.strips, os.time() - t0))
			core.after(0.2, run_strip)
		end)
	end

	next_job = function()
		local nxt = table.remove(queue, 1)
		if not nxt then
			job = nil
			tell("all done")
			return
		end
		local cx, cz = C.play_centre(nxt.area, nxt.class)
		local r = C.PLAY_RADIUS + PAD
		local strips = {}
		for x = cx - r, cx + r, STRIP do
			strips[#strips + 1] = {
				p1 = { x = x, y = Y1, z = cz - r },
				p2 = { x = math.min(x + STRIP - 1, cx + r), y = Y2, z = cz + r },
			}
		end
		job = { area = nxt.area, class = nxt.class, strips = strips, done = 0, started = os.time() }
		tell(string.format("starting %s: %d strips, %d x %d blocks", describe(job), #strips, 2 * r, 2 * r))
		run_strip()
	end

	-- Queue survival and pvp for every class that has a student on the roster (and class 0).
	function C.pregen_queue_all()
		local added = {}
		local used = { [0] = true } -- class 0 is always there: staff and anyone with no class
		for _, name in ipairs(C.roster_names and C.roster_names() or {}) do
			used[C.class_of(name)] = true
		end
		for class = 0, C.max_class do
			if used[class] then
				for _, area in ipairs({ "survival", "pvp" }) do
					queue[#queue + 1] = { area = area, class = class }
					added[#added + 1] = area .. " " .. class
				end
			end
		end
		if not job then
			next_job()
		end
		return added
	end

	core.register_chatcommand("pregen", {
		params = "survival [class] | pvp [class] | all | status | stop",
		description = "Make the survival and pvp map ahead of time (staff; slow, run it with no students on)",
		privs = { server = true },
		func = function(caller, param)
			local word, num = param:match("^%s*(%S*)%s*(%S*)")
			word = word:lower()
			if word == "status" or word == "" then
				if not job then
					return true, "Not running. /pregen survival 0, /pregen pvp 0 or /pregen all."
				end
				return true, string.format("Working on %s: strip %d of %d, %d minutes so far. %d more queued.",
					describe(job), job.done, #job.strips, math.floor((os.time() - job.started) / 60), #queue)
			elseif word == "stop" then
				if not job then
					return true, "Nothing is running."
				end
				stopping = true
				return true, "Stopping after the strip it is working on."
			end
			local was_idle = not job
			local added = {}
			if word == "all" then
				for _, a in ipairs(C.pregen_queue_all()) do
					added[#added + 1] = a
				end
			elseif word == "survival" or word == "pvp" then
				local class = tonumber(num) or 0
				if class < 0 or class > 10 or class ~= math.floor(class) then
					return false, "The class is a number from 0 to 10."
				end
				queue[#queue + 1] = { area = word, class = class }
				added[#added + 1] = word .. " " .. class
			else
				return false, "Usage: /pregen survival [class] | pvp [class] | all | status | stop"
			end
			core.log("action", "[classroom] " .. caller .. " queued pregen: " .. table.concat(added, ", "))
			local started = was_idle
			if not job then
				next_job()
			end
			return true, "Queued " .. table.concat(added, ", ") .. (started and ". Started." or ". It will run after the current job.")
				.. " /pregen status shows progress. Expect it to lag the server."
		end,
	})

	-- classroom_pregen_on_start = true starts /pregen all about 20 seconds after the server
	-- starts, for a run with no console. Take the line out of minetest.conf afterward.
	if core.settings:get_bool("classroom_pregen_on_start", false) then
		core.after(20, function()
			local added = C.pregen_queue_all()
			core.log("action", "[classroom] pregen on start: " .. table.concat(added, ", "))
		end)
	end
end
