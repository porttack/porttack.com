-- Mob control for a full class.
--   /mobs                 status: spawning on or off, mobs by kind, lag
--   /mobs off | on        turn natural mob spawning off or on (takes effect at once)
--   /mobs near            who has the most mobs around them (within 60 blocks)
-- A lag watcher clears hostile mobs and turns spawning off by itself when the server
-- is struggling and there are hostile mobs to clear, tells staff, and turns spawning back
-- on when it recovers. With no hostile mobs it only says that mobs are not the cause. A teacher
-- who typed /mobs off keeps it off: the watcher only undoes what it did itself.
-- Settings (minetest.conf):
--   classroom_lag_watch = true        false turns the watcher off
--   classroom_lag_high = 0.4          seconds of server lag that counts as struggling
--   classroom_lag_ok = 0.15           seconds of lag that counts as recovered
--   classroom_lag_min_players = 4     the watcher does nothing with fewer players than this online
-- VoxeLibre keeps its mob caps in a table read once at startup, so those are set in
-- minetest.conf (mcl_mob_cap_*) and need a restart. Spawning itself can be switched live.

return function(C)
	local WATCH = core.settings:get_bool("classroom_lag_watch", true)
	local HIGH = tonumber(core.settings:get("classroom_lag_high")) or 0.4
	local OK = tonumber(core.settings:get("classroom_lag_ok")) or 0.15
	local MIN_PLAYERS = tonumber(core.settings:get("classroom_lag_min_players")) or 4
	local NEAR = 60

	local function spawning_setting()
		if core.global_exists("vl_tuning") then
			return vl_tuning.setting("gamerule:doMobSpawning")
		end
	end

	local function spawning_on()
		local s = spawning_setting()
		return s == nil or s.getter() ~= false
	end

	local function set_spawning(on)
		local s = spawning_setting()
		if not s then
			return false
		end
		s.setter(on)
		return true
	end

	local function census()
		local hostile, other = 0, 0
		for _, ent in pairs(core.luaentities) do
			if ent.is_mob and ent.object and ent.object:get_pos() then
				if ent.type == "monster" then
					hostile = hostile + 1
				else
					other = other + 1
				end
			end
		end
		return hostile, other
	end

	local function kill_hostile()
		local n = 0
		for _, ent in pairs(core.luaentities) do
			if ent.is_mob and ent.type == "monster" and ent.object and ent.object:get_pos() then
				ent.object:remove()
				n = n + 1
			end
		end
		return n
	end

	local function tell_staff(msg)
		for _, p in ipairs(core.get_connected_players()) do
			if C.is_staff(p:get_player_name()) then
				core.chat_send_player(p:get_player_name(), core.colorize("#ffdd55", "[mobs] " .. msg))
			end
		end
		core.log("action", "[classroom] mobs: " .. msg)
	end

	local teacher_off = false -- a teacher typed /mobs off
	local watcher_off = false -- the watcher turned spawning off

	core.register_chatcommand("mobs", {
		params = "[on | off | near]",
		description = "Mob spawning: status, on, off, or who has the most mobs near them (staff)",
		privs = { server = true },
		func = function(caller, param)
			local arg = param:match("^%s*(%S*)"):lower()
			if arg == "off" then
				if not set_spawning(false) then
					return false, "This game has no spawning switch."
				end
				teacher_off = true
				return true, "Mob spawning is off. Mobs already out stay: /killmobs removes them. /mobs on turns it back on."
			elseif arg == "on" then
				if not set_spawning(true) then
					return false, "This game has no spawning switch."
				end
				teacher_off, watcher_off = false, false
				return true, "Mob spawning is on."
			elseif arg == "near" then
				local rows = {}
				for _, p in ipairs(core.get_connected_players()) do
					local name = p:get_player_name()
					if not C.is_staff(name) then
						local n, h = 0, 0
						for _, obj in ipairs(core.get_objects_inside_radius(p:get_pos(), NEAR)) do
							local ent = obj:get_luaentity()
							if ent and ent.is_mob then
								n = n + 1
								if ent.type == "monster" then
									h = h + 1
								end
							end
						end
						rows[#rows + 1] = { name = name, n = n, h = h, place = C.region_of(p:get_pos()) or "elsewhere" }
					end
				end
				table.sort(rows, function(a, b) return a.n > b.n end)
				local lines = { "Mobs within " .. NEAR .. " blocks (hostile in brackets):" }
				for i = 1, math.min(#rows, 12) do
					local r = rows[i]
					lines[#lines + 1] = string.format("%s  %d (%d)  %s", r.name, r.n, r.h, r.place)
				end
				if #rows == 0 then
					lines[2] = "No students online."
				end
				return true, table.concat(lines, "\n")
			elseif arg ~= "" then
				return false, "Usage: /mobs [on | off | near]"
			end
			local hostile, other = census()
			local who = teacher_off and " (turned off by a teacher)" or (watcher_off and " (turned off by the lag watcher)" or "")
			return true, string.format("Spawning %s%s. Mobs: %d hostile, %d other. Server lag %.2f s. Watcher %s.",
				spawning_on() and "on" or "OFF", who, hostile, other, core.get_server_max_lag() or 0,
				WATCH and "on" or "off")
		end,
	})

	if not WATCH then
		return
	end

	-- Check the lag every 2 seconds. Struggling for 3 checks in a row (6 seconds) trips
	-- it. Then wait for 15 calm checks (30 seconds) before turning spawning back on.
	local timer, high, calm, cooldown = 0, 0, 0, 0
	core.register_globalstep(function(dtime)
		timer = timer + dtime
		if timer < 2 then
			return
		end
		timer = 0
		if cooldown > 0 then
			cooldown = cooldown - 1
		end
		local lag = core.get_server_max_lag() or 0
		if lag >= HIGH then
			high, calm = high + 1, 0
		elseif lag <= OK then
			calm, high = calm + 1, 0
		else
			high, calm = 0, 0
		end
		if high >= 3 and cooldown == 0 and #core.get_connected_players() >= MIN_PLAYERS then
			local removed = kill_hostile()
			high = 0
			if removed == 0 then
				-- No hostile mobs, so mobs are not the cause. Leave spawning alone, and say
				-- so once in a while instead of every few seconds.
				cooldown = 150 -- 5 minutes
				tell_staff(string.format("The server is lagging (%.1f s), but there are no hostile mobs to remove. Mobs are not the cause.", lag))
			else
				if spawning_on() and not teacher_off and set_spawning(false) then
					watcher_off = true
				end
				cooldown = 30 -- 60 seconds before it acts again
				tell_staff(string.format("The server is lagging (%.1f s). I removed %d hostile mobs%s.", lag, removed,
					watcher_off and " and turned spawning off until it recovers" or ""))
			end
		elseif watcher_off and not teacher_off and calm >= 15 then
			set_spawning(true)
			watcher_off = false
			tell_staff("The server has recovered. Mob spawning is back on.")
		end
	end)
end
