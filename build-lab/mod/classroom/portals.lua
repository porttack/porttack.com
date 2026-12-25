-- Portals: the hub platform, four portals, the museum, and the walking-through
-- logic. Only used in a hub world (classroom_hub = true, see areas.lua).
--
-- The hub is a round stone platform in the sky with an invisible wall round it. Five
-- portals, built as upright rings with chevrons and a glowing disc, stand on an arc
-- in front of the spawn point: creative, ocean, survival, survival with PvP, and
-- the museum. A text label for each is shown on the screen of anyone standing in the hub
-- (it is a waypoint, so it needs no name tags and shows through walls).
--
-- Where a portal puts you is always solid ground, never the sky:
--   creative   your own plot if you are on the roster with a computer number,
--              otherwise the middle of the creative area. The creative area is a
--              flat grass floor in the sky, so every plot is level and dry.
--   survival   a spot on land, away from the sea and beaches, preferably hilly
--   pvp        the same, in the PvP area
--   ocean      the same, on the sea floor under 24 blocks of water
--   museum     the entrance plaza of the museum, a platform in the sky
--
-- The museum is a gallery of good builds, copied in by staff and looked at by
-- students. Students are in creative mode there, so they can fly and look, but they
-- cannot build. Staff copy a student's plot in with /museum add.
--
--   /hub build               rebuild the hub (staff). It is built by itself the first time.
--   /area NAME               staff only: go to creative, ocean, survival, pvp or museum
--   /museum add NAME [title] staff: copy a student's plot into the next museum slot
--   /museum list             staff: what is in the museum
--   /museum go [N]           staff: go to the plaza, or to exhibit N
--   /museum remove N         staff: clear exhibit N

return function(C)
	if not C.hub_mode then
		return
	end

	local storage = core.get_mod_storage()
	local Y = C.hub_y
	local CY = C.creative_y
	local HUB_VERSION = Y .. "-v6-" .. CY

	local portal_defs = {
		creative = { color = "#33aaff", label = "CREATIVE (your own plot)" },
		survival = { color = "#33cc55", label = "SURVIVAL" },
		pvp = { color = "#ff3344", label = "SURVIVAL + PVP (fighting allowed)" },
		museum = { color = "#ffcc33", label = "MUSEUM (look only)" },
		ocean = { color = "#00b7c3", label = "OCEAN (build under water)" },
		hub = { color = "#ffffff", label = "BACK TO THE HUB" },
	}
	-- Other names that mean the same place. The canonical keys above are what the rest of
	-- the mod, the saved plots and the inventories use, so they never change.
	local aliases = {
		creative = { "build", "builder", "plots", "plot", "create", "designer" },
		survival = { "survive", "adventure", "wild", "wilderness", "explore" },
		pvp = { "fight", "arena", "battle", "combat", "versus" },
		museum = { "gallery", "exhibit", "exhibits", "showcase", "display" },
		ocean = { "sea", "underwater", "reef", "deep", "water", "marine", "rov" },
	}
	local alias_of = {}
	for key, list in pairs(aliases) do
		alias_of[key] = key
		for _, a in ipairs(list) do
			alias_of[a] = key
		end
	end
	function C.resolve_area(word)
		word = (word or ""):lower():gsub("^the%s+", ""):gsub("%s+area$", "")
		return alias_of[word]
	end

	-- Which places are closed. Saved with the world, so it survives a restart.
	local closed = core.deserialize(storage:get_string("closed") or "") or {}
	function C.area_open(key)
		return not closed[key]
	end
	-- Students kept out of particular places: bans[student] = { ocean = true, ... }
	local bans = core.deserialize(storage:get_string("bans") or "") or {}
	local function save_bans()
		storage:set_string("bans", core.serialize(bans))
	end
	-- Why a student may not be in a place, or nil if they may.
	function C.area_block(name, key)
		if C.is_staff(name) or key == "hub" then
			return nil
		end
		if closed[key] then
			return "The " .. key .. " area is closed right now."
		end
		if bans[name] and bans[name][key] then
			return "You are not allowed in the " .. key .. " area right now. Ask your teacher."
		end
		return nil
	end
	local labels_version = 0
	local function set_open(key, open)
		closed[key] = (not open) or nil
		storage:set_string("closed", core.serialize(closed))
		labels_version = labels_version + 1
	end
	local function label_text(key)
		local t = portal_defs[key].label
		if closed[key] then
			t = t .. " - CLOSED"
		end
		return t
	end

	-- The five gates stand on an arc in front of the spawn point, like a semicircle. Each
	-- is an upright ring with chevrons and a glowing disc. Rings can only be built in a
	-- flat plane along a block axis, so the two at the ends face sideways ("zy") and the
	-- three in the middle face the spawn ("xy").
	local GATE_RADIUS = 24
	local GATE_CENTRE_Y = Y + 4 -- the middle of the ring; its lowest point sinks into the floor
	local gates = {
		{ key = "creative", angle = -72 },
		{ key = "ocean", angle = -36 },
		{ key = "survival", angle = 0 },
		{ key = "pvp", angle = 36 },
		{ key = "museum", angle = 72 },
	}
	local gate_pos = {} -- key -> { x, y, z, plane }
	C.gate_pos = gate_pos
	for _, g in ipairs(gates) do
		local a = math.rad(g.angle)
		gate_pos[g.key] = {
			x = math.floor(GATE_RADIUS * math.sin(a) + 0.5),
			y = GATE_CENTRE_Y,
			z = math.floor(GATE_RADIUS * math.cos(a) + 0.5),
			plane = math.abs(g.angle) >= 60 and "zy" or "xy",
		}
	end

	-- The museum.
	local MY = 250 -- height of the museum floor
	local MX0, MZ0 = 12000, 0 -- corner of exhibit 1
	local SLOT, STRIDE, SLOT_COLS, SLOT_ROWS = 100, 130, 6, 6
	local PLAZA = { x = 11950, z = 350 } -- the entrance plaza
	local MAX_HEIGHT = 120

	for key, def in pairs(portal_defs) do
		core.register_node("classroom:portal_" .. key, {
			description = def.label .. " portal",
			drawtype = "glasslike",
			tiles = { "[fill:16x16:" .. def.color .. "^[opacity:150" },
			use_texture_alpha = "blend",
			paramtype = "light",
			sunlight_propagates = true,
			light_source = 11,
			walkable = false,
			pointable = true,
			diggable = true,
			buildable_to = false,
			drop = "",
			groups = { not_in_creative_inventory = 1, creative_breakable = 1 },
		})
	end

	-- A small floating marker with a name, used for the labels over exhibits.
	core.register_entity("classroom:label", {
		initial_properties = {
			visual = "sprite",
			textures = { "[fill:2x2:#ffffff" },
			visual_size = { x = 0.2, y = 0.2 },
			physical = false,
			pointable = false,
			static_save = false,
		},
	})

	-----------------------------------------------------------------------------
	-- Finding solid ground.

	local function air_or_ignore(name)
		return name == "air" or name == "ignore"
	end

	-- The y of the highest solid node at x, z (ignoring leaves, plants and water),
	-- or nil and "water" if the top is water, or nil if the map isn't loaded there.
	function C.surface_at(x, z)
		for y = 320, -30, -1 do
			local n = core.get_node_or_nil({ x = x, y = y, z = z })
			if not n then
				return nil
			end
			if not air_or_ignore(n.name) then
				local def = core.registered_nodes[n.name]
				if def then
					if def.liquidtype and def.liquidtype ~= "none" then
						return nil, "water"
					end
					if def.walkable and (def.groups.leaves or 0) == 0 then
						return y
					end
				end
			end
		end
		return nil
	end

	local avoid = { "ocean", "beach", "river", "swamp", "mangrove", "deep" }
	local function biome_name(pos)
		if not core.get_biome_data then
			return nil
		end
		local d = core.get_biome_data(pos)
		if not d then
			return nil
		end
		return (core.get_biome_name(d.biome) or ""):lower()
	end
	local function biome_ok(pos)
		local name = biome_name(pos)
		if not name then
			return true, nil
		end
		for _, b in ipairs(avoid) do
			if name:find(b, 1, true) then
				return false, name
			end
		end
		return true, name
	end

	-- The middle of an area. Survival and pvp are one copy per class, so for those the
	-- middle is the middle of that class's copy.
	local function area_centre(name, class)
		local b = C.area_boxes[name]
		local cx, cz = math.floor((b.x1 + b.x2) / 2), math.floor((b.z1 + b.z2) / 2)
		if name == "survival" or name == "pvp" then
			cz = C.class_z(class)
		end
		return cx, cz, math.floor((b.x2 - b.x1) / 2)
	end

	-- Find a good place to start in survival: land that is not sea or beach, and
	-- high enough to have some shape. It tries up to 14 random spots and keeps the best.
	local function find_ground(area, class, callback, attempt, best)
		attempt = attempt or 1
		local cx, cz, half = area_centre(area, class)
		local spread = math.min(half - 30, 800)
		if (area == "survival" or area == "pvp") and C.PLAY_RADIUS > 0 then
			spread = math.min(spread, C.PLAY_RADIUS - 40) -- land well inside the edge
		end
		local x = cx + math.random(-spread, spread)
		local z = cz + math.random(-spread, spread)
		core.emerge_area({ x = x - 10, y = -40, z = z - 10 }, { x = x + 10, y = 330, z = z + 10 },
			function(_, _, remaining)
				if remaining > 0 then
					return
				end
				local y = C.surface_at(x, z)
				if y and y >= 5 then
					local pos = { x = x, y = y + 1, z = z }
					local ok, name = biome_ok({ x = x, y = y, z = z })
					if ok and y >= 8 then
						return callback(pos, name)
					end
					local score = (ok and 2 or 0) + math.min(y, 60) / 60
					if not best or score > best.score then
						best = { pos = pos, score = score, name = name }
					end
				end
				if attempt < 14 then
					find_ground(area, class, callback, attempt + 1, best)
				else
					callback(best and best.pos, best and best.name)
				end
			end)
	end

	-----------------------------------------------------------------------------
	-- Labels: text on the screen of anyone in the hub or the museum.

	local registry -- museum slots, loaded below
	local shown = {} -- player name -> { kind = "hub", version = n, ids = {...} }

	local function clear_labels(player)
		local st = shown[player:get_player_name()]
		if st then
			for _, id in ipairs(st.ids) do
				player:hud_remove(id)
			end
			shown[player:get_player_name()] = nil
		end
	end

	local function waypoint(player, text, pos, color)
		return player:hud_add({
			hud_elem_type = "waypoint",
			name = text,
			text = "m",
			number = color or 0xFFFFFF,
			precision = 0,
			world_pos = pos,
		})
	end

	local function show_labels(player, kind)
		local name = player:get_player_name()
		local st = shown[name]
		if st and st.kind == kind and st.version == labels_version then
			return
		end
		clear_labels(player)
		local ids = {}
		if kind == "hub" then
			for key, g in pairs(gate_pos) do
				ids[#ids + 1] = waypoint(player, label_text(key),
					{ x = g.x, y = g.y + 7, z = g.z }, closed[key] and 0xFF8888 or 0xFFFFFF)
			end
		elseif kind == "museum" then
			ids[#ids + 1] = waypoint(player, portal_defs.hub.label,
				{ x = PLAZA.x, y = MY + 11, z = PLAZA.z + 30 }, 0xFFFFFF)
			for k, slot in pairs(registry.slots) do
				local col, row = (k - 1) % SLOT_COLS, math.floor((k - 1) / SLOT_COLS)
				ids[#ids + 1] = waypoint(player, slot.owner .. ": " .. slot.title,
					{ x = MX0 + col * STRIDE + SLOT / 2, y = MY + 12, z = MZ0 + row * STRIDE + 4 }, 0xFFFFAA)
			end
		end
		shown[name] = { kind = kind, version = labels_version, ids = ids }
	end

	-- for tests: what labels a player has on screen
	function C.label_state(name)
		return shown[name]
	end

	local label_timer = 0
	core.register_globalstep(function(dt)
		label_timer = label_timer + dt
		if label_timer < 1 then
			return
		end
		label_timer = 0
		for _, player in ipairs(core.get_connected_players()) do
			local r = C.region_of(player:get_pos())
			local why = r and C.area_block(player:get_player_name(), r)
			if why then
				C.go_home(player, why)
				r = "hub"
			end
			if r == "hub" or r == "museum" then
				show_labels(player, r)
			else
				clear_labels(player)
			end
		end
	end)
	core.register_on_leaveplayer(function(player)
		shown[player:get_player_name()] = nil
	end)

	-----------------------------------------------------------------------------
	-- The museum registry: which exhibit holds what.

	local function load_registry()
		local data = core.deserialize(storage:get_string("museum") or "")
		registry = data or { slots = {} }
		registry.slots = registry.slots or {}
	end
	local function save_registry()
		storage:set_string("museum", core.serialize(registry))
		labels_version = labels_version + 1
	end
	load_registry()

	local function slot_origin(k)
		local col, row = (k - 1) % SLOT_COLS, math.floor((k - 1) / SLOT_COLS)
		return MX0 + col * STRIDE, MZ0 + row * STRIDE
	end
	local function next_free_slot()
		for k = 1, SLOT_COLS * SLOT_ROWS do
			if not registry.slots[k] then
				return k
			end
		end
	end

	-- A small marker with the exhibit's name above its entrance.
	local function ensure_exhibit_markers()
		for k, slot in pairs(registry.slots) do
			local ox, oz = slot_origin(k)
			local pos = { x = ox + SLOT / 2, y = MY + 4, z = oz + 2 }
			local have = false
			for _, obj in ipairs(core.get_objects_inside_radius(pos, 1.5)) do
				local ent = obj:get_luaentity()
				if ent and ent.name == "classroom:label" then
					have = true
				end
			end
			if not have then
				local obj = core.add_entity(pos, "classroom:label")
				if obj then
					obj:set_nametag_attributes({ text = slot.owner .. ": " .. slot.title, color = "#ffffaa" })
				end
			end
		end
	end

	-----------------------------------------------------------------------------
	-- Building the hub and the museum floor.

	local function node(name, fallback)
		return core.registered_nodes[name] and name or fallback
	end

	-- The cells of one gate: a ring two blocks thick, nine chevrons round it, and a disc
	-- across the middle. Cells at or below the floor are left out.
	local function gate_cells(g, floor_y)
		floor_y = floor_y or Y
		local ring, chevrons, disc = {}, {}, {}
		local rin, rout = 3.6, 5.6
		local step = 2 * math.pi / 9
		for u = -6, 6 do
			for v = -6, 6 do
				local y = g.y + v
				if y > floor_y then
					local r = math.sqrt(u * u + v * v)
					local ang = math.atan2(v, u)
					local k = math.floor((ang - math.pi / 2) / step + 0.5)
					local off = math.abs(ang - math.pi / 2 - k * step)
					local is_chevron = r >= rin + 0.3 and r <= rout - 0.3 and off < 0.17
					for layer = 0, 1 do
						local pos
						if g.plane == "xy" then
							pos = { x = g.x + u, y = y, z = g.z + layer }
						else
							pos = { x = g.x + layer, y = y, z = g.z + u }
						end
						if r < rin then
							disc[#disc + 1] = pos
						elseif r <= rout then
							if is_chevron then
								chevrons[#chevrons + 1] = pos
							else
								ring[#ring + 1] = pos
							end
						end
					end
				end
			end
		end
		return ring, chevrons, disc
	end

	-- The museum floor and plaza. The floor is one layer, laid with a VoxelManip.
	local function build_museum(callback)
		local floor_id = core.get_content_id(node("mcl_core:stone_smooth", node("mcl_core:stone", "air")))
		local plaza_id = core.get_content_id(node("mcl_core:stonebrick", "mcl_core:stone"))
		local b = C.area_boxes.museum
		local p1 = { x = b.x1 + 8, y = MY - 1, z = b.z1 + 8 }
		local p2 = { x = b.x2 - 8, y = MY + 40, z = b.z2 - 8 }
		core.emerge_area(p1, p2, function(_, _, remaining)
			if remaining > 0 then
				return
			end
			local vm = VoxelManip()
			local emin, emax = vm:read_from_map({ x = p1.x, y = MY, z = p1.z }, { x = p2.x, y = MY + 1, z = p2.z })
			local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
			local data = vm:get_data()
			for z = p1.z, p2.z do
				for x = p1.x, p2.x do
					local plaza = x >= PLAZA.x - 40 and x <= PLAZA.x + 40 and z >= PLAZA.z - 40 and z <= PLAZA.z + 40
					data[area:index(x, MY, z)] = plaza and plaza_id or floor_id
				end
			end
			vm:set_data(data)
			vm:write_to_map(true)
			-- the return gate, at the back of the plaza
			local ring, chevrons, disc = gate_cells({ x = PLAZA.x, y = MY + 4, z = PLAZA.z + 30, plane = "xy" }, MY)
			core.bulk_set_node(ring, { name = node("mcl_core:ironblock", node("mcl_core:stone_smooth", "mcl_core:stone")) })
			core.bulk_set_node(chevrons, { name = node("mcl_nether:glowstone", node("mcl_core:goldblock", "mcl_core:stone")) })
			core.bulk_set_node(disc, { name = "classroom:portal_hub" })
			core.log("action", "[classroom] museum floor built at y " .. MY)
			if callback then
				callback()
			end
		end)
	end

	-- The creative area: a flat grass floor, so every plot is level and dry. Natural
	-- terrain can be sea, mountain or slope, which is no place to build.
	local function build_creative_floor(callback, zfrom)
		local grass = core.get_content_id(node("mcl_core:dirt_with_grass", "mcl_core:stone"))
		local dirt = core.get_content_id(node("mcl_core:dirt", "mcl_core:stone"))
		local stone = core.get_content_id(node("mcl_core:stone", "mcl_core:stone"))
		local b = C.area_boxes.creative
		zfrom = zfrom or b.z1 -- to add rows to an area that already has some, start after them
		local p1 = { x = b.x1, y = CY - 3, z = zfrom }
		local p2 = { x = b.x2, y = CY + 2, z = b.z2 }
		core.emerge_area(p1, p2, function(_, _, remaining)
			if remaining > 0 then
				return
			end
			local vm = VoxelManip()
			local emin, emax = vm:read_from_map(p1, p2)
			local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
			local data = vm:get_data()
			for z = zfrom, b.z2 do
				for x = b.x1, b.x2 do
					data[area:index(x, CY, z)] = grass
					data[area:index(x, CY - 1, z)] = dirt
					data[area:index(x, CY - 2, z)] = dirt
					data[area:index(x, CY - 3, z)] = stone
				end
			end
			vm:set_data(data)
			vm:write_to_map(true)
			core.log("action", "[classroom] creative floor built at y " .. CY)
			if callback then
				callback()
			end
		end)
	end

	-- Plot edges in the creative area. Each plot's border is laid in the floor layer
	-- (stone brick, with glowstone corners), so a student can see where their plot ends
	-- before the game refuses a block. Only the floor layer changes: nothing built on
	-- top of it is touched, so this is safe to run over a floor students are using.
	local function mark_creative_plots(callback)
		local brick = core.get_content_id(node("mcl_core:stonebrick", "mcl_core:stone"))
		local glow = core.get_content_id(node("mcl_nether:glowstone", node("mcl_core:goldblock", "mcl_core:stonebrick")))
		local b = C.area_boxes.creative
		local z0 = tonumber(core.settings:get("classroom_default_z")) or 50
		local max_n = tonumber(core.settings:get("classroom_max_computer")) or 36
		local n = 1
		local function one_batch()
			local stop = math.min(n + 9, max_n)
			while n <= stop do
				local r = C.plots_of({ computer = n, z = z0 })[1]
				if r and r.x1 >= b.x1 and r.x2 <= b.x2 and r.z1 >= b.z1 and r.z2 <= b.z2 then
					local vm = VoxelManip()
					local emin, emax = vm:read_from_map({ x = r.x1, y = CY, z = r.z1 }, { x = r.x2, y = CY, z = r.z2 })
					local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
					local data = vm:get_data()
					for z = r.z1, r.z2 do
						for x = r.x1, r.x2 do
							local on_x = x == r.x1 or x == r.x2
							local on_z = z == r.z1 or z == r.z2
							if on_x or on_z then
								data[area:index(x, CY, z)] = (on_x and on_z) and glow or brick
							end
						end
					end
					vm:set_data(data)
					vm:write_to_map(false)
				end
				n = n + 1
			end
			if n <= max_n then
				core.after(0.2, one_batch)
			else
				core.log("action", "[classroom] creative plot edges marked for " .. max_n .. " computers")
				if callback then
					callback()
				end
			end
		end
		one_batch()
	end

	-- Build the hub: a round platform with an invisible wall and the five gates. Done with
	-- a VoxelManip, which also clears any earlier layout. Returns true and a message.
	function C.build_hub()
		local floor_id = core.get_content_id(node("mcl_core:stonebrick", "mcl_core:stone"))
		local ring_id = core.get_content_id(node("mcl_core:ironblock", node("mcl_core:stone_smooth", "mcl_core:stone")))
		local chevron_id = core.get_content_id(node("mcl_nether:glowstone", node("mcl_core:goldblock", "mcl_core:stone")))
		local wall_id = core.get_content_id(node("mcl_core:barrier", "air"))
		local air = core.get_content_id("air")
		local p1 = { x = -54, y = Y - 2, z = -54 }
		local p2 = { x = 54, y = Y + 70, z = 54 }
		core.emerge_area(p1, p2, function(_, _, remaining)
			if remaining > 0 then
				return
			end
			local vm = VoxelManip()
			local emin, emax = vm:read_from_map(p1, p2)
			local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
			local data = vm:get_data()
			local R_FLOOR, R_WALL = 34, 36
			-- clear everything an earlier hub left, then lay the round floor and wall
			for z = -52, 52 do
				for x = -52, 52 do
					local r = math.sqrt(x * x + z * z)
					for y = Y, Y + 60 do
						local c = air
						if y == Y and r <= R_FLOOR then
							c = floor_id
						elseif y > Y and r > R_FLOOR + 0.5 and r <= R_WALL then
							c = wall_id
						end
						data[area:index(x, y, z)] = c
					end
				end
			end
			for _, g in ipairs(gates) do
				local ring, chevrons, disc = gate_cells(gate_pos[g.key])
				local portal_id = core.get_content_id("classroom:portal_" .. g.key)
				for _, pos in ipairs(ring) do
					data[area:index(pos.x, pos.y, pos.z)] = ring_id
				end
				for _, pos in ipairs(chevrons) do
					data[area:index(pos.x, pos.y, pos.z)] = chevron_id
				end
				for _, pos in ipairs(disc) do
					data[area:index(pos.x, pos.y, pos.z)] = portal_id
				end
			end
			vm:set_data(data)
			vm:write_to_map(true)
			storage:set_string("hub_built", HUB_VERSION)
			core.log("action", "[classroom] hub built at y " .. Y .. " (round platform, five gates)")
			C.ensure_areas()
		end)
		return true, "Rebuilding the hub platform and gates. The museum, creative and ocean floors are only built if they are missing."
	end

	-- The floors of the museum, the creative area and the ocean hold students' work, so
	-- each is built once and then left alone. A version number per floor says whether it
	-- has been built. /hub rebuild NAME clears it and builds it again (erasing what is there).
	local AREA_VERSION = { museum = "1", creative = "1", ocean = "2" }
	function C.ensure_areas()
		-- creative and ocean grow in z when classroom_max_computer is raised. The rows
		-- already built are kept, so students' work stays: only the new rows are built.
		-- The first world had room for 36 computers and ended at z 610.
		local LEGACY_Z2 = 610
		local function step(name, build, nxt)
			local box = (name == "creative" or name == "ocean") and C.area_boxes[name]
			local have = tonumber(storage:get_string(name .. "_z2")) or LEGACY_Z2
			if storage:get_string(name .. "_built") == AREA_VERSION[name] then
				if not box or have >= box.z2 then
					return nxt()
				end
				core.log("action", string.format("[classroom] extending the %s floor from z %d to z %d", name, have, box.z2))
				-- the ocean's old far wall is rebuilt too, so start two rows early
				return build(function()
					storage:set_string(name .. "_z2", tostring(box.z2))
					nxt()
				end, name == "ocean" and (have - 1) or (have + 1))
			end
			build(function()
				storage:set_string(name .. "_built", AREA_VERSION[name])
				if box then
					storage:set_string(name .. "_z2", tostring(box.z2))
				end
				nxt()
			end)
		end
		step("museum", build_museum, function()
			step("creative", build_creative_floor, function()
				local function then_ocean()
					step("ocean", C.build_ocean, function()
						core.log("action", "[classroom] all areas are built")
					end)
				end
				-- edges are marked once per floor size (and again after a rebuild or extension)
				local key = "creative_marks"
				local want = C.area_boxes.creative.z2 .. "-" .. (core.settings:get("classroom_max_computer") or "")
				if storage:get_string(key) == want then
					return then_ocean()
				end
				mark_creative_plots(function()
					storage:set_string(key, want)
					then_ocean()
				end)
			end)
		end)
	end

	function C.rebuild_area(name)
		if not AREA_VERSION[name] then
			return false, "Usage: /hub rebuild museum, creative or ocean"
		end
		storage:set_string(name .. "_built", "")
		storage:set_string("creative_marks", "")
		if name == "museum" then
			registry.slots = {}
			save_registry()
		end
		C.ensure_areas()
		return true, "Rebuilding the " .. name .. " floor. Everything built there is erased. Give it a minute or two."
	end

	core.register_on_mods_loaded(function()
		core.after(4, function()
			-- A world built before floors were tracked separately already has its museum
			-- and creative floor. Mark them built so they are not erased.
			if storage:get_string("areas_migrated") == "" then
				if storage:get_string("hub_built") ~= "" then
					storage:set_string("museum_built", AREA_VERSION.museum)
					storage:set_string("creative_built", AREA_VERSION.creative)
				end
				storage:set_string("areas_migrated", "1")
			end
			if storage:get_string("hub_built") ~= HUB_VERSION then
				C.build_hub() -- ends by making sure the other areas are built
			else
				C.ensure_areas()
			end
		end)
	end)

	core.register_on_joinplayer(function(player)
		core.after(2, function()
			if core.get_player_by_name(player:get_player_name()) then
				ensure_exhibit_markers()
			end
		end)
	end)

	-----------------------------------------------------------------------------
	-- Copying a student's plot into the museum.

	-- Copy the plot of a roster student into a museum slot. Calls back with a message.
	function C.museum_copy(name, title, callback)
		local entry = C.roster_get(name)
		local plots = entry and C.plots_of(entry) or {}
		if #plots == 0 then
			return callback(false, name .. " has no plot (no computer number on the roster).")
		end
		local k = next_free_slot()
		if not k then
			return callback(false, "The museum is full. /museum remove N to make room.")
		end
		local r = plots[1]
		local sp1 = { x = r.x1, y = -20, z = r.z1 }
		local sp2 = { x = r.x2, y = 300, z = r.z2 }
		core.emerge_area(sp1, sp2, function(_, _, remaining)
			if remaining > 0 then
				return
			end
			local vm = VoxelManip()
			local emin, emax = vm:read_from_map(sp1, sp2)
			local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
			local data = vm:get_data()
			local p2d = vm:get_param2_data()
			local air = core.get_content_id("air")
			local ignore = core.CONTENT_IGNORE
			-- the lowest and highest top of any column: the exhibit is cut between them
			local low, high = math.huge, -math.huge
			for z = r.z1, r.z2 do
				for x = r.x1, r.x2 do
					for y = sp2.y, sp1.y, -1 do
						local c = data[area:index(x, y, z)]
						if c ~= air and c ~= ignore then
							low = math.min(low, y)
							high = math.max(high, y)
							break
						end
					end
				end
			end
			if low == math.huge then
				return callback(false, "Nothing is built in " .. name .. "'s plot.")
			end
			local top = math.min(high, low + MAX_HEIGHT - 1)
			local ox, oz = slot_origin(k)
			local dy = MY - low -- the lowest surface lines up with the museum floor
			local dp1 = { x = ox, y = MY, z = oz }
			local dp2 = { x = ox + SLOT - 1, y = MY + (top - low) + 1, z = oz + SLOT - 1 }
			core.emerge_area(dp1, dp2, function(_, _, remaining2)
				if remaining2 > 0 then
					return
				end
				local dvm = VoxelManip()
				local dmin, dmax = dvm:read_from_map(dp1, { x = dp2.x, y = MY + MAX_HEIGHT, z = dp2.z })
				local darea = VoxelArea:new({ MinEdge = dmin, MaxEdge = dmax })
				local ddata = dvm:get_data()
				local dparam = dvm:get_param2_data()
				-- clear what the last exhibit here left behind, then copy
				for z = dp1.z, dp2.z do
					for y = MY, MY + MAX_HEIGHT do
						for x = dp1.x, dp2.x do
							ddata[darea:index(x, y, z)] = air
						end
					end
				end
				local copied = 0
				for z = r.z1, r.z2 do
					for y = low, top do
						for x = r.x1, r.x2 do
							local si = area:index(x, y, z)
							local c = data[si]
							if c ~= ignore then
								local di = darea:index(ox + (x - r.x1), y + dy, oz + (z - r.z1))
								ddata[di] = c
								dparam[di] = p2d[si]
								if c ~= air then
									copied = copied + 1
								end
							end
						end
					end
				end
				dvm:set_data(ddata)
				dvm:set_param2_data(dparam)
				dvm:write_to_map(true)
				registry.slots[k] = { owner = name, title = title, date = os.date("%Y-%m-%d") }
				save_registry()
				ensure_exhibit_markers()
				C.log("MUSEUM", name, "exhibit " .. k .. ": " .. title .. " (" .. copied .. " blocks)")
				callback(true, string.format("Copied %s's plot into exhibit %d (%d blocks, %d high). "
					.. "Metadata such as chest contents and sign text is not copied.", name, k, copied, top - low + 1), k)
			end)
		end)
	end

	core.register_chatcommand("museum", {
		params = "add NAME [title] | list | go [N] | remove N",
		description = "Copy good builds into the museum (staff)",
		privs = { server = true },
		func = function(caller, param)
			local action, rest = param:match("^(%S*)%s*(.*)$")
			if action == "add" then
				local name, title = rest:match("^(%S+)%s*(.-)$")
				if not name then
					return false, "Usage: /museum add NAME [title]"
				end
				if title == "" then
					title = "Untitled"
				end
				C.museum_copy(name, title, function(ok, msg)
					core.chat_send_player(caller, ok and msg or ("Could not copy: " .. msg))
				end)
				return true, "Copying " .. name .. "'s plot. This takes a few seconds."
			elseif action == "list" then
				local lines = {}
				for k = 1, SLOT_COLS * SLOT_ROWS do
					local s = registry.slots[k]
					if s then
						lines[#lines + 1] = string.format("%d  %s: %s (%s)", k, s.owner, s.title, s.date)
					end
				end
				if #lines == 0 then
					return true, "The museum is empty. /museum add NAME to put a student's plot in it."
				end
				return true, table.concat(lines, "\\n")
			elseif action == "go" then
				local player = core.get_player_by_name(caller)
				if not player then
					return false, "You are not online."
				end
				local n = tonumber(rest)
				if n and registry.slots[n] then
					local ox, oz = slot_origin(n)
					player:set_pos({ x = ox + SLOT / 2, y = MY + 3, z = oz - 6 })
					return true, "Exhibit " .. n .. "."
				end
				player:set_pos({ x = PLAZA.x, y = MY + 1, z = PLAZA.z })
				return true, "The museum plaza."
			elseif action == "remove" then
				local n = tonumber(rest)
				if not n or not registry.slots[n] then
					return false, "No such exhibit. /museum list shows them."
				end
				local ox, oz = slot_origin(n)
				local air = {}
				local dvm = VoxelManip()
				local p1, p2 = { x = ox, y = MY, z = oz }, { x = ox + SLOT - 1, y = MY + MAX_HEIGHT, z = oz + SLOT - 1 }
				local emin, emax = dvm:read_from_map(p1, p2)
				local darea = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
				local data = dvm:get_data()
				local air_id = core.get_content_id("air")
				for z = p1.z, p2.z do
					for y = p1.y, p2.y do
						for x = p1.x, p2.x do
							data[darea:index(x, y, z)] = air_id
						end
					end
				end
				dvm:set_data(data)
				dvm:write_to_map(true)
				registry.slots[n] = nil
				save_registry()
				return true, "Cleared exhibit " .. n .. "."
			end
			return false, "Usage: /museum add NAME [title], list, go [N], remove N"
		end,
	})

	-----------------------------------------------------------------------------
	-- Where a portal sends you.

	local pending = {}

	local function done_later(name)
		core.after(2, function()
			pending[name] = nil
		end)
	end

	function C.send_to_area(player, area, force, class)
		local name = player:get_player_name()
		if pending[name] then
			return
		end
		local why = not force and C.area_block(name, area)
		if why then
			core.chat_send_player(name, core.colorize("#ffdd55", why))
			pending[name] = true
			return done_later(name)
		end
		pending[name] = true
		if area == "hub" then
			C.go_home(player)
			return done_later(name)
		end
		if area == "museum" then
			player:set_pos({ x = PLAZA.x, y = MY + 1, z = PLAZA.z })
			return done_later(name)
		end
		core.chat_send_player(name, core.colorize("#9fd8ff", "Finding a place..."))
		local function arrive(pos)
			local p = core.get_player_by_name(name)
			if p and pos then
				p:set_pos(pos)
			elseif p then
				core.chat_send_player(name, core.colorize("#ffdd55", "Could not find a safe place. Try the portal again."))
			end
			done_later(name)
		end
		if area == "creative" or area == "ocean" then
			-- your own plot if you have one, otherwise the middle of the area
			local spot = C.spot_pos(name, area)
			local x, z
			if spot then
				x, z = spot.x, spot.z
			else
				x, z = area_centre(area)
			end
			player:set_pos({ x = x, y = CY + 1, z = z })
			return done_later(name)
		end
		class = class or C.class_of(name)
		find_ground(area, class, function(pos, biome)
			if biome then
				core.log("action", string.format("[classroom] %s sent to the %s area, class %d (%s)", name, area, class, biome))
			end
			arrive(pos)
		end)
	end

	local timer = 0
	core.register_globalstep(function(dt)
		timer = timer + dt
		if timer < 0.25 then
			return
		end
		timer = 0
		for _, player in ipairs(core.get_connected_players()) do
			local p = player:get_pos()
			local nx, ny, nz = math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5)
			for dy = 0, 1 do
				local n = core.get_node_or_nil({ x = nx, y = ny + dy, z = nz })
				local key = n and n.name:match("^classroom:portal_(.+)$")
				if key then
					C.send_to_area(player, key)
					break
				end
			end
		end
	end)

	core.register_chatcommand("area", {
		params = "creative | ocean | survival [CLASS] | pvp [CLASS] | museum",
		description = "Go to an area without a portal (staff)",
		privs = { server = true },
		func = function(caller, param)
			local word, cls = param:match("^%s*(.-)%s*[cC]?(%d*)%s*$")
			local area = C.resolve_area(word) or C.resolve_area(param:match("^%s*(.-)%s*$"))
			if not area then
				return false, "Usage: /area creative, ocean, survival, pvp or museum (synonyms work: build, sea, wild, arena, gallery). See /world list"
			end
			local player = core.get_player_by_name(caller)
			if not player then
				return false, "You are not online."
			end
			local class = tonumber(cls)
			if class and class > C.max_class then
				return false, "Class numbers go from 0 to " .. C.max_class .. "."
			end
			C.send_to_area(player, area, true, class)
			return true, "Going to the " .. area .. " area" .. ((area == "survival" or area == "pvp") and (" for class " .. (class or 0)) or "") .. "."
		end,
	})
	core.register_chatcommand("world", {
		params = "list | open|close PLACE | send STUDENT [PLACE] | ban|unban STUDENT PLACE | bans",
		description = "Open or close places, send a student somewhere, keep a student out of a place (staff)",
		privs = { server = true },
		func = function(caller, param)
			local verb, rest = param:match("^%s*(%S+)%s*(.-)%s*$")
			local order = { "creative", "ocean", "survival", "pvp", "museum" }
			local function listing()
				local out = {}
				for _, k in ipairs(order) do
					out[#out + 1] = k .. (closed[k] and " CLOSED" or " open")
				end
				return table.concat(out, ", ")
			end
			verb = verb and verb:lower()
			if verb == "enable" then verb = "open" elseif verb == "disable" then verb = "close" end
			if verb == "send" or verb == "ban" or verb == "unban" or verb == "bans" then
				local who, where = rest:match("^(%S+)%s*(.-)%s*$")
				if verb == "bans" then
					local out = {}
					for n, set in pairs(bans) do
						local ks = {}
						for k in pairs(set) do ks[#ks + 1] = k end
						table.sort(ks)
						out[#out + 1] = n .. ": " .. table.concat(ks, ", ")
					end
					table.sort(out)
					return true, #out == 0 and "Nobody is banned from anywhere." or table.concat(out, "\n")
				end
				if not who then
					return false, "Usage: /world " .. verb .. " STUDENT" .. (verb == "send" and " [PLACE]" or " PLACE")
				end
				local key
				if where == "" and verb == "send" then
					key = "hub"
				elseif where:lower() == "hub" and verb == "send" then
					key = "hub"
				elseif where:lower() == "all" and verb ~= "send" then
					key = "all"
				elseif where == "" and verb == "unban" then
					key = "all"
				else
					key = C.resolve_area(where)
				end
				if not key then
					return false, "I don't know a place called '" .. where .. "'. /world list shows the names."
				end
				if verb == "send" then
					local target = core.get_player_by_name(who)
					if not target then
						return false, who .. " is not online."
					end
					local why = C.area_block(who, key)
					if why then
						return false, who .. " can't go there: " .. why .. " Unban or open it first."
					end
					C.send_to_area(target, key, true)
					return true, "Sending " .. who .. " to " .. (key == "hub" and "the hub" or "the " .. key .. " area") .. "."
				end
				local keys = key == "all" and { "creative", "ocean", "survival", "pvp", "museum" } or { key }
				if verb == "ban" then
					if C.is_staff(who) then
						return false, who .. " is staff. Bans only apply to students."
					end
					bans[who] = bans[who] or {}
					for _, k in ipairs(keys) do bans[who][k] = true end
				else
					for _, k in ipairs(keys) do
						if bans[who] then bans[who][k] = nil end
					end
					if bans[who] and next(bans[who]) == nil then bans[who] = nil end
				end
				save_bans()
				local target = core.get_player_by_name(who)
				local here = target and C.region_of(target:get_pos())
				if verb == "ban" and target and here and bans[who][here] then
					C.go_home(target, "You are not allowed in the " .. here .. " area right now.")
				end
				local left = {}
				for k in pairs(bans[who] or {}) do left[#left + 1] = k end
				table.sort(left)
				return true, (verb == "ban" and "Banned " or "Unbanned ") .. who .. " " .. (key == "all" and "from every place" or "from " .. key)
					.. ". Now banned from: " .. (#left > 0 and table.concat(left, ", ") or "nothing") .. "."
			end
			if not verb or verb == "list" then
				local syn = {}
				for _, k in ipairs(order) do
					syn[#syn + 1] = k .. " = " .. table.concat(aliases[k], ", ")
				end
				local nb = 0
				for _ in pairs(bans) do nb = nb + 1 end
				return true, listing() .. (nb > 0 and ("\n" .. nb .. " student(s) have bans. /world bans lists them.") or "") .. "\nOther names that work: " .. table.concat(syn, "; ")
			end
			if verb ~= "open" and verb ~= "close" then
				return false, "Usage: /world list, open PLACE, close PLACE, send STUDENT [PLACE], ban STUDENT PLACE, unban STUDENT PLACE, bans"
			end
			local keys
			if rest:lower() == "all" then
				keys = order
			else
				local k = C.resolve_area(rest)
				if not k then
					return false, "I don't know a place called '" .. rest .. "'. /world list shows the names."
				end
				keys = { k }
			end
			for _, k in ipairs(keys) do
				set_open(k, verb == "open")
			end
			return true, (verb == "open" and "Opened" or "Closed") .. ". Now: " .. listing()
				.. (verb == "close" and ". Students inside go back to the hub within a second. Staff can still enter with /area." or "")
		end,
	})
	-- Remove the mobs that have spawned. Only mobs in loaded map are found, which is where
	-- players are, and that is where the cost is.
	core.register_chatcommand("killmobs", {
		params = "[place]",
		description = "Remove every spawned mob, or only those in one place (staff)",
		privs = { server = true },
		func = function(caller, param)
			local word = param:match("^%s*(.-)%s*$")
			local only
			if word ~= "" and word:lower() ~= "all" then
				only = C.resolve_area(word)
				if not only then
					return false, "I don't know a place called '" .. word .. "'. /world list shows the names."
				end
			end
			local removed, by_place = 0, {}
			for _, ent in pairs(core.luaentities) do
				local obj = ent.object
				if ent.is_mob and obj and obj:get_pos() then
					local where = C.region_of(obj:get_pos()) or "elsewhere"
					if not only or where == only then
						by_place[where] = (by_place[where] or 0) + 1
						removed = removed + 1
						obj:remove()
					end
				end
			end
			local parts = {}
			for where, n in pairs(by_place) do
				parts[#parts + 1] = where .. " " .. n
			end
			table.sort(parts)
			core.log("action", "[classroom] " .. caller .. " removed " .. removed .. " mobs")
			return true, "Removed " .. removed .. " mobs" .. (#parts > 0 and (": " .. table.concat(parts, ", ")) or "")
				.. ". Animals spawn again over time, and the ocean wildlife is topped up within a minute."
		end,
	})
	-- /where: a window listing every player and where they are. Chat keeps only about ten
	-- lines, which is not enough for a class, and a window can scroll.
	local where_rows = {} -- staff name -> rows currently shown, so a click can be matched to a student
	local function where_form(viewer, selected)
		local rows, counts = {}, {}
		for _, pl in ipairs(core.get_connected_players()) do
			local n = pl:get_player_name()
			local pos = pl:get_pos()
			local place = C.region_of(pos) or "elsewhere"
			counts[place] = (counts[place] or 0) + 1
			local cls = C.class_of(n)
			local staff = C.is_staff(n)
			local label = place
			if (place == "survival" or place == "pvp") and not staff then
				label = place .. " (class " .. cls .. ")"
			end
			rows[#rows + 1] = {
				name = n, place = place, label = label, staff = staff, cls = cls,
				x = math.floor(pos.x + 0.5), z = math.floor(pos.z + 0.5),
			}
		end
		local rank = { hub = 1, creative = 2, ocean = 3, survival = 4, pvp = 5, museum = 6 }
		table.sort(rows, function(a, b)
			local ra, rb = rank[a.place] or 9, rank[b.place] or 9
			if ra ~= rb then return ra < rb end
			if a.cls ~= b.cls then return a.cls < b.cls end
			return a.name:lower() < b.name:lower()
		end)
		where_rows[viewer] = rows
		local esc = core.formspec_escape
		local cells = {}
		for _, r in ipairs(rows) do
			cells[#cells + 1] = esc(r.name .. (r.staff and " (staff)" or ""))
			cells[#cells + 1] = esc(r.cls > 0 and tostring(r.cls) or "")
			cells[#cells + 1] = esc(r.label)
			cells[#cells + 1] = esc(r.x .. ", " .. r.z)
		end
		local summary = {}
		for _, k in ipairs({ "hub", "creative", "ocean", "survival", "pvp", "museum", "elsewhere" }) do
			if counts[k] then summary[#summary + 1] = k .. " " .. counts[k] end
		end
		return table.concat({
			"formspec_version[4]size[13,11.5]",
			"label[0.4,0.5;", esc(#rows .. " online:  " .. table.concat(summary, "   ")), "]",
			"tablecolumns[text,width=14;text,width=4;text,width=14;text,width=10]",
			"table[0.4,1;12.2,8.6;list;", table.concat(cells, ","), ";", tostring(selected or 0), "]",
			"button[0.4,9.9;2.6,0.9;refresh;Refresh]",
			"button[3.2,9.9;3.4,0.9;home;Send to hub]",
			"button[6.8,9.9;3.4,0.9;visit;Go to student]",
			"button_exit[10.4,9.9;2.2,0.9;close;Close]",
		})
	end

	core.register_chatcommand("where", {
		description = "A window showing where every player is (staff)",
		privs = { server = true },
		func = function(caller)
			core.show_formspec(caller, "classroom:where", where_form(caller))
			return true
		end,
	})

	core.register_on_player_receive_fields(function(player, formname, fields)
		if formname ~= "classroom:where" then
			return
		end
		local who = player:get_player_name()
		if not C.is_staff(who) then
			return true
		end
		local selected
		if fields.list then
			local ev = core.explode_table_event(fields.list)
			selected = ev.row
			if ev.type == "DCL" and where_rows[who] and where_rows[who][ev.row] then
				fields.visit = "1"
			end
		end
		local row = where_rows[who] and where_rows[who][selected or 0]
		if not row and (fields.home or fields.visit) then
			-- the buttons come without the table event; use the last selection we saw
			row = where_rows[who] and where_rows[who].selected and where_rows[who][where_rows[who].selected]
		end
		if selected and where_rows[who] then
			where_rows[who].selected = selected
		end
		if (fields.home or fields.visit) and not row then
			core.chat_send_player(who, "Click a name in the list first.")
		elseif row then
			local target = core.get_player_by_name(row.name)
			if target and fields.home and not C.is_staff(row.name) then
				C.go_home(target, "Your teacher sent you back to the hub.")
			elseif target and fields.visit and row.name ~= who then
				player:set_pos(vector.offset(target:get_pos(), 2, 0, 0))
			end
		end
		if fields.refresh or fields.home or fields.visit or fields.list then
			local keep = where_rows[who] and where_rows[who].selected
			core.show_formspec(who, "classroom:where", where_form(who, keep))
			if where_rows[who] then where_rows[who].selected = keep end
		end
		return true
	end)
end
