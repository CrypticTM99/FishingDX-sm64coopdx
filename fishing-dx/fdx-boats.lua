-- FDX boats: travel destinations, CG boat, DDD/JRB boats
TRAVEL_DESTINATIONS = {
    {
        level = LEVEL_DDD, area = 1, act = 1, name = "Dire, Dire Docks",
        sx = -3080, sy = 120, sz = -80, yaw = 0x0000,
    },
    {
        level = LEVEL_CCM, area = 1, act = 0, name = "Cool, Cool Mountain",
        sx = -1512, sy = 2560, sz = -1840, yaw = 0x0000,
    },
    {
        level = LEVEL_LLL, area = 1, act = 0, name = "Lethal Lava Land",
        sx = -1173, sy = 154, sz = 443, yaw = 0x0000,
    },
    {
        level = LEVEL_TTM, area = 1, act = 0, name = "Tall Tall Mountain",
        sx = 424, sy = -2384, sz = 6463, yaw = 0x0000,
    },
    {
        level = LEVEL_THI, area = 1, act = 0, name = "Tiny-Huge Island",
        sx = -1822, sy = -720, sz = 1679, yaw = 0x0000,
    },
    {
        level = LEVEL_TOTWC, area = 1, act = 0, name = "Tower of the Wing Cap",
        sx = 0, sy = -2047, sz = 0, yaw = 0x0000,
    },
    {
        level = LEVEL_PSS, area = 1, act = 0, name = "Peach's Secret Slide",
        sx = 0, sy = 6144, sz = -6143, yaw = 0x8000,
    },
}

function travel_boat_is_valid(o)
    if o == nil then return false end
    if o.activeFlags ~= nil and o.activeFlags == 0 then
        return false
    end
    if obj_is_valid ~= nil then
        return obj_is_valid(o)
    end
    return o.activeFlags ~= nil and o.activeFlags ~= 0
end

function clear_travel_boat()
    if boats.travel ~= nil then
        if travel_boat_is_valid(boats.travel) then
            obj_mark_for_deletion(boats.travel)
        end
    end
    boats.travel = nil
    for i = 1, #boats.travelParts do
        local p = boats.travelParts[i]
        if travel_boat_is_valid(p) then
            obj_mark_for_deletion(p)
        end
    end
    boats.travelParts = {}
    for i = 1, #boats.travelCols do
        local p = boats.travelCols[i]
        if travel_boat_is_valid(p) then
            obj_mark_for_deletion(p)
        end
    end
    boats.travelCols = {}
    boats.travelLevel = -1
end

function clear_ddd_boat()
    if travel_boat_is_valid(boats.ddd) then
        obj_mark_for_deletion(boats.ddd)
    end
    boats.ddd = nil
    for i = 1, #boats.dddCols do
        if travel_boat_is_valid(boats.dddCols[i]) then
            obj_mark_for_deletion(boats.dddCols[i])
        end
    end
    boats.dddCols = {}
    boats.dddLevel = -1
    clear_boat3()
end

function clear_jrb_boat()
    if travel_boat_is_valid(boats.jrb) then
        obj_mark_for_deletion(boats.jrb)
    end
    boats.jrb = nil
    for i = 1, #boats.jrbCols do
        if travel_boat_is_valid(boats.jrbCols[i]) then
            obj_mark_for_deletion(boats.jrbCols[i])
        end
    end
    boats.jrbCols = {}
    boats.jrbLevel = -1
end

function spawn_boat_collision_pad(x, y, z, sx, sy, sz)
    local model = E_MODEL_METAL_BOX
    if model == nil then model = E_MODEL_BREAKABLE_BOX end
    if model == nil then return nil end

    -- Behaviors with real solid collision
    local bhv = id_bhvMetalBox
    if bhv == nil then bhv = id_bhvBreakableBox end
    if bhv == nil then bhv = id_bhvPushableMetalBox end
    if bhv == nil then bhv = id_bhvStaticObject end
    if bhv == nil then return nil end

    local o = spawn_non_sync_object(bhv, model, x, y, z, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oHealth = 99999
        obj.oVelX = 0
        obj.oVelY = 0
        obj.oVelZ = 0
        obj.oForwardVel = 0
        -- Home position so we can lock it every frame
        obj.oHomeX = x
        obj.oHomeY = y
        obj.oHomeZ = z
        if obj.header ~= nil and obj.header.gfx ~= nil then
            obj.header.gfx.scale.x = sx
            obj.header.gfx.scale.y = sy
            obj.header.gfx.scale.z = sz
            if obj.header.gfx.node ~= nil then
                obj.header.gfx.node.flags = obj.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
            end
        end
        -- Attach vanilla metal-box collision when available
        if smlua_collision_util_get ~= nil then
            local col = smlua_collision_util_get("metal_box_seg8_collision_0800A1B8")
            if col == nil then
                col = smlua_collision_util_get("breakable_box_seg8_collision_08012D70")
            end
            if col ~= nil then
                obj.collisionData = col
            end
        end
        if load_object_collision_model ~= nil then
            load_object_collision_model()
        end
    end)
    if o ~= nil then
        o.oPosX = x
        o.oPosY = y
        o.oPosZ = z
        o.oHomeX = x
        o.oHomeY = y
        o.oHomeZ = z
        o.oHealth = 99999
        if o.header ~= nil and o.header.gfx ~= nil then
            o.header.gfx.scale.x = sx
            o.header.gfx.scale.y = sy
            o.header.gfx.scale.z = sz
        end
    end
    return o
end

-- Keep deck collision pads locked in place (no push / no fall)
function update_ddd_boat_collision()
    local function lock_col_list(list)
        for i = 1, #list do
            local o = list[i]
            if o ~= nil and o.activeFlags ~= nil and o.activeFlags ~= 0 then
                if o.oHomeX ~= nil then
                    o.oPosX = o.oHomeX
                    o.oPosY = o.oHomeY
                    o.oPosZ = o.oHomeZ
                end
                o.oVelX = 0
                o.oVelY = 0
                o.oVelZ = 0
                o.oForwardVel = 0
                o.oHealth = 99999
                -- Force collision wood/metal pads to stay invisible
                if o.header ~= nil and o.header.gfx ~= nil and o.header.gfx.node ~= nil
                    and GRAPH_RENDER_INVISIBLE ~= nil then
                    o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
                end
            end
        end
    end
    lock_col_list(boats.dddCols)
    lock_col_list(boats.boat3Cols)
    lock_col_list(boats.jrbCols)
    lock_col_list(boats.travelCols)
    -- Visual hulls stay visible; only the solid pads are hidden.
end

function spawn_jrb_ship_part(model, x, y, z, yaw, sx, sy, sz)
    if model == nil then return nil end
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    if bhv == nil then return nil end
    local o = spawn_non_sync_object(bhv, model, x, y, z, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oHealth = 0
        obj.oOpacity = 255
        obj.oFaceAngleYaw = yaw
        obj.oMoveAngleYaw = yaw
        if obj.header ~= nil and obj.header.gfx ~= nil then
            obj.header.gfx.scale.x = sx
            obj.header.gfx.scale.y = sy
            obj.header.gfx.scale.z = sz
            if obj.header.gfx.node ~= nil then
                obj.header.gfx.node.flags = (obj.header.gfx.node.flags | GRAPH_RENDER_ACTIVE) & (~GRAPH_RENDER_INVISIBLE)
            end
        end
        if obj_set_model_extended ~= nil then
            obj_set_model_extended(obj, model)
        end
    end)
    if o ~= nil then
        o.oPosX = x
        o.oPosY = y
        o.oPosZ = z
    end
    return o
end

function spawn_travel_boat()
    local level = get_current_level()
    if level ~= LEVEL_CASTLE_GROUNDS then
        clear_travel_boat()
        return
    end

    if travel_boat_is_valid(boats.travel) and boats.travelLevel == level then
        return
    end

    clear_travel_boat()

    -- Center of the Castle Pond water 
    -- going to adjust later
    local bx, by, bz = 3319, -900, 3780
    local yaw = 0x4000
    -- Scaled down so the ship fits the pond
    local sx, sy, sz = 0.42, 0.42, 0.42

    local left = E_MODEL_JRB_SHIP_LEFT_HALF_PART
    local right = E_MODEL_JRB_SHIP_RIGHT_HALF_PART
    -- Small lateral offset so both halves form a full hull
    local halfSep = 55

    if left ~= nil then
        boats.travel = spawn_jrb_ship_part(left, bx - halfSep, by, bz, yaw, sx, sy, sz)
    end
    if right ~= nil then
        local r = spawn_jrb_ship_part(right, bx + halfSep, by, bz, yaw, sx, sy, sz)
        if r ~= nil then
            table.insert(boats.travelParts, r)
        end
        if boats.travel == nil then
            boats.travel = r
        end
    end

    -- some parts of the boat
    local backL = E_MODEL_JRB_SHIP_BACK_LEFT_PART
    local backR = E_MODEL_JRB_SHIP_BACK_RIGHT_PART
    if backL ~= nil then
        local p = spawn_jrb_ship_part(backL, bx - halfSep, by, bz - 40, yaw, sx, sy, sz)
        if p ~= nil then table.insert(boats.travelParts, p) end
    end
    if backR ~= nil then
        local p = spawn_jrb_ship_part(backR, bx + halfSep, by, bz - 40, yaw, sx, sy, sz)
        if p ~= nil then table.insert(boats.travelParts, p) end
    end

    -- Fallback if no ship spawns correctly
    if boats.travel == nil then
        local fb = E_MODEL_WOODEN_POST
        if fb == nil then fb = E_MODEL_METAL_BOX end
        boats.travel = spawn_jrb_ship_part(fb, bx, by + 10, bz, yaw, 2.5, 1.5, 3.5)
    end

    -- Invisible solid collision for the CG travel boat, covering the measured
    -- standable region (same invisible metal/wood pads as JRB/DDD):
    --   from x:2532, y:-396, z:3610  to  x:4391, y:-880, z:3708
    boats.travelCols = {}
    local xmin, xmax = 2532, 4391
    local ymin, ymax = -880, -396
    local zmin, zmax = 3610, 3708
    local zmid = (zmin + zmax) * 0.5
    -- Metal box is ~150 units at scale 1. Step along X so pads overlap solidly.
    local xStep = 200
    local zSpan = math.max(80, zmax - zmin)
    local zScale = zSpan / 150 + 0.35
    -- Walkable top deck near y = -396, plus lower fill toward y = -880
    local yLevels = {
        {y = -396 - 50, sy = 0.70}, -- top deck surface
        {y = -560,      sy = 1.10}, -- mid fill
        {y = -720,      sy = 1.10}, -- lower fill
        {y = -860,      sy = 0.70}, -- bottom
    }
    for x = xmin, xmax, xStep do
        for yi = 1, #yLevels do
            local yl = yLevels[yi]
            local col = spawn_boat_collision_pad(x, yl.y, zmid, 1.55, yl.sy, zScale)
            if col ~= nil then
                if col.header ~= nil and col.header.gfx ~= nil and col.header.gfx.node ~= nil
                    and GRAPH_RENDER_INVISIBLE ~= nil then
                    col.header.gfx.node.flags = col.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
                end
                table.insert(boats.travelCols, col)
            end
        end
        -- Extra pads near the Z edges so the thin Z range stays solid
        local colA = spawn_boat_collision_pad(x, -396 - 50, zmin + 20, 1.55, 0.70, 0.90)
        local colB = spawn_boat_collision_pad(x, -396 - 50, zmax - 20, 1.55, 0.70, 0.90)
        for _, col in ipairs({colA, colB}) do
            if col ~= nil then
                if col.header ~= nil and col.header.gfx ~= nil and col.header.gfx.node ~= nil
                    and GRAPH_RENDER_INVISIBLE ~= nil then
                    col.header.gfx.node.flags = col.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
                end
                table.insert(boats.travelCols, col)
            end
        end
    end

    boats.travelLevel = level
end

function spawn_ddd_boat()
    -- Boat is spawned inside spawn_shop_stall for each DDD bait shop.
    -- Nothing else to do here; shops are refreshed from mario_update.
end

-- JRB custom dock boat (Boat_geo), independent of shops
local JRB_CUSTOM_BOAT = {
    x = -2450.67,
    y = 944,
    z = 5204,
    yaw = 0x4000,
}

function spawn_jrb_custom_boat()
    local level = get_current_level()
    if level ~= LEVEL_JRB then
        clear_jrb_boat()
        return
    end

    if travel_boat_is_valid(boats.jrb) and boats.jrbLevel == level then
        return
    end

    clear_jrb_boat()

    local bx = JRB_CUSTOM_BOAT.x
    local by = JRB_CUSTOM_BOAT.y
    local bz = JRB_CUSTOM_BOAT.z
    local yaw = JRB_CUSTOM_BOAT.yaw

    -- Invisible solid deck / hull collision (same footprint style as DDD)
    local d1 = spawn_boat_collision_pad(bx, by, bz, 1.6, 0.46, 3.2)
    local d2 = spawn_boat_collision_pad(bx + 110, by, bz, 1.8, 0.55, 3.6)
    local d3 = spawn_boat_collision_pad(bx - 105, by, bz, 1.6, 0.55, 3.6)
    if d1 ~= nil then table.insert(boats.jrbCols, d1) end
    if d2 ~= nil then table.insert(boats.jrbCols, d2) end
    if d3 ~= nil then table.insert(boats.jrbCols, d3) end

    local colPads = {
        {0, 12, 0, 5.6, 1.2, 7.2},
        {0, 12, 145, 5.0, 1.2, 3.2},
        {0, 12, -145, 5.0, 1.2, 3.2},
        {165, 12, 0, 2.4, 1.2, 6.2},
        {-165, 12, 0, 2.4, 1.2, 6.2},
        {120, 12, 115, 2.6, 1.2, 3.0},
        {-120, 12, 115, 2.6, 1.2, 3.0},
        {120, 12, -115, 2.6, 1.2, 3.0},
        {-120, 12, -115, 2.6, 1.2, 3.0},
    }
    for i = 1, #colPads do
        local p = colPads[i]
        local col = spawn_boat_collision_pad(bx + p[1], by + p[2], bz + p[3], p[4], p[5], p[6])
        if col ~= nil then
            table.insert(boats.jrbCols, col)
        end
    end

    -- Step up onto the deck
    local stepModel = E_MODEL_BREAKABLE_BOX_SMALL
    if stepModel == nil then stepModel = E_MODEL_METAL_BOX end
    if stepModel == nil then stepModel = E_MODEL_BREAKABLE_BOX end
    if stepModel ~= nil then
        local stepX, stepY, stepZ = bx + 330, by - 12, bz + 145
        -- Solid step only (kept in jrbCols so shop clears cannot delete it)
        local step = spawn_boat_collision_pad(stepX, stepY + 8, stepZ, 1.05, 0.7, 1.05)
        if step ~= nil then table.insert(boats.jrbCols, step) end
        local step2 = spawn_boat_collision_pad(stepX, stepY - 4, stepZ, 1.2, 0.55, 1.2)
        if step2 ~= nil then table.insert(boats.jrbCols, step2) end
    end

    -- Custom boat mesh (Boat_geo)
    local bm = load_boat_model()
    local scx, scy, scz = 4.4, 2.4, 2.8

    local bhv = id_bhvDDDBoatIdle
    if bhv == nil then
        bhv = id_bhvStaticObject
    end
    if bhv == nil then
        bhv = id_bhvBreakableBox
    end
    if bhv == nil then
        return
    end

    local hull = spawn_non_sync_object(bhv, bm, bx, by + 30, bz, function(obj)
        obj.oFaceAngleYaw = yaw
        obj.oMoveAngleYaw = yaw
        if obj.header ~= nil and obj.header.gfx ~= nil then
            obj.header.gfx.scale.x = scx
            obj.header.gfx.scale.y = scy
            obj.header.gfx.scale.z = scz
        end
    end)
    if hull ~= nil then
        hull.oPosX = bx
        hull.oPosY = by + 30
        hull.oPosZ = bz
        hull.oHomeX = bx
        hull.oHomeY = by + 30
        hull.oHomeZ = bz
        hull.oFaceAngleYaw = yaw
        hull.oMoveAngleYaw = yaw
        hull.oFaceAnglePitch = 0x400
        hull.oMoveAnglePitch = 0x400
        hull.oFaceAngleRoll = 0
        hull.oMoveAngleRoll = 0
        if hull.header ~= nil and hull.header.gfx ~= nil then
            hull.header.gfx.scale.x = scx
            hull.header.gfx.scale.y = scy
            hull.header.gfx.scale.z = scz
        end
        boats.jrb = hull
        boats.jrbLevel = LEVEL_JRB
    end
end

function open_travel_menu()
    boats.menuOpen = true
    boats.index = 1
    ui.showInventory = false
    ui.showFishMap = false
end

function close_travel_menu()
    boats.menuOpen = false
end

function apply_pending_safe_spawn(m)
    if not pendingTravel.active or m == nil then
        return
    end
    local level = get_current_level()
    if level ~= pendingTravel.level then
        return
    end

    -- TTC and RR should use the course's native spawn. Their course cameras and
    -- spawn objects are initialized by the level warp itself; forcing Mario to a
    -- hand-authored coordinate during that transition can leave him suspended in
    -- the sky or lock the camera.
    if level == LEVEL_TTC or level == LEVEL_RR then
        pendingTravel.active = false
        return
    end

    if pendingTravel.frames > 0 then
        pendingTravel.frames = pendingTravel.frames - 1
        return
    end

    local x = pendingTravel.x
    local y = pendingTravel.y
    local z = pendingTravel.z

    if find_floor_height ~= nil then
        local fh = find_floor_height(x, y + 800, z)
        if fh ~= nil and fh > -200 and fh < 20000 then
            y = fh + 50
        end
    end

    m.pos.x = x
    m.pos.y = y
    m.pos.z = z
    m.vel.x = 0
    m.vel.y = 0
    m.vel.z = 0
    m.forwardVel = 0
    if m.peakHeight ~= nil then
        m.peakHeight = y
    end
    if m.faceAngle ~= nil then
        m.faceAngle.y = pendingTravel.yaw
    end
    if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil then
        m.marioObj.header.gfx.pos.x = x
        m.marioObj.header.gfx.pos.y = y
        m.marioObj.header.gfx.pos.z = z
        if m.marioObj.header.gfx.angle ~= nil then
            m.marioObj.header.gfx.angle.y = pendingTravel.yaw
        end
    end
    if set_mario_action ~= nil and ACT_IDLE ~= nil then
        set_mario_action(m, ACT_IDLE, 0)
    end

    if m.area ~= nil and m.area.camera ~= nil then
        m.area.camera.cutscene = 0
        if reset_camera ~= nil then
            reset_camera(m.area.camera)
        end
    end

    pendingTravel.active = false
end


function update_travel_boat(m, ctrl)
    if boats.cooldown > 0 then boats.cooldown = boats.cooldown - 1 end
    spawn_travel_boat()
    spawn_ddd_boat()
    spawn_jrb_custom_boat()
    update_ddd_boat_collision()

    if boats.menuOpen then
        if (ctrl.buttonPressed & U_JPAD) ~= 0 then
            boats.index = boats.index - 1
            if boats.index < 1 then boats.index = #TRAVEL_DESTINATIONS end
        elseif (ctrl.buttonPressed & D_JPAD) ~= 0 then
            boats.index = boats.index + 1
            if boats.index > #TRAVEL_DESTINATIONS then boats.index = 1 end
        elseif (ctrl.buttonPressed & B_BUTTON) ~= 0 then
            close_travel_menu()
        elseif (ctrl.buttonPressed & A_BUTTON) ~= 0 then
            local dst = TRAVEL_DESTINATIONS[boats.index]
            close_travel_menu()
            boats.cooldown = 30
            if dst ~= nil and warp_to_level ~= nil then
                -- Guard the first part of the destination load. Do not touch
                -- Mario, the camera, or custom stage objects while the vanilla
                -- course is still initializing.
                -- TTC is safest when entered exactly like a normal course
                -- selection. Do not install a long Lua-side guard for TTC;
                -- blocking this hook during the native TTC handoff can make
                -- Mario appear frozen even though the level loaded.
                if dst.level == LEVEL_TTC or dst.level == LEVEL_RR then
                    -- Keep a marker only so on_level_init knows this is a custom
                    -- boat transition. The Mario update hook never blocks TTC/RR.
                    travelWarpGuard.active = true
                    travelWarpGuard.level = dst.level
                    travelWarpGuard.frames = 0
                else
                    travelWarpGuard.active = true
                    travelWarpGuard.level = dst.level
                    travelWarpGuard.frames = 45
                end

                pendingTravel.active = true
                pendingTravel.level = dst.level
                pendingTravel.area = dst.area or 1
                if dst.level == LEVEL_TTC or dst.level == LEVEL_RR then
                    -- Let TTC/RR use their native course spawn/camera. No custom
                    -- position is applied after the warp.
                    pendingTravel.frames = 0
                elseif dst.level == LEVEL_DDD then
                    pendingTravel.frames = 25
                elseif dst.level == LEVEL_BOB or dst.level == LEVEL_JRB then
                    pendingTravel.frames = 45
                else
                    pendingTravel.frames = 10
                end
                pendingTravel.x = dst.sx or 0
                pendingTravel.y = dst.sy or 0
                pendingTravel.z = dst.sz or 0
                pendingTravel.yaw = dst.yaw or 0
                warp_to_level(dst.level, dst.area or 1, dst.act or 1)
            else
                djui_chat_message_create("Travel warp is unavailable.")
            end
        end
        return
    end

    -- Open stage menu when near the Castle Grounds boat
    if get_current_level() == LEVEL_CASTLE_GROUNDS and travel_boat_is_valid(boats.travel) and boats.cooldown <= 0 then
        local dx = m.pos.x - boats.travel.oPosX
        local dy = m.pos.y - boats.travel.oPosY
        local dz = m.pos.z - boats.travel.oPosZ
        -- Wide radius so you can board from the shore
        if (dx * dx + dy * dy + dz * dz) <= (500 * 900) then
            if (ctrl.buttonPressed & A_BUTTON) ~= 0 then
                open_travel_menu()
            end
        end
    end
end

-- Custom fishable zones + visual water surfaces
local CUSTOM_SPOTS = {
        {level = LEVEL_BOB, name = "Bridge Pool", x1 = -3400, x2 = -2000, y1 = -80, y2 = 520, z1 = 3000, z2 = 4400, waterY = 45},
        {level = LEVEL_BOB, name = "Mud Lake",    x1 = -2900,  x2 = 1800,  y1 = -480, y2 = 650, z1 = -800, z2 = 1600, waterY = 55},
        {level = LEVEL_DDD, name = "Docks Water", x1 = -4000, x2 = 4500, y1 = -400, y2 = 500, z1 = -5500, z2 = 500, waterY = 20},
        -- Custom fishing spots
        {level = LEVEL_DDD, name = "Bait Shop Boat", x1 = 2800, x2 = 3800, y1 = -50, y2 = 350, z1 = -2800, z2 = -1800, waterY = 50},
        {level = LEVEL_DDD, name = "Boat Slip",   x1 = 1500, x2 = 3800, y1 = -100, y2 = 400, z1 = -3500, z2 = -1500, waterY = 40},
        -- JRB custom Boat_geo dock: fishable platform + nearby water (JRB / general pool only)
        {level = LEVEL_JRB, name = "JRB Custom Boat Dock",
            x1 = -2900, x2 = -2000, y1 = 800, y2 = 1200, z1 = 4800, z2 = 5600, waterY = 900},
        {level = LEVEL_CASTLE_GROUNDS, name = "", x1 = -6219, x2 = -5419, y1 = 400, y2 = 700, z1 = -4674, z2 = -3874, waterY = 543},
        {level = LEVEL_CCM, name = "Penguin Pond", x1 = 2500, x2 = 4600, y1 = -5200, y2 = -4200, z1 = 3500, z2 = 5600, waterY = -4600},

        -- Peach's Secret Slide edge pools
                {level = LEVEL_PSS, name = "Slide Pool Start",
        x1 = 5000, x2 = 6200, y1 = 6000, y2 = 6800, z1 = -6800, z2 = -5800, waterY = 6145},
        {level = LEVEL_PSS, name = "Slide Pool Upper",
        x1 = -500, x2 = 2800, y1 = 5400, y2 = 6300, z1 = -6000, z2 = -5200, waterY = 5600},
        {level = LEVEL_PSS, name = "Slide Pool Mid",
        x1 = 1200, x2 = 2600, y1 = -2200, y2 = -800, z1 = -2200, z2 = 2000, waterY = -1450},
        {level = LEVEL_PSS, name = "Slide Pool Lower",
        x1 = 3200, x2 = 5800, y1 = -800, y2 = 200, z1 = 2200, z2 = 5000, waterY = -200},
        {level = LEVEL_PSS, name = "Slide Pool End",
        x1 = -7000, x2 = -5600, y1 = -4800, y2 = -3800, z1 = 5000, z2 = 6600, waterY = -4220},

        -- Lethal Lava Land edges
                {level = LEVEL_LLL, name = "Lava Basin",
        x1 = -6500, x2 = 6500, y1 = -80, y2 = 420, z1 = -6500, z2 = 6500, waterY = 8},
        {level = LEVEL_LLL, name = "Mr I Lava Edge",
        x1 = -4000, x2 = -2000, y1 = 50, y2 = 450, z1 = 2800, z2 = 4200, waterY = 10},

    -- Tower of the Wing Cap cloud pool
    {level = LEVEL_TOTWC, name = "Cloud Pool",
        x1 = -900, x2 = -120, y1 = -2200, y2 = -1850, z1 = -550, z2 = 550, waterY = -2035},
    {level = LEVEL_TTC, name = "Clock Pool",
        x1 = 900, x2 = 1900, y1 = -5100, y2 = -4200, z1 = -1100, z2 = -100, waterY = -4850},
    {level = LEVEL_RR, name = "Rainbow Pool",
        x1 = 2100, x2 = 3100, y1 = -2200, y2 = -1500, z1 = 400, z2 = 1400, waterY = -1830},

    -- Tall Tall Mountain stream / lower water (Hollowfin territory)
    {level = LEVEL_TTM, name = "Mountain Stream",
        x1 = -2500, x2 = 2500, y1 = -500, y2 = 800, z1 = -2500, z2 = 2500, waterY = 100},

    -- Tiny-Huge Island shores
        {level = LEVEL_THI, area = 1, name = "THI Huge North Shore",
        x1 = -6500, x2 = 6500, y1 = 800, y2 = 1600, z1 = 2500, z2 = 7500, waterY = 1024},
    {level = LEVEL_THI, area = 1, name = "THI Huge South Shore",
        x1 = -6500, x2 = 6500, y1 = 800, y2 = 1600, z1 = -7500, z2 = -2500, waterY = 1024},
    {level = LEVEL_THI, area = 1, name = "THI Huge East Shore",
        x1 = 2500, x2 = 7500, y1 = 800, y2 = 1600, z1 = -6500, z2 = 6500, waterY = 1024},
    {level = LEVEL_THI, area = 1, name = "THI Huge West Shore",
        x1 = -7500, x2 = -2500, y1 = 800, y2 = 1600, z1 = -6500, z2 = 6500, waterY = 1024},
    {level = LEVEL_THI, area = 1, name = "THI Huge Cove",
        x1 = -2000, x2 = 2000, y1 = 900, y2 = 1500, z1 = -500, z2 = 2500, waterY = 1024},
        {level = LEVEL_THI, area = 2, name = "THI Tiny North Shore",
        x1 = -2500, x2 = 2500, y1 = 800, y2 = 1600, z1 = 800, z2 = 3200, waterY = 1024},
    {level = LEVEL_THI, area = 2, name = "THI Tiny South Shore",
        x1 = -2500, x2 = 2500, y1 = 800, y2 = 1600, z1 = -3200, z2 = -800, waterY = 1024},
    {level = LEVEL_THI, area = 2, name = "THI Tiny East Shore",
        x1 = 800, x2 = 3200, y1 = 800, y2 = 1600, z1 = -2500, z2 = 2500, waterY = 1024},
    {level = LEVEL_THI, area = 2, name = "THI Tiny West Shore",
        x1 = -3200, x2 = -800, y1 = 800, y2 = 1600, z1 = -2500, z2 = 2500, waterY = 1024},
}

lake = { decor = {}, models = {}, level = -1 }


