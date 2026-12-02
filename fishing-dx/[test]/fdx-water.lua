-- FDX water: fishable zones, lake decor, roll_fish, inventory sell
function get_current_area()
    local np = gNetworkPlayers[0]
    if np ~= nil and np.currAreaIndex ~= nil then
        return np.currAreaIndex
    end
    return 1
end

function in_custom_spot(m)
    local level = get_current_level()
    local area = get_current_area()
    local x, y, z = m.pos.x, m.pos.y, m.pos.z
    for i = 1, #CUSTOM_SPOTS do
        local s = CUSTOM_SPOTS[i]
        if s.level == level and (s.area == nil or s.area == area) then
            if x >= s.x1 and x <= s.x2 and y >= s.y1 and y <= s.y2 and z >= s.z1 and z <= s.z2 then
                return s
            end
        end
    end
    return nil
end


function get_fishing_water_y(m)
    local spot = in_custom_spot(m)
    if spot ~= nil then
        return spot.waterY
    end
    local waterY = find_water_level(m.pos.x, m.pos.z)
    if waterY ~= nil and waterY > -10000 then
        return waterY
    end
    if m.waterLevel ~= nil and m.waterLevel > -10000 then
        return m.waterLevel
    end
    -- Lethal Lava Land: bobber sits just above the lava plane
    if get_current_level() == LEVEL_LLL then
        return 8
    end
    return nil
end

function is_near_water(m)
    if in_custom_spot(m) ~= nil then
        return true
    end
    local waterY = find_water_level(m.pos.x, m.pos.z)
    if waterY ~= nil and waterY > -10000 then
        local heightAbove = m.pos.y - waterY
        if heightAbove > -80 and heightAbove < 550 then
            return true
        end
    end
    if m.waterLevel ~= nil and m.waterLevel > -10000 then
        local heightAbove = m.pos.y - m.waterLevel
        if heightAbove > -80 and heightAbove < 550 then
            return true
        end
    end
    if m.floor ~= nil then
        local t = m.floor.type
        -- 0x0D / 0x0E = water; 0x01 = burn/lava (Lethal Lava Land edges)
        if t == 0x000D or t == 0x000E or t == 0x0001 then
            return true
        end
    end
    if get_current_level() == LEVEL_LLL then
        if m.pos.y > -50 and m.pos.y < 420 then
            return true
        end
    end
    -- Tiny-Huge Island: any standing position near real water level counts as an edge
    if get_current_level() == LEVEL_THI then
        local wy = find_water_level(m.pos.x, m.pos.z)
        if wy ~= nil and wy > -10000 then
            local h = m.pos.y - wy
            if h > -60 and h < 500 then
                return true
            end
        end
        if m.waterLevel ~= nil and m.waterLevel > -10000 then
            local h = m.pos.y - m.waterLevel
            if h > -60 and h < 500 then
                return true
            end
        end
    end
    return false
end

function is_standing_to_fish(m)
    if m == nil or m.action == nil then return false end
    if ACT_FLAG_AIR ~= nil and (m.action & ACT_FLAG_AIR) ~= 0 then
        return false
    end
    if ACT_FLAG_SWIMMING ~= nil and (m.action & ACT_FLAG_SWIMMING) ~= 0 then
        return false
    end
    if ACT_FLAG_ON_POLE ~= nil and (m.action & ACT_FLAG_ON_POLE) ~= 0 then
        return false
    end
    if ACT_FLAG_HANGING ~= nil and (m.action & ACT_FLAG_HANGING) ~= 0 then
        return false
    end
    local a = m.action
    local airActs = {
        ACT_JUMP, ACT_DOUBLE_JUMP, ACT_TRIPLE_JUMP,
        ACT_BACKFLIP, ACT_SIDE_FLIP, ACT_LONG_JUMP,
        ACT_WALL_KICK_AIR, ACT_FREEFALL, ACT_TOP_OF_POLE_JUMP,
    }
    if ACT_STEEP_JUMP ~= nil then table.insert(airActs, ACT_STEEP_JUMP) end
    if ACT_WATER_JUMP ~= nil then table.insert(airActs, ACT_WATER_JUMP) end
    for i = 1, #airActs do
        if airActs[i] ~= nil and a == airActs[i] then
            return false
        end
    end
    if m.floorHeight ~= nil and m.pos.y > m.floorHeight + 24 then
        return false
    end
    return true
end


function destroy_lake_decor()
    for i = 1, #lake.decor do
        if lake.decor[i] ~= nil then
            obj_mark_for_deletion(lake.decor[i])
        end
    end
    lake.decor = {}
    lake.models = {}
    lake.level = -1
end

function get_water_models()
    -- Resolve once; only return meshes that are real water and not enemy/shell IDs
    local wave = E_MODEL_IDLE_WATER_WAVE
    local ring = E_MODEL_WATER_RING
    local bubble = E_MODEL_BUBBLE

    local function is_bad(m)
        if m == nil or m == 0 then return true end
        if E_MODEL_NONE ~= nil and m == E_MODEL_NONE then return true end
        if E_MODEL_KOOPA_WITH_SHELL ~= nil and m == E_MODEL_KOOPA_WITH_SHELL then return true end
        if E_MODEL_KOOPA_WITHOUT_SHELL ~= nil and m == E_MODEL_KOOPA_WITHOUT_SHELL then return true end
        if E_MODEL_KOOPA_SHELL ~= nil and m == E_MODEL_KOOPA_SHELL then return true end
        if E_MODEL_KOOPA_SHELL_UNDERWATER ~= nil and m == E_MODEL_KOOPA_SHELL_UNDERWATER then return true end
        if E_MODEL_YELLOW_COIN ~= nil and m == E_MODEL_YELLOW_COIN then return true end
        if E_MODEL_BLUE_COIN ~= nil and m == E_MODEL_BLUE_COIN then return true end
        if E_MODEL_WOODEN_POST ~= nil and m == E_MODEL_WOODEN_POST then return true end
        if E_MODEL_METAL_BOX ~= nil and m == E_MODEL_METAL_BOX then return true end
        return false
    end

    if is_bad(wave) then wave = nil end
    -- Water ring/bubble model IDs can resolve incorrectly on some builds and
    -- render as Koopa/shell geometry. Keep the pool surface to the verified
    -- idle-water mesh only.
    ring = nil
    bubble = nil
    return wave, ring, bubble
end

function harden_water_obj(obj, sx, sy, sz)
    if obj == nil then return end
    obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    obj.oInteractType = 0
    obj.oIntangibleTimer = -1
    obj.oDamageOrCoinValue = 0
    obj.oNumLootCoins = 0
    obj.oHealth = 0
    obj.oVelX = 0
    obj.oVelY = 0
    obj.oVelZ = 0
    obj.oForwardVel = 0
    if obj.header ~= nil and obj.header.gfx ~= nil then
        obj.header.gfx.scale.x = sx
        obj.header.gfx.scale.y = sy
        obj.header.gfx.scale.z = sz
        if obj.header.gfx.node ~= nil then
            obj.header.gfx.node.flags = (obj.header.gfx.node.flags | GRAPH_RENDER_ACTIVE) & (~GRAPH_RENDER_INVISIBLE)
        end
    end
end

function force_water_model(obj, model)
    if obj == nil or model == nil then return end
    if obj_set_model_extended ~= nil then
        obj_set_model_extended(obj, model)
    elseif obj_set_model ~= nil then
        obj_set_model(obj, model)
    end
end

function add_water_piece(model, x, y, z, sx, sy, sz)
    local wave, ring, bubble = get_water_models()
    -- Absolute allow-list: only the three water meshes
    if model == nil then return nil end
    if model ~= wave and model ~= ring and model ~= bubble then
        return nil
    end

    local bhv = id_bhvStaticObject
    if bhv == nil then return nil end

    local o = spawn_non_sync_object(bhv, model, x, y, z, function(obj)
        harden_water_obj(obj, sx, sy, sz)
        force_water_model(obj, model)
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oHealth = 0
    end)

    if o == nil then return nil end

    o.oPosX = x
    o.oPosY = y
    o.oPosZ = z
    force_water_model(o, model)
    harden_water_obj(o, sx, sy, sz)

    table.insert(lake.decor, o)
    table.insert(lake.models, model)
    return o
end

function fill_water_surface(x1, x2, z1, z2, y, step)
    step = step or 180
    local wave, ring, bubble = get_water_models()
    if wave == nil and ring == nil then return end
    local x = x1
    while x <= x2 do
        local z = z1
        while z <= z2 do
            if wave ~= nil then
                add_water_piece(wave, x, y, z, 3.0, 0.9, 3.0)
            end
            if ring ~= nil and ((math.floor(x / step) + math.floor(z / step)) % 4) == 0 then
                add_water_piece(ring, x + 12, y + 2, z + 12, 2.2, 0.45, 2.2)
            end
            z = z + step
        end
        x = x + step
    end
end

function destroy_lake_decor()
    for i = 1, #lake.decor do
        if lake.decor[i] ~= nil then
            obj_mark_for_deletion(lake.decor[i])
        end
    end
    lake.decor = {}
    lake.models = {}
    lake.level = -1
end

-- Every frame: re-force water models so nothing can turn into a koopa/shell geo
function enforce_lake_water_models()
    if #lake.decor == 0 then return end
    local wave, ring, bubble = get_water_models()
    for i = 1, #lake.decor do
        local o = lake.decor[i]
        local model = lake.models[i]
        if o ~= nil and o.activeFlags ~= nil and o.activeFlags ~= 0 then
            if model ~= wave and model ~= ring and model ~= bubble then
                obj_mark_for_deletion(o)
                lake.decor[i] = nil
                lake.models[i] = nil
            else
                force_water_model(o, model)
                o.oDamageOrCoinValue = 0
                o.oNumLootCoins = 0
                o.oInteractType = 0
                o.oIntangibleTimer = -1
                o.oVelX = 0
                o.oVelY = 0
                o.oVelZ = 0
            end
        end
    end
end

function spawn_lake_decor()
    local level = get_current_level()
    if lake.level == level and #lake.decor > 0 then
        return
    end
    destroy_lake_decor()
    lake.level = level

    if level == LEVEL_BOB then
        -- Bob-omb Battlefield: clean, stable water surfaces only.
        -- Keep the bridge pool tightly inside its intended basin so the water
        -- does not overlap the bridge or spill into nearby geometry.
        fill_water_surface(-3400, -2000, 3000, 4400, 45, 160)

        -- Mud Lake: match the fishable area instead of using an offset patch.
        fill_water_surface(-2800, 1600, -600, 1400, 52, 165)

    elseif level == LEVEL_CASTLE_GROUNDS then
        -- Main pond + edge toward the caged cannon shoreline
        fill_water_surface(-700, 950, 2700, 3400, 205, 140)
        for i = 0, 8 do
            add_water_piece(E_MODEL_BUBBLE, -400 + i * 130, 215, 3000, 1.4, 1.4, 1.4)
        end
        for i = 0, 5 do
            add_water_piece(E_MODEL_WATER_RING, 700 + i * 40, 208, 2900 + i * 30, 2.4, 0.5, 2.4)
        end

    elseif level == LEVEL_CCM then
        -- Penguin pond at the bottom of the mountain
        fill_water_surface(2800, 4300, 3700, 5300, -4600, 160)
        for i = 0, 8 do
            local bx = 3000 + (i % 5) * 250
            local bz = 3900 + math.floor(i / 5) * 400
            add_water_piece(E_MODEL_BUBBLE, bx, -4588 + (i % 3) * 6, bz, 1.5, 1.5, 1.5)
        end

    elseif level == LEVEL_PSS then
        -- Visible water bodies on the edges so fishing reads as intentional
        -- Larger step sizes keep object count safe
        -- Start platform pool (entry room side)
        fill_water_surface(5200, 5900, -6600, -6000, 6145, 180)
        for i = 0, 4 do
            add_water_piece(E_MODEL_BUBBLE, 5250 + i * 140, 6155, -6350, 1.3, 1.3, 1.3)
        end

        -- Upper side ledge pool
        fill_water_surface(200, 2000, -5850, -5450, 5600, 200)
        for i = 0, 3 do
            add_water_piece(E_MODEL_BUBBLE, 400 + i * 400, 5610, -5650, 1.4, 1.4, 1.4)
        end

        -- Mid shelf pool
        fill_water_surface(1500, 2300, -1600, 1400, -1450, 220)
        for i = 0, 5 do
            add_water_piece(E_MODEL_BUBBLE, 1600 + (i % 3) * 250, -1440, -1200 + math.floor(i / 3) * 900, 1.4, 1.4, 1.4)
        end

        -- Lower bend pool
        fill_water_surface(3600, 5400, 2700, 4600, -200, 200)
        for i = 0, 4 do
            add_water_piece(E_MODEL_BUBBLE, 3800 + i * 320, -190, 3000 + (i % 3) * 400, 1.3, 1.3, 1.3)
        end

        -- End chamber pool (near star box) - VOID hotspot look
        fill_water_surface(-6800, -5900, 5300, 6300, -4220, 180)
        for i = 0, 7 do
            local ang = i * (3.14159 * 2 / 8)
            add_water_piece(
                E_MODEL_WATER_RING,
                -6350 + math.cos(ang) * 260,
                -4210,
                5800 + math.sin(ang) * 260,
                2.2, 0.6, 2.2
            )
        end
        for i = 0, 3 do
            add_water_piece(E_MODEL_BUBBLE, -6550 + i * 180, -4205, 5550 + i * 100, 1.5, 1.5, 1.5)
        end

    elseif level == LEVEL_TOTWC then
        -- Cloudy pool on the tower platform, left of the red cap-switch box
        -- Soft, misty look: wide rings + sparse waves (no dense bubbles)
        local cy = -2035
        fill_water_surface(-850, -180, -450, 450, cy, 160)
        for i = 0, 10 do
            local ang = i * (3.14159 * 2 / 11)
            local r = 280 + (i % 3) * 40
            add_water_piece(
                E_MODEL_WATER_RING,
                -500 + math.cos(ang) * r,
                cy + 6,
                math.sin(ang) * r,
                2.6, 0.5, 2.6
            )
        end
        for i = 0, 5 do
            local ang = i * (3.14159 * 2 / 6)
            add_water_piece(
                E_MODEL_IDLE_WATER_WAVE,
                -520 + math.cos(ang) * 180,
                cy + 2,
                math.sin(ang) * 180,
                3.2, 1.0, 3.2
            )
        end

    elseif level == LEVEL_TTC then
        local cy = -4850
        fill_water_surface(1000, 1800, -1000, -200, cy, 160)
        for i = 0, 10 do
            local ang = i * (3.14159 * 2 / 11)
            local r = 280 + (i % 3) * 40
            add_water_piece(
                E_MODEL_WATER_RING,
                1416 + math.cos(ang) * r,
                cy + 6,
                -578 + math.sin(ang) * r,
                2.6, 0.5, 2.6
            )
        end
        for i = 0, 5 do
            local ang = i * (3.14159 * 2 / 6)
            add_water_piece(
                E_MODEL_IDLE_WATER_WAVE,
                1416 + math.cos(ang) * 180,
                cy + 2,
                -578 + math.sin(ang) * 180,
                3.2, 1.0, 3.2
            )
        end

    elseif level == LEVEL_RR then
        -- Rainbow Ride is kept vanilla during course initialization. Custom
        -- static water props here have been observed to trigger native CoopDX
        -- crashes while RR is building its scripted course objects.
        return

    elseif level == LEVEL_THI then
        local wy = 1024
        for i = 0, 7 do
            local ang = i * (3.14159 * 2 / 8)
            add_water_piece(
                E_MODEL_WATER_RING,
                math.cos(ang) * 4200,
                wy + 4,
                math.sin(ang) * 4200,
                3.0, 0.5, 3.0
            )
        end
    end
end

function fish_allowed_here(fishData)
    if fishData == nil then return false end
    local level = get_current_level()
    if fishData.onlyLevels ~= nil then
        for i = 1, #fishData.onlyLevels do
            if fishData.onlyLevels[i] == level then return true end
        end
        return false
    end
    if fishData.onlyLevel == nil then return true end
    return level == fishData.onlyLevel
end

function get_fish_by_id(id)
    for i = 1, #FISH do
        if FISH[i].id == id then return FISH[i] end
    end
    return nil
end

function roll_fish()
    if LLAMA_TEST then
        local ids = {3, 7, 8, 18, 29, 44}
        local pick = ids[math.random(1, #ids)]
        local forced = get_fish_by_id(pick)
        if forced ~= nil then return forced end
    end
    local pst = ensure_sync()
    local noBait = (vis.castBaitId == nil or vis.castBaitId <= 0)
    local luck = get_rod_style().luck or 0
    if not noBait then
        local bt = get_bait_type(vis.castBaitId)
        luck = luck + (bt.luck or 0)
    end

    init_session_sync_fields()
    if (gGlobalSyncTable.fdxHotLevel or 0) ~= 0 and get_current_level() == gGlobalSyncTable.fdxHotLevel then
        luck = luck + (gGlobalSyncTable.fdxHotLuck or 0)
    end

    luck = luck + (cook.luckBonus or 0)

    local level = get_current_level()

    -- No bait: skip mystery fish and only allow low-tier (difficulty 1) catches.
    if not noBait then
        -- Hollowfin: fixed 6% chance on Tall Tall Mountain only
        if level == LEVEL_TTM then
            if math.random(1, 100) <= 6 then
                local mystery = get_fish_by_id(25)
                if mystery ~= nil then
                    return mystery
                end
            end
        end

        -- Prismwraith: fixed 6% chance on Rainbow Ride only
        if level == LEVEL_RR then
            if math.random(1, 100) <= 6 then
                local mystery = get_fish_by_id(34)
                if mystery ~= nil then
                    return mystery
                end
            end
        end

        -- Chronofin: fixed 6% chance on Tick Tock Clock only
        if level == LEVEL_TTC then
            if math.random(1, 100) <= 6 then
                local mystery = get_fish_by_id(43)
                if mystery ~= nil then
                    return mystery
                end
            end
        end

        if level == LEVEL_THI or level == LEVEL_DDD then
            if math.random(1, 100) <= 14 then
                local bubba = get_fish_by_id(8)
                if bubba ~= nil then
                    return bubba
                end
            end
        end
    end

    local pool = {}
    local totalRarity = 0
    local onThi = (level == LEVEL_THI)
    for i = 1, #FISH do
        local f = FISH[i]
        if f.isMystery then
            -- mystery is rolled above, never in the weighted pool
        elseif noBait and (f.difficulty or 1) > 1 then
            -- no bait only yields common / low-tier fish
        elseif onThi then
            if is_thi_pool_fish(f) then
                table.insert(pool, f)
                local w = f.rarity
                if f.id == 8 then w = w * 5 end
                totalRarity = totalRarity + w
                f._cookWeight = w
            end
        elseif fish_allowed_here(f) then
            table.insert(pool, f)
            local weight = f.rarity
            if f.id == 8 and level == LEVEL_DDD then
                weight = weight * 5
            end
            -- Barbed Hook: small Henry the Shark rate bump (not a large rare bias)
            if (not noBait) and f.id == 29 and vis.castBaitId == 5 then
                weight = weight * 1.75
            end
            if (not noBait) and cook.rareTimer > 0 and (cook.rareBonus or 0) > 0 and f.rarity <= 5 then
                weight = weight * (1 + (cook.rareBonus / 100))
            end
            f._cookWeight = weight
            totalRarity = totalRarity + weight
        end
    end
    if #pool == 0 then
        return FISH[1]
    end

    totalRarity = math.max(1, math.floor(totalRarity + 0.5))
    local roll = math.random(1, totalRarity)
    if not noBait then
        roll = roll + math.floor(luck * 0.35)
    end
    if roll > totalRarity then roll = totalRarity end

    local acc = 0
    for i = 1, #pool do
        acc = acc + (pool[i]._cookWeight or pool[i].rarity)
        if roll <= acc then
            return pool[i]
        end
    end
    return pool[#pool]
end

function make_fish_record(fishData)
    local size = fishData.minSize + math.random() * (fishData.maxSize - fishData.minSize)
    local weight = fishData.minWeight + math.random() * (fishData.maxWeight - fishData.minWeight)
    size = math.floor(size * 10 + 0.5) / 10
    weight = math.floor(weight * 10 + 0.5) / 10
    local rec = {
        id = fishData.id,
        name = fishData.name,
        size = size,
        weight = weight,
        value = fishData.value
    }
    if fishData.isVoid then
        rec.isVoid = true
        rec.decayLeft = fishData.decayFrames or 5400
    end
    if fishData.isMystery then
        rec.isMystery = true
    end
    return rec
end

function get_fish_name(id)
    for i = 1, #FISH do
        if FISH[i].id == id then
            return FISH[i].name
        end
    end
    return "Unknown Fish"
end

function add_to_inventory(record)
    if #ui.inventory >= get_max_inventory() then
        return false
    end
    table.insert(ui.inventory, record)
    queue_save()
    return true
end

function get_inventory_value()
    local total = 0
    for i = 1, #ui.inventory do
        total = total + (ui.inventory[i].value or 1)
    end
    return total
end

function sell_all_fish(m)
    local total = get_inventory_value()
    local count = #ui.inventory
    if total <= 0 or count <= 0 then
        return 0, 0
    end
    local gained = add_wallet(total)
    ui.inventory = {}
    ach_on_sell(gained)
    save_progress()
    return gained, count
end

function check_personal_record(record)
    if record == nil or record.weight == nil then
        return false
    end
    local isPersonal = false
    local pname = get_player_name()

    if record.weight > (ui.personalRecord.weight or 0) then
        ui.personalRecord.name = record.name
        ui.personalRecord.size = record.size
        ui.personalRecord.weight = record.weight
        queue_save()
        isPersonal = true
    end

    -- Session largest catch: every player sees this via gGlobalSyncTable
    init_session_sync_fields()
    local sessionBest = gGlobalSyncTable.fdxSessionWeight or 0
    if record.weight > sessionBest then
        broadcast_session_record(pname, record)
    elseif isPersonal then
        djui_chat_message_create(string.format(
            "Personal PR! %s (%.1f cm, %.1f kg)",
            record.name, record.size, record.weight
        ))
    end
    return isPersonal or (record.weight > sessionBest)
end


