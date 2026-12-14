-- Ocean: the floor, the water and the life of the ocean area (see areas.lua and
-- portals.lua). Only used in a hub world.
--
-- The floor is sand, with habitats laid over it in patches, chosen by two smooth
-- noise fields. They follow what the MATE ROV competition puts in front of students:
--
--   coral garden     living coral blocks, corals and fans in five kinds, sponges, and
--                    some bleached (dead) patches, so students can see the difference
--   seagrass meadow  seagrass rooted in the sand
--   kelp forest      kelp of different heights
--   rocky ground     gravel and boulders with a few sea pickles
--   vent field       a few chimneys of black basalt with glowing magma on top
--
-- Around the middle of every plot (where a student lands) is kept clear sand.
-- Students can break any of it. It only decorates the floor.
--
-- Wildlife: fish, squid and glow squid are spawned near students who are in the ocean
-- and topped up now and then, so there is always something to see.
-- VoxeLibre has no crabs, basket stars or whales, so none of those are here.

return function(C)
	if not C.hub_mode then
		return
	end

	local CY = C.creative_y
	local depth = C.ocean_depth
	local ytop = CY + depth

	local function node(name, fallback)
		return core.registered_nodes[name] and name or fallback
	end
	local function cid(name, fallback)
		return core.get_content_id(node(name, fallback or "air"))
	end

	-----------------------------------------------------------------------------
	-- Building the sea floor.

	-- The material ids, looked up when the ocean is built.
	local ids
	local function make_ids()
		ids = {
			air = core.get_content_id("air"),
			stone = cid("mcl_core:stone", "mcl_core:stone"),
			sand = cid("mcl_core:sand", "mcl_core:stone"),
			gravel = cid("mcl_core:gravel", "mcl_core:sand"),
			cobble = cid("mcl_core:cobble", "mcl_core:stone"),
			mossy = cid("mcl_core:mossycobble", "mcl_core:cobble"),
			water = cid("mcl_core:water_source", "air"),
			barrier = cid("mcl_core:barrier", "air"),
			kelp = cid("mcl_ocean:kelp_sand", "mcl_core:sand"),
			seagrass = cid("mcl_ocean:seagrass_sand", "mcl_core:sand"),
			sponge = cid("mcl_sponges:sponge_wet", cid("mcl_sponges:sponge", "mcl_core:sand")), -- wet, so it does not soak up the water
			basalt = cid("mcl_blackstone:basalt", "mcl_core:stone"),
			blackstone = cid("mcl_blackstone:blackstone", "mcl_core:stone"),
			magma = cid("mcl_nether:magma", "mcl_core:stone"),
			pickles = {},
			coral = {}, -- kind -> { block, plant, fan, dead_block, dead_plant, dead_fan }
		}
		for n = 1, 4 do
			ids.pickles[n] = cid("mcl_ocean:sea_pickle_" .. n .. "_dead_brain_coral_block", "mcl_core:stone")
		end
		for _, kind in ipairs({ "brain", "bubble", "fire", "horn", "tube" }) do
			local p = "mcl_ocean:" .. kind .. "_coral"
			local d = "mcl_ocean:dead_" .. kind .. "_coral"
			ids.coral[#ids.coral + 1] = {
				block = cid(p .. "_block", "mcl_core:stone"),
				plant = cid(p, "air"),
				fan = cid(p .. "_fan", "air"),
				dead_block = cid(d .. "_block", "mcl_core:stone"),
				dead_plant = cid(d, "air"),
				dead_fan = cid(d .. "_fan", "air"),
			}
		end
	end

	local function perlin(seed, spread)
		return core.get_perlin({ offset = 0, scale = 1, spread = { x = spread, y = spread, z = spread },
			seed = seed, octaves = 3, persistence = 0.5, lacunarity = 2 })
	end

	-- Distance to the nearest plot middle along each axis, so the landing spots stay clear.
	local function near_plot_middle(x, z, b)
		local W, L = C.plot_width, C.plot_length
		local z0 = tonumber(core.settings:get("classroom_default_z")) or 50
		local dx = (x - C.ocean_offset) % W
		dx = math.min(dx, W - dx)
		local dz = (z - z0) % L
		dz = math.min(dz, L - dz)
		return dx <= 5 and dz <= 5
	end

	-- Fill one column of the sea floor with whatever habitat belongs there. y runs from
	-- the top of the sand (CY) upward. data and area are the VoxelManip's.
	local function decorate_column(data, area, x, z, habitat, detail, rnd)
		local floor_index = area:index(x, CY, z)
		local function put(dy, id, param2)
			local i = area:index(x, CY + dy, z)
			data[i] = id
			if param2 then
				ids.param2[i] = param2
			end
		end
		local function top(dy) -- is the cell dy above the floor still water?
			return data[area:index(x, CY + dy, z)] == ids.water
		end
		local h = habitat:get_2d({ x = x, y = z })
		local d = detail:get_2d({ x = x, y = z })
		local roll = rnd:next(1, 1000) / 1000
		-- The cutoffs come from measuring this noise: about 18% coral, 14% rocky, 40% seagrass,
		-- 22% kelp and 6% vents.
		if h < -0.64 then
			-- coral garden: a bumpy reef of coral blocks with corals and fans on top
			local height = math.max(0, math.min(3, math.floor((d + 1) * 1.6))) -- 0 to 3
			if height >= 1 or roll < 0.35 then
				local kind = ids.coral[(math.floor((x + z * 3) / 7) % #ids.coral) + 1]
				local dead = (math.floor(x / 23) + math.floor(z / 23)) % 3 == 0
				for dy = 1, math.max(height, 1) do
					put(dy, dead and kind.dead_block or kind.block)
				end
				local on_top = math.max(height, 1) + 1
				if top(on_top) and roll < 0.7 then
					local plant = (roll < 0.35) and (dead and kind.dead_fan or kind.fan) or (dead and kind.dead_plant or kind.plant)
					if plant ~= ids.air then
						put(on_top, plant, 0)
					end
				end
			elseif roll < 0.6 then
				put(1, ids.sponge)
			end
		elseif h < -0.447 then
			-- rocky ground
			if roll < 0.55 then
				data[floor_index] = ids.gravel
			end
			if roll > 0.96 then
				local n = rnd:next(1, 3)
				for dy = 1, n do
					put(dy, roll > 0.985 and ids.mossy or ids.cobble)
				end
			elseif roll > 0.93 then
				put(1, ids.pickles[rnd:next(1, 4)])
			end
		elseif h < 0.105 then
			-- seagrass meadow
			if roll < 0.55 + d * 0.2 then
				data[floor_index] = ids.seagrass
				ids.param2[floor_index] = (roll < 0.25) and 11 or 3
			end
		elseif h < 0.737 then
			-- kelp forest
			if roll < 0.32 then
				local height = rnd:next(4, 15)
				data[floor_index] = ids.kelp
				ids.param2[floor_index] = height * 16
			end
		else
			-- vent field: chimneys of black basalt, glowing at the top
			local chimney = math.max(0, math.floor((d + 1) * 5)) + rnd:next(0, 2)
			if roll < 0.22 and chimney >= 3 then
				for dy = 1, chimney do
					put(dy, (dy % 2 == 0) and ids.blackstone or ids.basalt)
				end
				put(chimney + 1, ids.magma)
			elseif roll < 0.45 then
				put(1, ids.blackstone)
			end
		end
	end

	-- Build the ocean floor, the water, the wall and the habitats, one strip at a time.
	function C.build_ocean(callback, zfrom)
		make_ids()
		local b = C.area_boxes.ocean
		local ywall = ytop + 8
		local habitat = perlin(7301, 140)
		local detail = perlin(1187, 23)
		local rnd = PcgRandom(4242)
		local z = zfrom or b.z1
		local function strip()
			if z > b.z2 then
				core.log("action", "[classroom] ocean floor and water built at y " .. CY .. ", " .. depth .. " deep")
				if callback then
					callback()
				end
				return
			end
			local ze = math.min(z + 15, b.z2)
			local p1 = { x = b.x1, y = CY - 3, z = z }
			local p2 = { x = b.x2, y = ywall, z = ze }
			core.emerge_area(p1, p2, function(_, _, remaining)
				if remaining > 0 then
					return
				end
				local vm = VoxelManip()
				local emin, emax = vm:read_from_map(p1, p2)
				local area = VoxelArea:new({ MinEdge = emin, MaxEdge = emax })
				local data = vm:get_data()
				ids.param2 = vm:get_param2_data()
				-- water, sand and the wall
				for zz = z, ze do
					for x = b.x1, b.x2 do
						local edge = x == b.x1 or x == b.x2 or zz == b.z1 or zz == b.z2
						for y = CY - 3, ywall do
							local c
							if y == CY - 3 then
								c = ids.stone
							elseif y <= CY then
								c = ids.sand
							elseif edge then
								c = ids.barrier
							elseif y <= ytop then
								c = ids.water
							else
								c = ids.air
							end
							data[area:index(x, y, zz)] = c
						end
					end
				end
				-- habitats, now that the water is in (corals need to know they are under it)
				for zz = math.max(z, b.z1 + 2), math.min(ze, b.z2 - 2) do
					for x = b.x1 + 2, b.x2 - 2 do
						if not near_plot_middle(x, zz, b) then
							decorate_column(data, area, x, zz, habitat, detail, rnd)
						end
					end
				end
				vm:set_data(data)
				vm:set_param2_data(ids.param2)
				vm:write_to_map(true)
				z = ze + 1
				core.after(0.2, strip)
			end)
		end
		strip()
	end

	-----------------------------------------------------------------------------
	-- Wildlife: kept topped up near students who are in the ocean.

	local species = {
		{ "mobs_mc:tropical_fish", 40 },
		{ "mobs_mc:cod", 25 },
		{ "mobs_mc:salmon", 15 },
		{ "mobs_mc:squid", 12 },
		{ "mobs_mc:glow_squid", 8 },
	}
	local species_names = {}
	for _, s in ipairs(species) do
		species_names[s[1]] = true
	end
	local TARGET = tonumber(core.settings:get("classroom_ocean_wildlife")) or 10 -- animals kept near each student
	local WORLD_LIMIT = 150 -- never more than this many in the whole world

	local function pick_species()
		local total = 0
		for _, s in ipairs(species) do
			total = total + s[2]
		end
		local r = math.random(1, total)
		for _, s in ipairs(species) do
			r = r - s[2]
			if r <= 0 then
				return s[1]
			end
		end
	end

	local function animals_near(pos, radius)
		local n = 0
		for _, obj in ipairs(core.get_objects_inside_radius(pos, radius)) do
			local ent = obj:get_luaentity()
			if ent and species_names[ent.name] then
				n = n + 1
			end
		end
		return n
	end

	local function animals_total()
		local n = 0
		for _, ent in pairs(core.luaentities) do
			if species_names[ent.name] then
				n = n + 1
			end
		end
		return n
	end

	-- Add up to `count` animals in the water near a player. Returns how many were added.
	function C.ocean_wildlife_for(player, count)
		local base = player:get_pos()
		local added = 0
		local tries = 0
		while added < count and tries < count * 6 do
			tries = tries + 1
			local ang = math.random() * 2 * math.pi
			local dist = math.random(12, 40)
			local pos = {
				x = math.floor(base.x + math.cos(ang) * dist),
				y = math.random(CY + 3, ytop - 3),
				z = math.floor(base.z + math.sin(ang) * dist),
			}
			local n = core.get_node_or_nil(pos)
			if n and n.name == "mcl_core:water_source" then
				if core.add_entity(pos, pick_species()) then
					added = added + 1
				end
			end
		end
		return added
	end

	local timer = 0
	core.register_globalstep(function(dt)
		timer = timer + dt
		if timer < 15 then
			return
		end
		timer = 0
		local total = animals_total()
		for _, player in ipairs(core.get_connected_players()) do
			if C.region_of(player:get_pos()) == "ocean" and total < WORLD_LIMIT then
				local near = animals_near(player:get_pos(), 60)
				if near < TARGET then
					total = total + C.ocean_wildlife_for(player, math.min(TARGET - near, 6))
				end
			end
		end
	end)
end
