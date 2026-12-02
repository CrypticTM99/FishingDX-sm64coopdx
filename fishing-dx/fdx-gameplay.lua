-- FDX gameplay: candy, bubba, rod/bobber visuals, shop spawn, combat helpers
function spawn_candy_drop(x, y, z, kind, vx, vy, vz)
    if not cm_candy then return end
    if vis.candyDrops == nil then vis.candyDrops = {} end
    while #vis.candyDrops >= CANDY_DROP_MAX do
        local old = vis.candyDrops[1]
        if old ~= nil and old.obj ~= nil then
            pcall(obj_mark_for_deletion, old.obj)
        end
        table.remove(vis.candyDrops, 1)
    end
    local model = load_candy_model_by_kind(kind or "A")
    if model == nil then return end
    local sc = CANDY_SCALE
    local o = make_fish_toss_object(model, x, y, z, sc, sc, sc)
    if o == nil then return end
    o.oFaceAngleYaw = math.random(0, 0xFFFF)
    table.insert(vis.candyDrops, {
        obj = o, vx = vx or 0, vy = vy or 18, vz = vz or 0,
        airborne = true, life = 900, kind = kind or "A", scale = {sc, sc, sc},
    })
end

function spawn_candy_burst(m, count, force)
    if not cm_candy or m == nil then return end
    local x, y, z = m.pos.x, m.pos.y + 60, m.pos.z
    if vis.bobberObj ~= nil then
        x = vis.bobberObj.oPosX
        y = vis.bobberObj.oPosY + 30
        z = vis.bobberObj.oPosZ
    end
    local n = count or 3
    local f = force or 10
    for i = 1, n do
        local ang = math.random() * math.pi * 2
        local spd = f + math.random() * f
        local kinds = {"A", "B", "C"}
        spawn_candy_drop(x, y, z, kinds[math.random(1, 3)], math.cos(ang) * spd, 14 + math.random() * 12, math.sin(ang) * spd)
    end
end

function update_candy_drops(m)
    if not cm_candy then return end
    if vis.candyDrops == nil then vis.candyDrops = {} end
    local i = 1
    while i <= #vis.candyDrops do
        local e = vis.candyDrops[i]
        local o = e.obj
        if o == nil or not obj_is_alive(o) then
            table.remove(vis.candyDrops, i)
        else
            e.life = (e.life or 900) - 1
            if e.life <= 0 then
                pcall(obj_mark_for_deletion, o)
                table.remove(vis.candyDrops, i)
            else
                if e.airborne then
                    e.vy = e.vy - FISH_TOSS_GRAVITY
                    o.oPosX = o.oPosX + e.vx
                    o.oPosY = o.oPosY + e.vy
                    o.oPosZ = o.oPosZ + e.vz
                    o.oFaceAngleYaw = (o.oFaceAngleYaw + 0x600) % 0x10000
                    local fy = fish_toss_floor_y(o.oPosX, o.oPosY, o.oPosZ)
                    if o.oPosY <= fy + 8 then
                        o.oPosY = fy + 8
                        if e.vy < -6 then
                            e.vy = -e.vy * 0.35
                            e.vx = e.vx * 0.5
                            e.vz = e.vz * 0.5
                        else
                            e.airborne = false
                            e.vx, e.vy, e.vz = 0, 0, 0
                        end
                    end
                end
                if e.scale ~= nil then
                    safe_set_scale(o, e.scale[1], e.scale[2], e.scale[3])
                end
                safe_set_invisible(o, false)
                o.oOpacity = 255
                i = i + 1
            end
        end
    end
    if m == nil then return end
    local j = 1
    while j <= #vis.candyDrops do
        local e = vis.candyDrops[j]
        local o = e.obj
        if o ~= nil and obj_is_alive(o) and not e.airborne then
            local dx = o.oPosX - m.pos.x
            local dy = o.oPosY - m.pos.y
            local dz = o.oPosZ - m.pos.z
            if dx * dx + dy * dy + dz * dz <= CANDY_PICKUP_DIST * CANDY_PICKUP_DIST then
                local pst = ensure_sync()
                if pst ~= nil then
                    local add = 5
                    if e.kind == "B" then add = 8 end
                    if e.kind == "C" then add = 12 end
                    pst.wallet = (pst.wallet or 0) + add
                    local mx = get_max_coins()
                    if pst.wallet > mx then pst.wallet = mx end
                    queue_save()
                end
                sfx(SOUND_GENERAL_COIN, m)
                pcall(obj_mark_for_deletion, o)
                table.remove(vis.candyDrops, j)
            else
                j = j + 1
            end
        else
            j = j + 1
        end
    end
end

function spawn_fish_ragdoll_toss(m)
    if m == nil then return end
    if vis.fishRagdolls == nil then vis.fishRagdolls = {} end

    while #vis.fishRagdolls >= FISH_TOSS_MAX do
        destroy_fish_toss(vis.fishRagdolls[1])
        table.remove(vis.fishRagdolls, 1)
    end

    local pst = gPlayerSyncTable[0]
    local caughtId = 0
    if pst ~= nil then caughtId = pst.caughtId or 0 end
    local model, sx, sy, sz = get_catch_fish_visual(caughtId)
    if model == nil then model = E_MODEL_FISH end
    if sx == nil then sx, sy, sz = 1.4, 1.4, 1.4 end

    local sx0, sy0, sz0 = m.pos.x, m.pos.y, m.pos.z
    if vis.bobberObj ~= nil and obj_is_alive(vis.bobberObj) then
        sx0 = vis.bobberObj.oPosX
        sy0 = vis.bobberObj.oPosY + 20
        sz0 = vis.bobberObj.oPosZ
    elseif vis.fishObj ~= nil and obj_is_alive(vis.fishObj) then
        sx0 = vis.fishObj.oPosX
        sy0 = vis.fishObj.oPosY + 20
        sz0 = vis.fishObj.oPosZ
    else
        local yaw = m.faceAngle.y
        sx0 = m.pos.x + sins(yaw) * 120
        sy0 = m.pos.y + 40
        sz0 = m.pos.z + coss(yaw) * 120
        local wy = get_fishing_water_y(m)
        if wy ~= nil then sy0 = wy + 30 end
    end

    local yaw = m.faceAngle.y
    local tx = m.pos.x + sins(yaw) * 40
    local ty = m.pos.y + 20
    local tz = m.pos.z + coss(yaw) * 40

    local dx = tx - sx0
    local dy = ty - sy0
    local dz = tz - sz0
    local dist = math.sqrt(dx * dx + dz * dz)
    if dist < 1 then dist = 1 end

    local flightFrames = 28
    local vx = dx / flightFrames
    local vz = dz / flightFrames
    local vy = (dy / flightFrames) + (FISH_TOSS_GRAVITY * flightFrames * 0.45)
    if vy < 12 then vy = 12 end
    if vy > 36 then vy = 36 end

    local o = make_fish_toss_object(model, sx0, sy0, sz0, sx, sy, sz)
    if o == nil then return end

    o.oFaceAngleYaw = math.random(0, 0xFFFF)
    o.oFaceAnglePitch = math.random(-0x2000, 0x2000)
    o.oFaceAngleRoll = math.random(-0x2000, 0x2000)

    local entry = {
        obj = o,
        vx = vx,
        vy = vy,
        vz = vz,
        angVelYaw = math.random(-0x600, 0x600),
        angVelPitch = math.random(-0x800, 0x800),
        angVelRoll = math.random(-0x700, 0x700),
        airborne = true,
        life = FISH_TOSS_LIFETIME,
        scale = {sx, sy, sz},
        catchName = (ui.lastCaught and ui.lastCaught.name) or "Fish",
        model = model,
        caughtId = caughtId,
    }
    table.insert(vis.fishRagdolls, entry)
    if cm_candy then
        spawn_candy_burst(m, 2, 7)
    end
end

local function attach_held_fish_to_mario(m, o, scale)
    if m == nil or o == nil then return end
    local gx = m.pos.x
    local gy = m.pos.y + 90
    local gz = m.pos.z
    local yaw = m.faceAngle.y
    -- hold out in front of the chest / hands
    gx = gx + sins(yaw) * 45
    gz = gz + coss(yaw) * 45
    if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil and m.marioObj.header.gfx.pos ~= nil then
        gx = m.marioObj.header.gfx.pos.x + sins(yaw) * 45
        gy = m.marioObj.header.gfx.pos.y + 90
        gz = m.marioObj.header.gfx.pos.z + coss(yaw) * 45
    end
    o.oPosX = gx
    o.oPosY = gy
    o.oPosZ = gz
    o.oFaceAngleYaw = yaw + 0x4000
    o.oMoveAngleYaw = o.oFaceAngleYaw
    o.oFaceAnglePitch = 0x1800
    o.oFaceAngleRoll = 0
    o.oOpacity = 255
    if scale ~= nil then
        safe_set_scale(o, scale[1], scale[2], scale[3])
    end
    safe_set_invisible(o, false)
end

function pickup_fish_toss(m, entry)
    if m == nil or entry == nil or entry.obj == nil then return false end
    if vis.heldFish ~= nil then
        -- already holding one; drop/toss the old one first isn't needed - block pickup
        return false
    end
    local o = entry.obj
    -- remove from world list without deleting the object
    entry.obj = nil
    for i = #vis.fishRagdolls, 1, -1 do
        if vis.fishRagdolls[i] == entry then
            table.remove(vis.fishRagdolls, i)
            break
        end
    end
    vis.heldFish = {
        obj = o,
        scale = entry.scale or {1.4, 1.4, 1.4},
        catchName = entry.catchName or "Fish",
        model = entry.model,
        caughtId = entry.caughtId or 0,
    }
    attach_held_fish_to_mario(m, o, vis.heldFish.scale)
    sfx(SOUND_GENERAL_COIN, m)
    djui_chat_message_create(string.format("Holding %s! Press B to toss.", vis.heldFish.catchName))
    return true
end

function toss_held_fish(m)
    if m == nil or vis.heldFish == nil or vis.heldFish.obj == nil then return false end
    local o = vis.heldFish.obj
    local scale = vis.heldFish.scale or {1.4, 1.4, 1.4}
    local name = vis.heldFish.catchName or "Fish"
    local model = vis.heldFish.model
    local caughtId = vis.heldFish.caughtId or 0

    local yaw = m.faceAngle.y
    local power = 18
    if m.forwardVel ~= nil and m.forwardVel > 10 then
        power = power + math.min(12, m.forwardVel * 0.35)
    end
    local vx = sins(yaw) * power
    local vz = coss(yaw) * power
    local vy = 16

    -- start from current held position
    local sx0, sy0, sz0 = o.oPosX, o.oPosY, o.oPosZ

    vis.heldFish = nil

    if vis.fishRagdolls == nil then vis.fishRagdolls = {} end
    while #vis.fishRagdolls >= FISH_TOSS_MAX do
        destroy_fish_toss(vis.fishRagdolls[1])
        table.remove(vis.fishRagdolls, 1)
    end

    local entry = {
        obj = o,
        vx = vx,
        vy = vy,
        vz = vz,
        angVelYaw = math.random(-0x800, 0x800),
        angVelPitch = math.random(-0xA00, 0xA00),
        angVelRoll = math.random(-0x900, 0x900),
        airborne = true,
        life = FISH_TOSS_LIFETIME,
        scale = scale,
        catchName = name,
        model = model,
        caughtId = caughtId,
    }
    table.insert(vis.fishRagdolls, entry)

    sfx(SOUND_ACTION_SPIN, m)
    djui_chat_message_create(string.format("Tossed %s!", name))
    return true
end

function update_fish_ragdolls(m)
    if vis == nil then return end
    if vis.fishRagdolls == nil then vis.fishRagdolls = {} end

    -- Update held fish (follow hands)
    if vis.heldFish ~= nil then
        local o = vis.heldFish.obj
        if o == nil or not obj_is_alive(o) then
            vis.heldFish = nil
        else
            attach_held_fish_to_mario(m, o, vis.heldFish.scale)
            o.oInteractType = 0
            o.oIntangibleTimer = -1
        end
    end

    -- Update airborne / grounded tossed fish
    local i = 1
    while i <= #vis.fishRagdolls do
        local e = vis.fishRagdolls[i]
        local o = e.obj
        if o == nil or not obj_is_alive(o) then
            table.remove(vis.fishRagdolls, i)
        else
            e.life = (e.life or FISH_TOSS_LIFETIME) - 1
            if e.life <= 0 then
                destroy_fish_toss(e)
                table.remove(vis.fishRagdolls, i)
            else
                if e.airborne then
                    e.vy = e.vy - FISH_TOSS_GRAVITY
                    o.oPosX = o.oPosX + e.vx
                    o.oPosY = o.oPosY + e.vy
                    o.oPosZ = o.oPosZ + e.vz
                    o.oFaceAngleYaw = (o.oFaceAngleYaw + (e.angVelYaw or 0)) % 0x10000
                    o.oFaceAnglePitch = (o.oFaceAnglePitch + (e.angVelPitch or 0)) % 0x10000
                    o.oFaceAngleRoll = (o.oFaceAngleRoll + (e.angVelRoll or 0)) % 0x10000
                    o.oMoveAngleYaw = o.oFaceAngleYaw

                    local floorY = fish_toss_floor_y(o.oPosX, o.oPosY, o.oPosZ)
                    local modelHalf = 18
                    if e.scale ~= nil and e.scale[2] ~= nil then
                        modelHalf = 12 * e.scale[2]
                    end
                    if o.oPosY <= floorY + modelHalf then
                        o.oPosY = floorY + modelHalf
                        if e.vy < -4 then
                            e.vy = -e.vy * FISH_TOSS_BOUNCE
                            e.vx = e.vx * 0.55
                            e.vz = e.vz * 0.55
                            e.angVelYaw = math.floor((e.angVelYaw or 0) * 0.5)
                            e.angVelPitch = math.floor((e.angVelPitch or 0) * 0.4)
                            e.angVelRoll = math.floor((e.angVelRoll or 0) * 0.4)
                        else
                            e.airborne = false
                            e.vx = 0
                            e.vy = 0
                            e.vz = 0
                            e.angVelYaw = 0
                            e.angVelPitch = 0
                            e.angVelRoll = 0
                            o.oFaceAnglePitch = math.floor(o.oFaceAnglePitch * 0.3)
                            o.oFaceAngleRoll = math.floor(o.oFaceAngleRoll * 0.3)
                        end
                    end
                else
                    local t = (FISH_TOSS_LIFETIME - e.life)
                    o.oFaceAnglePitch = math.floor(math.sin(t / 18) * 0x300)
                    o.oFaceAngleYaw = (o.oFaceAngleYaw + 0x20) % 0x10000
                end

                if e.scale ~= nil then
                    safe_set_scale(o, e.scale[1], e.scale[2], e.scale[3])
                end
                safe_set_invisible(o, false)
                o.oOpacity = 255
                o.oInteractType = 0
                o.oIntangibleTimer = -1
                i = i + 1
            end
        end
    end

    -- B: toss held fish, or pick up nearby grounded/airborne fish
    -- Only when not actively fishing (IDLE) so we don't steal cancel/shop B.
    if m == nil or m.controller == nil then return end
    local pressedB = (m.controller.buttonPressed & B_BUTTON) ~= 0
    if not pressedB then return end

    local pst = gPlayerSyncTable[0]
    local fishingBusy = false
    if pst ~= nil and pst.fishState ~= nil and pst.fishState ~= STATE.IDLE then
        fishingBusy = true
    end
    if fishingBusy then return end

    if vis.heldFish ~= nil then
        toss_held_fish(m)
        return
    end

    -- pick up nearest fish in range
    local bestI = nil
    local bestD2 = FISH_TOSS_PICKUP_DIST * FISH_TOSS_PICKUP_DIST
    for j = 1, #vis.fishRagdolls do
        local e = vis.fishRagdolls[j]
        local o = e.obj
        if o ~= nil and obj_is_alive(o) then
            local dx = o.oPosX - m.pos.x
            local dy = o.oPosY - m.pos.y
            local dz = o.oPosZ - m.pos.z
            local d2 = dx * dx + dy * dy + dz * dz
            if d2 <= bestD2 then
                bestD2 = d2
                bestI = j
            end
        end
    end
    if bestI ~= nil then
        pickup_fish_toss(m, vis.fishRagdolls[bestI])
    end
end


function spawn_hand_fish(m)
    destroy_hand_fish()
    if m == nil then return end

    local pst = gPlayerSyncTable[0]
    local caughtId = 0
    if pst ~= nil then caughtId = pst.caughtId or 0 end
    local model, _sx, _sy, _sz, sx, sy, sz = get_catch_fish_visual(caughtId)
    if model == nil then return end

    local gx = m.pos.x
    local gy = m.pos.y + 240
    local gz = m.pos.z
    if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil and m.marioObj.header.gfx.pos ~= nil then
        gx = m.marioObj.header.gfx.pos.x
        gy = m.marioObj.header.gfx.pos.y + 240
        gz = m.marioObj.header.gfx.pos.z
    end

    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    if bhv == nil then return end

    local ok, o = pcall(spawn_non_sync_object, bhv, model, gx, gy, gz, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oOpacity = 255
        safe_set_scale(obj, sx, sy, sz)
        safe_set_invisible(obj, false)
    end)
    if ok and o ~= nil then
        o.oPosX = gx
        o.oPosY = gy
        o.oPosZ = gz
        o.oOpacity = 255
        safe_set_scale(o, sx, sy, sz)
        safe_set_invisible(o, false)
        ui.handFishObj = o
        ui.handFishScale = {sx, sy, sz}
    end
end

function update_hand_fish(m)
    if m == nil then return end
    if ui.handFishObj == nil then
        spawn_hand_fish(m)
        if ui.handFishObj == nil then return end
    end
    if obj_is_alive ~= nil then
        local alive = true
        local ok, res = pcall(obj_is_alive, ui.handFishObj)
        if ok then alive = res end
        if not alive then
            ui.handFishObj = nil
            spawn_hand_fish(m)
            if ui.handFishObj == nil then return end
        end
    end

    local t = get_global_timer()
    local sc = ui.handFishScale or {1.0, 1.0, 1.0}
    local gx = m.pos.x
    local gy = m.pos.y + 240
    local gz = m.pos.z
    if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil and m.marioObj.header.gfx.pos ~= nil then
        gx = m.marioObj.header.gfx.pos.x
        gy = m.marioObj.header.gfx.pos.y + 240
        gz = m.marioObj.header.gfx.pos.z
    end
    gy = gy + math.sin(t / 8) * 12

    ui.handFishObj.oPosX = gx
    ui.handFishObj.oPosY = gy
    ui.handFishObj.oPosZ = gz
    ui.handFishObj.oFaceAngleYaw = (t * 0x400) % 0x10000
    ui.handFishObj.oMoveAngleYaw = ui.handFishObj.oFaceAngleYaw
    ui.handFishObj.oFaceAnglePitch = math.floor(math.sin(t / 12) * 0x800)
    ui.handFishObj.oOpacity = 255
    safe_set_scale(ui.handFishObj, sc[1], sc[2], sc[3])
    safe_set_invisible(ui.handFishObj, false)
end

function hide_mario_held_star(m)
    if m == nil then return end
    local function hide_obj(o)
        if o == nil then return end
        safe_set_invisible(o, true)
        safe_set_scale(o, 0.01, 0.01, 0.01)
    end
    hide_obj(m.heldObj)
    hide_obj(m.usedObj)
end

function suppress_nearby_star_objects(m)
    if m == nil or m.marioObj == nil then return end
    if obj_get_nearest_object_with_behavior_id == nil then return end

    local bhvList = {
        id_bhvCelebrationStar,
        id_bhvStar,
        id_bhvSpawnedStar,
    }
    for i = 1, #bhvList do
        local bhv = bhvList[i]
        if type(bhv) == "number" or type(bhv) == "userdata" then
            local ok, o = pcall(obj_get_nearest_object_with_behavior_id, m.marioObj, bhv)
            if ok and o ~= nil and o.oPosX ~= nil then
                local dx = (o.oPosX or 0) - m.pos.x
                local dy = (o.oPosY or 0) - m.pos.y
                local dz = (o.oPosZ or 0) - m.pos.z
                if (dx * dx + dy * dy + dz * dz) < (800 * 800) then
                    safe_set_invisible(o, true)
                    safe_set_scale(o, 0.01, 0.01, 0.01)
                    pcall(obj_mark_for_deletion, o)
                end
            end
        end
    end
end

function is_star_dance_action(action)
    if action == nil then return false end
    if ACT_STAR_DANCE_EXIT ~= nil and action == ACT_STAR_DANCE_EXIT then return true end
    if ACT_STAR_DANCE_NO_EXIT ~= nil and action == ACT_STAR_DANCE_NO_EXIT then return true end
    if ACT_STAR_DANCE_WATER ~= nil and action == ACT_STAR_DANCE_WATER then return true end
    return false
end



-- Bubba FATALITY stuff
-- When Bubba is caught: dialogue -> respawn -> charge -> jump -> end
-- -> grab -> toss -> Bubba returns spinning -> spin attack
-- This is mainly for fun, doesnt affect catch
------------------------------------------------------------------------
local BUBBA_ID = 8
local BUBBA_PHASE = {
    DIALOGUE = 1,
    RESPAWN = 2,
    CHARGE = 3,
    JUMP = 4,
    QTE = 5,
    GRAB = 6,
    TOSS = 7,          -- first toss + WAHOO
    SPIN_RETURN = 8,   -- Bubba comes back spinning
    SPIN_ATTACK = 9,   -- spinning attack into the player
    SUPER_TOSS = 10,   -- grabs and launches WAY up
    FALL_EXPLODE = 11, -- fall down, explode, fade to black
    FATALITY = 12,
    DONE = 13,
}

local BUBBA_DIALOG_TEXT = [[Heh heh... You thought
you caught ME?
Cute rod, small fry.
Bubba don't stay caught.
Now it's MY turn.]]
local BUBBA_DIALOG_ID = 1
if DIALOG_001 ~= nil then
    BUBBA_DIALOG_ID = DIALOG_001
elseif DIALOG_000 ~= nil then
    BUBBA_DIALOG_ID = DIALOG_000
end

local function bubba_setup_sm64_dialog()
    if smlua_text_utils_dialog_replace == nil then
        return false
    end
    -- unused, linesPerBox, leftOffset, width, text
    local ok = pcall(
        smlua_text_utils_dialog_replace,
        BUBBA_DIALOG_ID,
        1,
        2,
        95,
        200,
        BUBBA_DIALOG_TEXT
    )
    return ok == true or ok == nil
end

local function bubba_open_sm64_dialog()
    bubba_setup_sm64_dialog()
    if create_dialog_box ~= nil then
        pcall(create_dialog_box, BUBBA_DIALOG_ID)
        return true
    end
    return false
end

local function bubba_dialog_is_open()
    if get_dialog_id ~= nil then
        local ok, id = pcall(get_dialog_id)
        if ok and id ~= nil and id ~= -1 then
            return true
        end
    end
    if get_dialog_box_state ~= nil then
        local ok, st = pcall(get_dialog_box_state)
        -- 0 = closed in vanilla; anything else means animating/open
        if ok and st ~= nil and st ~= 0 then
            return true
        end
    end
    return false
end

local function bubba_close_sm64_dialog()
    if reset_dialog_render_state ~= nil then
        pcall(reset_dialog_render_state)
    end
    if smlua_text_utils_dialog_restore ~= nil then
        pcall(smlua_text_utils_dialog_restore, BUBBA_DIALOG_ID)
    end
end

function destroy_bubba_cutscene_obj()
    if ui.bubbaObj ~= nil then
        pcall(obj_mark_for_deletion, ui.bubbaObj)
        ui.bubbaObj = nil
    end
end

function spawn_bubba_actor(x, y, z)
    destroy_bubba_cutscene_obj()
    local model = E_MODEL_BUBBA
    if model == nil then model = E_MODEL_FISH end
    if model == nil then return nil end
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    if bhv == nil then return nil end
    local o = nil
    if spawn_non_sync_object ~= nil then
        local ok, obj = pcall(spawn_non_sync_object, bhv, model, x, y, z, nil)
        if ok then o = obj end
    elseif spawn_object ~= nil then
        local ok, obj = pcall(spawn_object, nil, model, bhv)
        if ok then o = obj end
    end
    if o == nil then return nil end
    o.oFlags = (OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
    o.oInteractType = 0
    o.oIntangibleTimer = -1
    o.oPosX = x
    o.oPosY = y
    o.oPosZ = z
    if o.header ~= nil and o.header.gfx ~= nil then
        o.header.gfx.scale.x = 0.75
        o.header.gfx.scale.y = 0.75
        o.header.gfx.scale.z = 0.75
    end
    ui.bubbaObj = o
    return o
end

function set_bubba_pos(x, y, z, yaw)
    local o = ui.bubbaObj
    if o == nil then return end
    o.oPosX = x
    o.oPosY = y
    o.oPosZ = z
    if yaw ~= nil and o.oFaceAngleYaw ~= nil then
        o.oFaceAngleYaw = yaw
    end
    if o.header ~= nil and o.header.gfx ~= nil and o.header.gfx.pos ~= nil then
        o.header.gfx.pos.x = x
        o.header.gfx.pos.y = y
        o.header.gfx.pos.z = z
        if yaw ~= nil and o.header.gfx.angle ~= nil then
            o.header.gfx.angle.y = yaw
        end
    end
end

function start_bubba_fatality(m)
    if m == nil then return end
    ui.bubbaActive = true
    ui.bubbaPhase = BUBBA_PHASE.DIALOGUE
    ui.bubbaTimer = 0
    ui.bubbaQteHits = 0
    ui.bubbaQteNeeded = 8
    ui.bubbaDialogue = ""
    ui.bubbaShake = 0
    ui.bubbaSlowmo = false
    ui.bubbaBlackout = 0
    ui.bubbaFatalityText = false
    ui.bubbaUsedNativeDialog = false
    ui.bubbaPlayerStart = {x = m.pos.x, y = m.pos.y, z = m.pos.z, yaw = m.faceAngle.y}
    -- Spawn Bubba slightly in front of the player
    local yaw = m.faceAngle.y
    local sy, cy = 0, 1
    if sins ~= nil then sy = sins(yaw) end
    if coss ~= nil then cy = coss(yaw) end
    local bx = m.pos.x + sy * 120
    local by = m.pos.y + 40
    local bz = m.pos.z + cy * 120
    ui.bubbaSpawnPos = {x = bx, y = by, z = bz}
    spawn_bubba_actor(bx, by, bz)
    -- Face player
    set_bubba_pos(bx, by, bz, yaw + 0x8000)
    if set_mario_action ~= nil and ACT_IDLE ~= nil then
        pcall(set_mario_action, m, ACT_IDLE, 0)
    end
    m.forwardVel = 0
    m.vel.x = 0
    m.vel.y = 0
    m.vel.z = 0
    if m.freeze ~= nil then m.freeze = 1 end
    sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
        ui.bubbaUsedNativeDialog = bubba_open_sm64_dialog()
    if not ui.bubbaUsedNativeDialog then
                ui.bubbaDialogue = "Heh heh... You thought you caught ME?"
    end
end

function end_bubba_fatality(m)
    ui.bubbaActive = false
    ui.bubbaPhase = BUBBA_PHASE.DONE
    ui.bubbaTimer = 0
    ui.bubbaDialogue = ""
    ui.bubbaSlowmo = false
    ui.bubbaBlackout = 0
    ui.bubbaFatalityText = false
    ui.bubbaShake = 0
    bubba_close_sm64_dialog()
    destroy_bubba_cutscene_obj()
    if m ~= nil then
        if m.freeze ~= nil then m.freeze = 0 end
        if set_mario_action ~= nil and ACT_IDLE ~= nil then
            pcall(set_mario_action, m, ACT_IDLE, 0)
        end
        -- Soft recovery near start
        if ui.bubbaPlayerStart ~= nil then
            m.pos.x = ui.bubbaPlayerStart.x
            m.pos.y = ui.bubbaPlayerStart.y + 20
            m.pos.z = ui.bubbaPlayerStart.z
            m.vel.x = 0
            m.vel.y = 0
            m.vel.z = 0
            m.forwardVel = 0
        end
        if m.invincTimer ~= nil then
            m.invincTimer = 90
        end
    end
    -- Clean fishing state
    local pst = ensure_sync()
    if pst ~= nil then
        pst.fishState = STATE.IDLE
        pst.caughtId = 0
        pst.fishTimer = 0
    end
    ui.catchAnimFrames = 0
    ui.lockedPos = nil
    destroy_hand_fish()
    destroy_fishing_objects()
    djui_chat_message_create("Bubba swam off laughing... (you still got the catch logged)")
end

function update_bubba_fatality(m)
    if not ui.bubbaActive or m == nil then return end
    local ctrl = m.controller
    ui.bubbaTimer = (ui.bubbaTimer or 0) + 1
    local t = ui.bubbaTimer
    local phase = ui.bubbaPhase

    -- Keep player mostly locked unless we are flinging / spinning them
    local flingPhases = {
        [BUBBA_PHASE.GRAB] = true,
        [BUBBA_PHASE.TOSS] = true,
        [BUBBA_PHASE.SPIN_ATTACK] = true,
        [BUBBA_PHASE.SUPER_TOSS] = true,
        [BUBBA_PHASE.FALL_EXPLODE] = true,
    }
    if not flingPhases[phase] then
        m.forwardVel = 0
        if m.vel ~= nil then
            if phase < BUBBA_PHASE.GRAB then
                m.vel.x = 0
                m.vel.z = 0
                if m.vel.y > 0 then m.vel.y = 0 end
            end
        end
        if m.freeze ~= nil then m.freeze = 1 end
    end

    local start = ui.bubbaPlayerStart or {x = m.pos.x, y = m.pos.y, z = m.pos.z, yaw = m.faceAngle.y}
    local yaw = start.yaw or m.faceAngle.y
    local sy, cy = 0, 1
    if sins ~= nil then sy = sins(yaw) end
    if coss ~= nil then cy = coss(yaw) end

    if phase == BUBBA_PHASE.DIALOGUE then
                local bx = start.x + sy * 120
        local by = start.y + 40 + math.sin(t * 0.15) * 8
        local bz = start.z + cy * 120
        set_bubba_pos(bx, by, bz, yaw + 0x8000)

        local done = false
        if ui.bubbaUsedNativeDialog then
                        if t > 20 and not bubba_dialog_is_open() then
                done = true
            end
                        if t >= 600 then
                done = true
            end
        else
            -- Fallback timed HUD lines
            local fallback = {
                "Heh heh... You thought you caught ME?",
                "Cute rod, small fry.",
                "Bubba don't stay caught.",
                "Now it's MY turn.",
            }
            local lineIdx = math.floor((t - 1) / 70) + 1
            if lineIdx > #fallback then lineIdx = #fallback end
            ui.bubbaDialogue = fallback[lineIdx]
            if t == 1 or t == 71 or t == 141 or t == 211 then
                sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
            end
            if t >= 280 then
                done = true
            end
        end

        if done then
            bubba_close_sm64_dialog()
            ui.bubbaDialogue = ""
            ui.bubbaPhase = BUBBA_PHASE.RESPAWN
            ui.bubbaTimer = 0
            sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
        end

    elseif phase == BUBBA_PHASE.RESPAWN then
        -- Dive toward water in front of player
        local progress = math.min(1, t / 50)
        local bx = start.x + sy * (120 + progress * 180)
        local by = start.y + 40 - progress * 160
        local bz = start.z + cy * (120 + progress * 180)
        set_bubba_pos(bx, by, bz, yaw)
        if t == 10 then
            sfx(SOUND_ACTION_SWIM, m)
        end
        if t >= 55 then
            ui.bubbaPhase = BUBBA_PHASE.CHARGE
            ui.bubbaTimer = 0
            ui.bubbaDialogue = ""
            -- Place farther out in water for charge
            set_bubba_pos(start.x + sy * 320, start.y - 40, start.z + cy * 320, yaw + 0x8000)
        end

    elseif phase == BUBBA_PHASE.CHARGE then
        -- Charge toward player
        local progress = math.min(1, t / 40)
        local bx = start.x + sy * (320 - progress * 280)
        local by = start.y - 20 + progress * 50
        local bz = start.z + cy * (320 - progress * 280)
        set_bubba_pos(bx, by, bz, yaw + 0x8000)
        ui.bubbaShake = math.floor(progress * 6)
        if t == 5 then
            sfx(SOUND_GENERAL_PAINTING_EJECT, m)
        end
        if t >= 42 then
            ui.bubbaPhase = BUBBA_PHASE.JUMP
            ui.bubbaTimer = 0
            ui.bubbaDialogue = ""
        end

    elseif phase == BUBBA_PHASE.JUMP then
        -- Jump arc above player
        local progress = math.min(1, t / 35)
        local arc = math.sin(progress * math.pi) * 180
        local bx = start.x + sy * (40 - progress * 20)
        local by = start.y + 30 + arc
        local bz = start.z + cy * (40 - progress * 20)
        set_bubba_pos(bx, by, bz, yaw + 0x8000)
        if t == 1 then
            sfx(SOUND_ACTION_SPIN, m)
        end
        if t >= 38 then
            ui.bubbaPhase = BUBBA_PHASE.QTE
            ui.bubbaTimer = 0
            ui.bubbaQteHits = 0
            ui.bubbaDialogue = ""
            ui.bubbaSlowmo = true
        end

    elseif phase == BUBBA_PHASE.QTE then
        -- Slow-mo QTE: mash A
        ui.bubbaSlowmo = true
        set_bubba_pos(start.x + sy * 30, start.y + 70 + math.sin(t * 0.3) * 12, start.z + cy * 30, yaw + 0x8000)
        if ctrl ~= nil and (ctrl.buttonPressed & A_BUTTON) ~= 0 then
            ui.bubbaQteHits = (ui.bubbaQteHits or 0) + 1
            ui.bubbaShake = 8
            sfx(SOUND_ACTION_BONK, m)
        end
        -- Visual tension regardless of success (Bubba always wins)
        if t >= 90 or (ui.bubbaQteHits or 0) >= ui.bubbaQteNeeded then
            ui.bubbaPhase = BUBBA_PHASE.GRAB
            ui.bubbaTimer = 0
            ui.bubbaSlowmo = false
            ui.bubbaDialogue = ""
            sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
        end

    elseif phase == BUBBA_PHASE.GRAB then
        -- Ragdoll Mario around
        ui.bubbaDialogue = ""
        local swing = t * 0.35
        local radius = 90 + (t % 20)
        local ox = math.sin(swing) * radius
        local oz = math.cos(swing) * radius
        local oy = 40 + math.abs(math.sin(swing * 1.5)) * 80
        m.pos.x = start.x + ox
        m.pos.y = start.y + oy
        m.pos.z = start.z + oz
        m.vel.x = math.cos(swing) * 30
        m.vel.z = -math.sin(swing) * 30
        m.vel.y = math.cos(swing * 1.5) * 20
        m.forwardVel = 0
        if m.freeze ~= nil then m.freeze = 0 end
        -- Face along motion
        if m.faceAngle ~= nil then
            m.faceAngle.y = m.faceAngle.y + 0x800
        end
        set_bubba_pos(m.pos.x, m.pos.y + 50, m.pos.z, m.faceAngle.y)
        -- Knockback action for ragdoll feel
        if t == 1 or t == 20 or t == 40 then
            local act = ACT_BACKWARD_AIR_KB or ACT_SOFT_BACKWARD_GROUND_KB or ACT_FREEFALL
            if set_mario_action ~= nil and act ~= nil then
                pcall(set_mario_action, m, act, 0)
            end
            if play_character_sound ~= nil and CHAR_SOUND_UH ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_UH)
            elseif SOUND_MARIO_UH ~= nil then
                sfx(SOUND_MARIO_UH, m)
            end
        end
        ui.bubbaShake = 10
        if t >= 70 then
            ui.bubbaPhase = BUBBA_PHASE.TOSS
            ui.bubbaTimer = 0
            ui.bubbaDialogue = ""
        end

    elseif phase == BUBBA_PHASE.TOSS then
        -- First toss + WAHOO (player flies; Bubba waits, then returns)
        if t == 1 then
            m.vel.y = 70
            m.vel.x = sy * 28
            m.vel.z = cy * 28
            m.forwardVel = 28
            if m.freeze ~= nil then m.freeze = 0 end
            local act = ACT_FREEFALL or ACT_BACKWARD_AIR_KB
            if set_mario_action ~= nil and act ~= nil then
                pcall(set_mario_action, m, act, 0)
            end
            sfx(SOUND_ACTION_SPIN, m)
            set_bubba_pos(start.x + sy * 40, start.y + 20, start.z + cy * 40, yaw + 0x8000)
        end
        if t == 8 then
            if play_character_sound ~= nil and CHAR_SOUND_YAHOO ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_YAHOO)
            elseif SOUND_MARIO_YAHOO ~= nil then
                sfx(SOUND_MARIO_YAHOO, m)
            end
        end
        if t == 18 then
            if play_character_sound ~= nil and CHAR_SOUND_WAAAOOOW ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_WAAAOOOW)
            elseif SOUND_MARIO_WAAAOOOW ~= nil then
                sfx(SOUND_MARIO_WAAAOOOW, m)
            end
        end
        -- After WAHOO, Bubba comes back for the spinning finale
        if t >= 50 then
            ui.bubbaPhase = BUBBA_PHASE.SPIN_RETURN
            ui.bubbaTimer = 0
        end

    elseif phase == BUBBA_PHASE.SPIN_RETURN then
        -- Bubba dashes back toward the player from the side, spinning
        if m.freeze ~= nil then m.freeze = 0 end
        -- Softly pull player toward start so the attack can land
        if t == 1 then
            m.vel.y = math.min(m.vel.y or 0, 10)
            m.vel.x = (start.x - m.pos.x) * 0.08
            m.vel.z = (start.z - m.pos.z) * 0.08
            m.forwardVel = 0
            sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
        end
        local progress = math.min(1, t / 35)
        local spinYaw = yaw + math.floor(t * 0x1800)
        local radius = 220 - progress * 160
        local bx = start.x + math.sin(t * 0.55) * radius
        local bz = start.z + math.cos(t * 0.55) * radius
        local by = start.y + 30 + math.sin(t * 0.4) * 40
        set_bubba_pos(bx, by, bz, spinYaw)
        ui.bubbaShake = 4
        if t == 10 or t == 25 then
            sfx(SOUND_ACTION_SPIN, m)
        end
        if t >= 40 then
            ui.bubbaPhase = BUBBA_PHASE.SPIN_ATTACK
            ui.bubbaTimer = 0
        end

    elseif phase == BUBBA_PHASE.SPIN_ATTACK then
        -- Spinning attack into the player, then grab
        if m.freeze ~= nil then m.freeze = 0 end
        local progress = math.min(1, t / 28)
        local spinYaw = yaw + math.floor(t * 0x2000)
        -- Home in on current player position
        local bx = m.pos.x + (1 - progress) * math.sin(t * 0.8) * 120
        local bz = m.pos.z + (1 - progress) * math.cos(t * 0.8) * 120
        local by = m.pos.y + 40 + (1 - progress) * 60
        set_bubba_pos(bx, by, bz, spinYaw)
        ui.bubbaShake = 8 + math.floor(progress * 8)
        if t == 1 then
            sfx(SOUND_GENERAL_PAINTING_EJECT, m)
            local act = ACT_BACKWARD_AIR_KB or ACT_SOFT_BACKWARD_GROUND_KB or ACT_FREEFALL
            if set_mario_action ~= nil and act ~= nil then
                pcall(set_mario_action, m, act, 0)
            end
        end
        if t == 12 or t == 22 then
            sfx(SOUND_ACTION_SPIN, m)
            if play_character_sound ~= nil and CHAR_SOUND_UH ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_UH)
            end
        end
        -- On impact: brief hold / grab
        if t >= 28 then
            -- Snap Bubba onto player
            set_bubba_pos(m.pos.x, m.pos.y + 50, m.pos.z, spinYaw)
            ui.bubbaPhase = BUBBA_PHASE.SUPER_TOSS
            ui.bubbaTimer = 0
            sfx(SOUND_OBJ_BOO_LAUGH_LONG, m)
        end

    elseif phase == BUBBA_PHASE.SUPER_TOSS then
        -- Grab, spin a moment, then launch WAY up into the air
        if m.freeze ~= nil then m.freeze = 0 end
        if t < 20 then
            -- Spinning hold
            local swing = t * 0.6
            local ox = math.sin(swing) * 50
            local oz = math.cos(swing) * 50
            m.pos.x = start.x + ox
            m.pos.z = start.z + oz
            m.pos.y = start.y + 60 + math.abs(math.sin(swing)) * 30
            m.vel.x = 0
            m.vel.y = 0
            m.vel.z = 0
            m.forwardVel = 0
            if m.faceAngle ~= nil then
                m.faceAngle.y = m.faceAngle.y + 0x1000
            end
            set_bubba_pos(m.pos.x, m.pos.y + 45, m.pos.z, m.faceAngle.y)
            ui.bubbaShake = 10
            if t == 1 or t == 10 then
                sfx(SOUND_ACTION_SPIN, m)
            end
        elseif t == 20 then
            -- YEET into the stratosphere
            m.vel.y = 140
            m.vel.x = sy * 15
            m.vel.z = cy * 15
            m.forwardVel = 15
            local act = ACT_FREEFALL or ACT_BACKWARD_AIR_KB
            if set_mario_action ~= nil and act ~= nil then
                pcall(set_mario_action, m, act, 0)
            end
            sfx(SOUND_ACTION_SPIN, m)
            if play_character_sound ~= nil and CHAR_SOUND_WAAAOOOW ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_WAAAOOOW)
            elseif SOUND_MARIO_WAAAOOOW ~= nil then
                sfx(SOUND_MARIO_WAAAOOOW, m)
            end
            -- Bubba stays below laughing
            set_bubba_pos(start.x + sy * 30, start.y + 25, start.z + cy * 30, yaw + 0x8000)
            ui.bubbaShake = 14
        else
            -- Track flight; keep freefall action
            if t == 35 then
                if play_character_sound ~= nil and CHAR_SOUND_YAHOO ~= nil then
                    pcall(play_character_sound, m, CHAR_SOUND_YAHOO)
                end
            end
            -- After enough airtime, transition to fall+explode
            if t >= 70 then
                ui.bubbaPhase = BUBBA_PHASE.FALL_EXPLODE
                ui.bubbaTimer = 0
                ui.bubbaBlackout = 0
            end
        end

    elseif phase == BUBBA_PHASE.FALL_EXPLODE then
        -- Coming down hard, then explode and fade into FATALITY
        if m.freeze ~= nil then m.freeze = 0 end
        if t == 1 then
            -- Force a fast downward plunge if still high
            if (m.vel.y or 0) > -40 then
                m.vel.y = -55
            end
            m.vel.x = 0
            m.vel.z = 0
            m.forwardVel = 0
            local act = ACT_FREEFALL or ACT_BACKWARD_AIR_KB
            if set_mario_action ~= nil and act ~= nil then
                pcall(set_mario_action, m, act, 0)
            end
        end
        -- Gradual fade-in of black while falling / on impact
        local fade = math.min(255, math.floor(t * 4.5))
        ui.bubbaBlackout = fade
        ui.bubbaShake = 6

        -- Explode around impact window
        if t == 25 then
            if spawn_triangle_break_particles ~= nil then
                pcall(spawn_triangle_break_particles, 40, 138, 3.5, 4)
            end
            if set_mario_particle_flags ~= nil and PARTICLE_TRIANGLE ~= nil then
                pcall(set_mario_particle_flags, m, PARTICLE_TRIANGLE, false)
            end
            if SOUND_GENERAL_BOWSER_BOMB_EXPLOSION ~= nil then
                sfx(SOUND_GENERAL_BOWSER_BOMB_EXPLOSION, m)
            elseif SOUND_GENERAL_WALL_EXPLOSION ~= nil then
                sfx(SOUND_GENERAL_WALL_EXPLOSION, m)
            end
            if play_character_sound ~= nil and CHAR_SOUND_DYING ~= nil then
                pcall(play_character_sound, m, CHAR_SOUND_DYING)
            end
            m.vel.x = 0
            m.vel.y = 0
            m.vel.z = 0
            m.forwardVel = 0
            ui.bubbaShake = 18
            destroy_bubba_cutscene_obj()
        end

        -- Full black, then FATALITY text
        if t >= 55 then
            ui.bubbaPhase = BUBBA_PHASE.FATALITY
            ui.bubbaTimer = 0
            ui.bubbaBlackout = 255
            ui.bubbaFatalityText = true
        end

    elseif phase == BUBBA_PHASE.FATALITY then
        ui.bubbaBlackout = 255
        ui.bubbaFatalityText = true
        m.forwardVel = 0
        m.vel.x = 0
        m.vel.y = 0
        m.vel.z = 0
        if m.freeze ~= nil then m.freeze = 1 end
        if t >= 150 then
            end_bubba_fatality(m)
        end
    end
end

function draw_bubba_fatality_hud()
    if not ui.bubbaActive then return end
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    djui_hud_set_resolution(RESOLUTION_DJUI)
    djui_hud_set_font(FONT_MENU)

    -- Screen shake via offset rect noise is approximated with text jitter
    local shakeX = 0
    local shakeY = 0
    if (ui.bubbaShake or 0) > 0 then
        shakeX = (math.random() - 0.5) * ui.bubbaShake * 2
        shakeY = (math.random() - 0.5) * ui.bubbaShake * 2
        ui.bubbaShake = ui.bubbaShake - 1
    end

    -- Dialogue box
    if ui.bubbaDialogue ~= nil and ui.bubbaDialogue ~= "" and not ui.bubbaFatalityText then
        local bw = math.min(520, sw * 0.75)
        local bh = 70
        local bx = (sw - bw) * 0.5 + shakeX
        local by = sh * 0.72 + shakeY
        djui_hud_set_color(0, 0, 0, 200)
        djui_hud_render_rect(bx, by, bw, bh)
        djui_hud_set_color(255, 80, 60, 255)
        djui_hud_render_rect(bx, by, bw, 4)
        djui_hud_set_color(255, 220, 180, 255)
        local label = "BUBBA"
        local lw = djui_hud_measure_text(label) * 0.45
        djui_hud_print_text(label, bx + 14, by + 8, 0.45)
        djui_hud_set_color(255, 255, 255, 255)
        local scale = 0.48
        local tw = djui_hud_measure_text(ui.bubbaDialogue) * scale
        if tw > bw - 30 then scale = 0.38 end
        tw = djui_hud_measure_text(ui.bubbaDialogue) * scale
        djui_hud_print_text(ui.bubbaDialogue, bx + (bw - tw) * 0.5, by + 32, scale)
    end

    -- QTE prompt
    if ui.bubbaPhase == BUBBA_PHASE.QTE then
        local hits = ui.bubbaQteHits or 0
        local need = ui.bubbaQteNeeded or 8
        local msg = string.format("MASH A!  %d / %d", hits, need)
        local scale = 0.7
        local tw = djui_hud_measure_text(msg) * scale
        djui_hud_set_color(255, 255, 0, 255)
        djui_hud_print_text(msg, (sw - tw) * 0.5 + shakeX, sh * 0.35 + shakeY, scale)
    end

    -- Fade / blackout during fall-explode and FATALITY
    if (ui.bubbaBlackout or 0) > 0 and not ui.bubbaFatalityText then
        local a = math.min(255, ui.bubbaBlackout or 0)
        djui_hud_set_color(0, 0, 0, a)
        djui_hud_render_rect(0, 0, sw, sh)
    end

    -- Full blackout + FATALITY text
    if ui.bubbaFatalityText then
        local a = ui.bubbaBlackout or 255
        djui_hud_set_color(0, 0, 0, a)
        djui_hud_render_rect(0, 0, sw, sh)
        local t = ui.bubbaTimer or 0
        -- Staggered text reveal
        if t > 20 then
            djui_hud_set_color(255, 255, 255, 255)
            local line1 = "Bubba always gets the last laugh..."
            local s1 = 0.55
            local w1 = djui_hud_measure_text(line1) * s1
            djui_hud_print_text(line1, (sw - w1) * 0.5, sh * 0.32, s1)
        end
        if t > 50 then
            djui_hud_set_color(255, 40, 40, 255)
            local line2 = "FATALITY!"
            local s2 = 1.1
            local w2 = djui_hud_measure_text(line2) * s2
            djui_hud_print_text(line2, (sw - w2) * 0.5, sh * 0.45, s2)
        end
        if t > 80 then
            djui_hud_set_color(255, 200, 50, 255)
            local line3 = "Bubba Wins!"
            local s3 = 0.85
            local w3 = djui_hud_measure_text(line3) * s3
            djui_hud_print_text(line3, (sw - w3) * 0.5, sh * 0.58, s3)
        end
        if t > 110 then
            djui_hud_set_color(180, 180, 180, 200)
            local tip = "..."
            local wt = djui_hud_measure_text(tip) * 0.4
            djui_hud_print_text(tip, (sw - wt) * 0.5, sh * 0.72, 0.4)
        end
    end
end

function play_catch_celebration_anim(m)
    if m == nil then return end

    if is_star_dance_action(m.action) then
        if set_mario_action ~= nil and ACT_IDLE ~= nil then
            pcall(set_mario_action, m, ACT_IDLE, 0)
        end
    end

    if set_mario_animation ~= nil and MARIO_ANIM_STAR_DANCE ~= nil then
        pcall(set_mario_animation, m, MARIO_ANIM_STAR_DANCE)
    end
    if set_character_animation ~= nil and CHAR_ANIM_STAR_DANCE ~= nil then
        pcall(set_character_animation, m, CHAR_ANIM_STAR_DANCE)
    end

    hide_mario_held_star(m)
    suppress_nearby_star_objects(m)
end

function destroy_fishing_objects()
    if vis.rodObj ~= nil then
        obj_mark_for_deletion(vis.rodObj)
        vis.rodObj = nil
    end
    if vis.rodTipObj ~= nil then
        obj_mark_for_deletion(vis.rodTipObj)
        vis.rodTipObj = nil
    end
    if vis.bobberObj ~= nil then
        obj_mark_for_deletion(vis.bobberObj)
        vis.bobberObj = nil
    end
    if vis.fishObj ~= nil then
        obj_mark_for_deletion(vis.fishObj)
        vis.fishObj = nil
    end
    destroy_aim_marker()
end

function reset_fishing_state(pst)
    if pst ~= nil then
        pst.fishState = STATE.IDLE
        pst.fishTimer = 0
        pst.biteTimer = 0
        pst.miniProgress = 0
        pst.caughtId = 0
        pst.castPrompt = false
    end
    ui.lockedPos = nil
    destroy_fishing_objects()
    -- Caller is responsible for refund_cast_bait before reset when cancelling.
    -- Successful catch / normal end clears the pending refund so bait stays spent.
end

function obj_is_alive(o)
    return o ~= nil and o.activeFlags ~= nil and o.activeFlags ~= 0
end

function harden_visual(o, sx, sy, sz)
    if o == nil then return end
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.oInteractType = 0
    o.oIntangibleTimer = -1
    o.oDamageOrCoinValue = 0
    o.oHealth = 0
    o.oNumLootCoins = 0
    o.oVelX = 0
    o.oVelY = 0
    o.oVelZ = 0
    o.oForwardVel = 0
    if o.header ~= nil and o.header.gfx ~= nil then
        o.header.gfx.scale.x = sx
        o.header.gfx.scale.y = sy
        o.header.gfx.scale.z = sz
        if o.header.gfx.node ~= nil then
            o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_ACTIVE
        end
    end
end

-- Safe prop: intangible, zero coin value, no loot. Interaction blocked in HOOK_ALLOW_INTERACT.
function make_visual_obj(model, x, y, z, sx, sy, sz)
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    local obj = spawn_non_sync_object(bhv, model, x, y, z, function(o)
        harden_visual(o, sx, sy, sz)
        o.oAnimState = 0
        o.oDamageOrCoinValue = 0
        o.oNumLootCoins = 0
        o.oOpacity = 255
        o.oInteractType = 0
        o.oIntangibleTimer = -1
        if o.header ~= nil and o.header.gfx ~= nil and o.header.gfx.animInfo ~= nil then
            o.header.gfx.animInfo.animFrame = 0
        end
    end)
    return obj
end

-- World position where the bobber will land when casting
function get_cast_aim_pos(m)
    local yaw = m.faceAngle.y
    local s = sins(yaw)
    local c = coss(yaw)
    local waterY = get_fishing_water_y(m)
    if waterY == nil then
        waterY = m.pos.y - 40
    end
    return {
        x = m.pos.x + s * CAST_DIST,
        y = waterY + 10,
        z = m.pos.z + c * CAST_DIST,
    }
end

function spawn_aim_piece(model, x, y, z, sx, sy, sz)
    if model == nil then return nil end
    local o = make_visual_obj(model, x, y, z, sx, sy, sz)
    if o ~= nil then
        harden_visual(o, sx, sy, sz)
        table.insert(vis.aimMarkers, o)
    end
    return o
end

-- Hold L: flat reticle on the water only (no floating props, no flash)
function update_cast_aim_preview(m, holdingAim)
    if not holdingAim then
        destroy_aim_marker()
        return
    end
    vis.aimActive = true
    local pos = get_cast_aim_pos(m)

    if #vis.aimMarkers == 0 then
        local ring = E_MODEL_WATER_RING
        local wave = E_MODEL_IDLE_WATER_WAVE
        if ring ~= nil then
            spawn_aim_piece(ring, pos.x, pos.y, pos.z, 3.2, 0.45, 3.2)
            spawn_aim_piece(ring, pos.x, pos.y + 2, pos.z, 2.0, 0.35, 2.0)
        end
        if wave ~= nil then
            spawn_aim_piece(wave, pos.x, pos.y + 1, pos.z, 2.4, 0.5, 2.4)
        end
        -- Fallback if water models missing
        if #vis.aimMarkers == 0 and E_MODEL_YELLOW_COIN ~= nil then
            spawn_aim_piece(E_MODEL_YELLOW_COIN, pos.x, pos.y + 4, pos.z, 0.8, 0.25, 0.8)
        end
    end

    for i = 1, #vis.aimMarkers do
        local o = vis.aimMarkers[i]
        if o ~= nil and obj_is_alive(o) then
            o.oPosX = pos.x
            o.oPosY = pos.y + (i - 1) * 2
            o.oPosZ = pos.z
            o.oDamageOrCoinValue = 0
            o.oNumLootCoins = 0
            o.oInteractType = 0
            o.oIntangibleTimer = -1
            if i == 1 then
                harden_visual(o, 3.2, 0.45, 3.2)
            elseif i == 2 then
                harden_visual(o, 2.0, 0.35, 2.0)
            else
                harden_visual(o, 2.4, 0.5, 2.4)
            end
        end
    end
end

function get_bobber_pos(m, waterY)
    local yaw = m.faceAngle.y
    if waterY == nil then
        waterY = get_fishing_water_y(m)
    end
    if waterY == nil then
        waterY = m.pos.y - 80
    end
    return {
        x = m.pos.x + sins(yaw) * CAST_DIST,
        y = waterY + 8,
        z = m.pos.z + coss(yaw) * CAST_DIST,
    }
end

function get_rod_hold_pos(m, style)
    local yaw = m.faceAngle.y
    local s = sins(yaw)
    local c = coss(yaw)
    local baseX, baseY, baseZ = m.pos.x, m.pos.y, m.pos.z
    if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil and m.marioObj.header.gfx.pos ~= nil then
        baseX = m.marioObj.header.gfx.pos.x
        baseY = m.marioObj.header.gfx.pos.y
        baseZ = m.marioObj.header.gfx.pos.z
    end
    local handFwd = 30
    local handUp = 95
    local handSide = 14
    if style ~= nil and style.useMythicRod then
        -- Right hand grip (close to body, not floating out front)
        handFwd = 6
        handUp = 58
        handSide = 36
    end
    local holdX = baseX + s * handFwd + c * handSide
    local holdY = baseY + handUp
    local holdZ = baseZ + c * handFwd - s * handSide
    if style ~= nil and style.useLegendaryRod then
        local ox = style.ox or 0
        local oy = style.oy or 0
        local oz = style.oz or 0
        holdX = holdX + c * ox + s * oz
        holdY = holdY + oy
        holdZ = holdZ - s * ox + c * oz
    end
    if style ~= nil and style.useMythicRod then
        -- Grey handle near local -Z; only a small origin shift so grip sits in the palm
        local sc = style.bz or 0.90
        local handleOff = 40 * sc
        holdX = holdX + s * handleOff
        holdZ = holdZ + c * handleOff
    end
    return holdX, holdY, holdZ
end

function aim_rod_at_point(rodObj, hx, hy, hz, tx, ty, tz, style)
    if rodObj == nil then return end
    local dx = tx - hx
    local dy = ty - hy
    local dz = tz - hz
    local distXZ = math.sqrt(dx * dx + dz * dz)
    if distXZ < 1 then distXZ = 1 end

    local yaw
    if atan2s ~= nil then
        yaw = atan2s(dz, dx)
    else
        yaw = math.floor(math.atan2(dx, dz) * (65536 / (2 * math.pi)))
    end

    local pitch
    local roll = 0
    if style ~= nil and style.useMythicRod then
        -- Blue tip toward water (+Z at bobber); grey handle stays in hand (-Z).
        -- No 180 yaw flip (that put the blue tip at the face).
        if atan2s ~= nil then
            pitch = atan2s(dy, distXZ)
        else
            pitch = math.floor(math.atan2(dy, distXZ) * (65536 / (2 * math.pi)))
        end
        -- Keep upright
        roll = 0x8000
    else
        -- Y-up pole mesh: pitch 0 is upright. Tilt tip down toward the bobber.
        if atan2s ~= nil then
            pitch = -atan2s(distXZ, dy)
        else
            pitch = -math.floor(math.atan2(distXZ, dy) * (65536 / (2 * math.pi)))
        end
    end

    rodObj.oFaceAngleYaw = yaw
    rodObj.oMoveAngleYaw = yaw
    rodObj.oFaceAnglePitch = pitch
    rodObj.oMoveAnglePitch = pitch
    rodObj.oFaceAngleRoll = roll
    rodObj.oMoveAngleRoll = roll
end

function spawn_rod_and_bobber(m)
    destroy_fishing_objects()

    local yaw = m.faceAngle.y
    local s = sins(yaw)
    local c = coss(yaw)
    local style = get_rod_style()

    -- Pole only - no tip model (no coin generator)
    -- Gold: actors/pole (pole_geo). Metal: actors/metalpole (metalpole_geo).
    local body = style.body
    if body == nil and style.useWoodRod then
        body = load_wood_rod_model()
    end
    if body == nil and style.useLegendaryRod then
        body = load_legendary_rod_model()
    end
    if body == nil and style.useGoldPole then
        body = load_gold_pole_model()
    end
    if body == nil and style.useMetalPole then
        body = load_metal_pole_model()
    end
    if body == nil and style.useMasterPole then
        body = load_master_pole_model()
    end
    if body == nil and style.useMythicRod then
        body = load_mythic_rod_model()
    end
    if body == nil then
        body = E_MODEL_METAL_BOX
    end

    local holdX, holdY, holdZ = get_rod_hold_pos(m, style)
    local waterY = get_fishing_water_y(m)
    if waterY == nil then waterY = m.pos.y - 80 end
    local bob = get_bobber_pos(m, waterY)

    vis.rodObj = make_visual_obj(
        body,
        holdX,
        holdY,
        holdZ,
        style.bx, style.by, style.bz
    )
    if vis.rodObj ~= nil then
        vis.rodObj.oPosX = holdX
        vis.rodObj.oPosY = holdY
        vis.rodObj.oPosZ = holdZ
        aim_rod_at_point(vis.rodObj, holdX, holdY, holdZ, bob.x, bob.y, bob.z, style)
        vis.rodObj.oFlags = (vis.rodObj.oFlags or 0) | OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        if vis.rodObj.header ~= nil and vis.rodObj.header.gfx ~= nil then
            if vis.rodObj.header.gfx.pos ~= nil then
                vis.rodObj.header.gfx.pos.x = holdX
                vis.rodObj.header.gfx.pos.y = holdY
                vis.rodObj.header.gfx.pos.z = holdZ
            end
            if vis.rodObj.header.gfx.angle ~= nil then
                vis.rodObj.header.gfx.angle.x = vis.rodObj.oFaceAnglePitch
                vis.rodObj.header.gfx.angle.y = vis.rodObj.oFaceAngleYaw
                vis.rodObj.header.gfx.angle.z = vis.rodObj.oFaceAngleRoll or 0
            end
        end
        harden_visual(vis.rodObj, style.bx, style.by, style.bz)
    end

    vis.rodTipObj = nil

    vis.bobberObj = make_visual_obj(
        E_MODEL_1UP,
        bob.x,
        bob.y,
        bob.z,
        0.55, 0.55, 0.55
    )
    if vis.bobberObj ~= nil then
        harden_visual(vis.bobberObj, 0.55, 0.55, 0.55)
    end
    destroy_aim_marker()
end

function spawn_fish_near_bobber(m)
    if obj_is_alive(vis.fishObj) then
        return
    end
    if vis.fishObj ~= nil then
        obj_mark_for_deletion(vis.fishObj)
        vis.fishObj = nil
    end

    local yaw = m.faceAngle.y
    local waterY = get_fishing_water_y(m)
    if waterY == nil then
        waterY = m.pos.y - 80
    end

    local pst = gPlayerSyncTable[0]
    local caughtId = 0
    if pst ~= nil then caughtId = pst.caughtId or 0 end
    local model, sx, sy, sz = get_catch_fish_visual(caughtId)
    if model == nil then model = E_MODEL_FISH end
    if model == nil then return end
    vis.fishScale = {sx, sy, sz}

    vis.fishObj = make_visual_obj(
        model,
        m.pos.x + sins(yaw) * 235,
        waterY - 12,
        m.pos.z + coss(yaw) * 235,
        sx, sy, sz
    )
    if vis.fishObj ~= nil then
        harden_visual(vis.fishObj, sx, sy, sz)
        vis.fishObj.oDamageOrCoinValue = 0
        vis.fishObj.oNumLootCoins = 0
        vis.fishObj.oInteractType = 0
        vis.fishObj.oIntangibleTimer = -1
    end
end

function refresh_fish_model_for_catch(m)
    if vis.fishObj ~= nil then
        obj_mark_for_deletion(vis.fishObj)
        vis.fishObj = nil
    end
    spawn_fish_near_bobber(m)
end


function ensure_fishing_visuals(m)
    local st = ensure_sync().fishState
    if st == STATE.IDLE or st == STATE.CATCH then
        return
    end

    if vis.fishRespawnCooldown > 0 then vis.fishRespawnCooldown = vis.fishRespawnCooldown - 1 end
    if vis.rodRespawnCooldown > 0 then vis.rodRespawnCooldown = vis.rodRespawnCooldown - 1 end

    local needRod = (not obj_is_alive(vis.rodObj)) or (not obj_is_alive(vis.bobberObj))
    if needRod and vis.rodRespawnCooldown <= 0 then
        spawn_rod_and_bobber(m)
        vis.rodRespawnCooldown = 20
    end

    if st == STATE.WAITING or st == STATE.BITE or st == STATE.MINIGAME then
        if not obj_is_alive(vis.fishObj) and vis.fishRespawnCooldown <= 0 then
            spawn_fish_near_bobber(m)
            vis.fishRespawnCooldown = 20
        end
    end
end

function update_fishing_objects(m)
    ensure_fishing_visuals(m)

    local yaw = m.faceAngle.y
    local s = sins(yaw)
    local c = coss(yaw)
    local t = get_global_timer()
    local st = ensure_sync().fishState
    local style = get_rod_style()

    local waterY = get_fishing_water_y(m)
    if waterY == nil then
        waterY = m.pos.y - 80
    end
    local bobPos = get_bobber_pos(m, waterY)
    local bobble = math.sin(t / 10) * 6
    if st == STATE.BITE or st == STATE.MINIGAME then
        bobble = math.sin(t / 3) * 10
    end
    bobPos.y = bobPos.y + bobble

    if obj_is_alive(vis.bobberObj) then
        vis.bobberObj.oPosX = bobPos.x
        vis.bobberObj.oPosY = bobPos.y
        vis.bobberObj.oPosZ = bobPos.z
        vis.bobberObj.oDamageOrCoinValue = 0
        vis.bobberObj.oNumLootCoins = 0
        vis.bobberObj.oInteractType = 0
        vis.bobberObj.oIntangibleTimer = -1
        harden_visual(vis.bobberObj, 0.55, 0.55, 0.55)
    end

    if obj_is_alive(vis.rodObj) then
        local holdX, holdY, holdZ = get_rod_hold_pos(m, style)
        vis.rodObj.oPosX = holdX
        vis.rodObj.oPosY = holdY
        vis.rodObj.oPosZ = holdZ
        aim_rod_at_point(vis.rodObj, holdX, holdY, holdZ, bobPos.x, bobPos.y, bobPos.z, style)
        vis.rodObj.oDamageOrCoinValue = 0
        vis.rodObj.oNumLootCoins = 0
        vis.rodObj.oInteractType = 0
        vis.rodObj.oIntangibleTimer = -1
        vis.rodObj.oFlags = (vis.rodObj.oFlags or 0) | OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        if vis.rodObj.header ~= nil and vis.rodObj.header.gfx ~= nil then
            if vis.rodObj.header.gfx.pos ~= nil then
                vis.rodObj.header.gfx.pos.x = holdX
                vis.rodObj.header.gfx.pos.y = holdY
                vis.rodObj.header.gfx.pos.z = holdZ
            end
            if vis.rodObj.header.gfx.angle ~= nil then
                vis.rodObj.header.gfx.angle.x = vis.rodObj.oFaceAnglePitch
                vis.rodObj.header.gfx.angle.y = vis.rodObj.oFaceAngleYaw
                vis.rodObj.header.gfx.angle.z = vis.rodObj.oFaceAngleRoll or 0
            end
        end
        harden_visual(vis.rodObj, style.bx, style.by, style.bz)
    end

    if obj_is_alive(vis.fishObj) then
        local shake = 0.5
        if st == STATE.BITE or st == STATE.MINIGAME then
            shake = 1.2
        end
        local tx = m.pos.x + s * 235 + math.sin(t / 12) * 10 * shake
        local ty = waterY - 12 + math.sin(t / 8) * 6 * shake
        local tz = m.pos.z + c * 235 + math.cos(t / 14) * 10 * shake

        vis.fishObj.oPosX = vis.fishObj.oPosX + (tx - vis.fishObj.oPosX) * 0.2
        vis.fishObj.oPosY = vis.fishObj.oPosY + (ty - vis.fishObj.oPosY) * 0.2
        vis.fishObj.oPosZ = vis.fishObj.oPosZ + (tz - vis.fishObj.oPosZ) * 0.2
        vis.fishObj.oFaceAngleYaw = yaw + 0x4000
        vis.fishObj.oMoveAngleYaw = vis.fishObj.oFaceAngleYaw
        vis.fishObj.oVelX = 0
        vis.fishObj.oVelY = 0
        vis.fishObj.oVelZ = 0
        vis.fishObj.oForwardVel = 0
        vis.fishObj.oInteractType = 0
        vis.fishObj.oIntangibleTimer = -1
        vis.fishObj.oDamageOrCoinValue = 0
        vis.fishObj.oNumLootCoins = 0
        -- Hollowfin uses the custom texture billboard instead of the vanilla fish mesh
        if is_hollowfin_active() then
            harden_visual(vis.fishObj, 0.01, 0.01, 0.01)
            if vis.fishObj.header ~= nil and vis.fishObj.header.gfx ~= nil and vis.fishObj.header.gfx.node ~= nil then
                -- keep object alive for position tracking, but fully invisible
                vis.fishObj.header.gfx.node.flags = vis.fishObj.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
            end
        else
            if vis.fishObj.header ~= nil and vis.fishObj.header.gfx ~= nil and vis.fishObj.header.gfx.node ~= nil then
                vis.fishObj.header.gfx.node.flags = vis.fishObj.header.gfx.node.flags & ~GRAPH_RENDER_INVISIBLE
            end
            local sc = vis.fishScale or {1.6, 1.6, 1.6}
            harden_visual(vis.fishObj, sc[1], sc[2], sc[3])
        end
    end
end

function clear_shop_sign_objs()
    for i = 1, #shop.objs do
        if shop.objs[i] ~= nil then
            obj_mark_for_deletion(shop.objs[i])
        end
    end
    shop.objs = {}
    clear_tutorial_sign()
    clear_hard_mode_sign()
    clear_fishing_luigi()
    -- Boat props live in the shop object list on DDD
    boats.ddd = nil
    boats.dddCols = {}
    boats.dddLevel = -1
end

function add_shop_prop(model, x, y, z, sx, sy, sz, yaw, pitch)
    local bhv = id_bhvStaticObject
    if bhv == nil then
        bhv = id_bhvBreakableBox
    end
    if bhv == nil then
        bhv = id_bhvYellowCoin
    end
    if yaw == nil then yaw = 0 end
    if pitch == nil then pitch = 0 end
    local o = spawn_non_sync_object(bhv, model, x, y, z, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oVelY = 0
        obj.oForwardVel = 0
        obj.oFaceAngleYaw = yaw
        obj.oMoveAngleYaw = yaw
        obj.oFaceAnglePitch = pitch
        obj.oMoveAnglePitch = pitch
        obj.oFaceAngleRoll = 0
        obj.oMoveAngleRoll = 0
        if obj.header ~= nil and obj.header.gfx ~= nil then
            obj.header.gfx.scale.x = sx
            obj.header.gfx.scale.y = sy
            obj.header.gfx.scale.z = sz
        end
    end)
    if o ~= nil then
        o.oPosX = x
        o.oPosY = y
        o.oPosZ = z
        o.oFaceAngleYaw = yaw
        o.oMoveAngleYaw = yaw
        o.oFaceAnglePitch = pitch
        o.oMoveAnglePitch = pitch
        o.oFaceAngleRoll = 0
        o.oMoveAngleRoll = 0
        table.insert(shop.objs, o)
    end
    return o
end

function spawn_shop_stall(s)
    local model = E_MODEL_TREASURE_CHEST_BASE
    local sx, sy, sz = 1.35, 1.0, 1.35
    local yaw = 0
    local pitch = 0
    local px = s.x
    local py = s.y
    local pz = s.z
    if s.kind == "bait" then
        local baitModel = load_baitshop_model()
        if baitModel ~= nil then
            model = baitModel
            sx, sy, sz = 1.0, 1.0, 1.0
            pitch = 0x4000
            py = s.y - 140
            if s.yaw ~= nil then yaw = s.yaw end
        end
    end
    if model == nil then
        model = E_MODEL_BREAKABLE_BOX
    end
    add_shop_prop(model, px, py, pz, sx, sy, sz, yaw, pitch)

    if s.level == LEVEL_DDD and s.kind == "bait" then
        local isBoat3 = (s.useBoat3 == true)
        local bx = s.x - 280
        local by = s.y - 70
        local bz = s.z - 300
        if isBoat3 then
            bx = -3288
            by = -40
            bz = 2222.86
        end

        local colX, colY, colZ = bx, by, bz
        if isBoat3 then
            colX = -3131
            colY = by - 35
            colZ = 2394.45
        end

        local d1 = spawn_boat_collision_pad(colX, colY, colZ, 1.6, 0.46, 3.2)
        local d2 = spawn_boat_collision_pad(colX + 110, colY, colZ, 1.8, 0.55, 3.6)
        local d3 = spawn_boat_collision_pad(colX - 105, colY, colZ, 1.6, 0.55, 3.6)
        if isBoat3 then
            if d1 ~= nil then table.insert(boats.boat3Cols, d1) end
            if d2 ~= nil then table.insert(boats.boat3Cols, d2) end
            if d3 ~= nil then table.insert(boats.boat3Cols, d3) end
        else
            if d1 ~= nil then table.insert(boats.dddCols, d1) end
            if d2 ~= nil then table.insert(boats.dddCols, d2) end
            if d3 ~= nil then table.insert(boats.dddCols, d3) end
        end

        local colPads
        if isBoat3 then
            colPads = {
                {0, 0, 0, 5.6, 1.0, 7.2},
                {0, 0, 145, 5.0, 1.0, 3.2},
                {0, 0, -145, 5.0, 1.0, 3.2},
                {165, 0, 0, 2.4, 1.0, 6.2},
                {-165, 0, 0, 2.4, 1.0, 6.2},
                {120, 0, 115, 2.6, 1.0, 3.0},
                {-120, 0, 115, 2.6, 1.0, 3.0},
                {120, 0, -115, 2.6, 1.0, 3.0},
                {-120, 0, -115, 2.6, 1.0, 3.0},
            }
        else
            colPads = {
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
        end
        for i = 1, #colPads do
            local p = colPads[i]
            local col = spawn_boat_collision_pad(colX + p[1], colY + p[2], colZ + p[3], p[4], p[5], p[6])
            if col ~= nil then
                if isBoat3 then
                    table.insert(boats.boat3Cols, col)
                else
                    table.insert(boats.dddCols, col)
                end
            end
        end

        local stepModel = E_MODEL_BREAKABLE_BOX_SMALL
        if stepModel == nil then stepModel = E_MODEL_METAL_BOX end
        if stepModel == nil then stepModel = E_MODEL_BREAKABLE_BOX end
        if stepModel ~= nil and not isBoat3 then
            local stepX, stepY, stepZ = bx + 330, by - 12, bz + 145
            local step = add_shop_prop(stepModel, stepX, stepY, stepZ, 0.9, 0.55, 0.9, 0)
            if step ~= nil then table.insert(boats.dddCols, step) end
            local stepCol = spawn_boat_collision_pad(stepX, stepY + 8, stepZ, 1.05, 0.7, 1.05)
            if stepCol ~= nil then table.insert(boats.dddCols, stepCol) end
        end

        local bm
        local scx, scy, scz
        local hullYaw = 0x4000
        local hullPitch = 0x400
        local hullY = by + 30
        local useIdle = true
        if isBoat3 then
            bm = load_boat3_model()
            scx, scy, scz = 2.16, 2.16, 2.16
            hullYaw = 0
            hullPitch = 0
            hullY = by + 35
            useIdle = false
        else
            bm = load_boat_model()
            scx, scy, scz = 4.4, 2.4, 2.8
        end

        local bhvHull = id_bhvStaticObject
        if useIdle and id_bhvDDDBoatIdle ~= nil then
            bhvHull = id_bhvDDDBoatIdle
        end
        if bhvHull == nil then bhvHull = id_bhvStaticObject end
        if bhvHull == nil then bhvHull = id_bhvYellowCoin end

        local hull = nil
        if bm ~= nil and bhvHull ~= nil then
            hull = spawn_non_sync_object(bhvHull, bm, bx, hullY, bz, function(obj)
                obj.oFaceAngleYaw = hullYaw
                obj.oMoveAngleYaw = hullYaw
                obj.oFaceAnglePitch = hullPitch
                obj.oMoveAnglePitch = hullPitch
                obj.oFaceAngleRoll = 0
                obj.oMoveAngleRoll = 0
                if obj.header ~= nil and obj.header.gfx ~= nil then
                    obj.header.gfx.scale.x = scx
                    obj.header.gfx.scale.y = scy
                    obj.header.gfx.scale.z = scz
                end
            end)
        end
        if hull ~= nil then
            hull.oPosX = bx
            hull.oPosY = hullY
            hull.oPosZ = bz
            hull.oHomeX = bx
            hull.oHomeY = hullY
            hull.oHomeZ = bz
            hull.oFaceAngleYaw = hullYaw
            hull.oMoveAngleYaw = hullYaw
            hull.oFaceAnglePitch = hullPitch
            hull.oMoveAnglePitch = hullPitch
            hull.oFaceAngleRoll = 0
            hull.oMoveAngleRoll = 0
            if hull.header ~= nil and hull.header.gfx ~= nil then
                hull.header.gfx.scale.x = scx
                hull.header.gfx.scale.y = scy
                hull.header.gfx.scale.z = scz
            end
            table.insert(shop.objs, hull)
            if isBoat3 then
                boats.boat3 = hull
            else
                boats.ddd = hull
                boats.dddLevel = LEVEL_DDD
            end
        elseif d1 ~= nil and not isBoat3 then
            boats.ddd = d1
            boats.dddLevel = LEVEL_DDD
        end
    end
end

function spawn_shop_signs()
    local level = get_current_level()
    if vis.shopSignsSpawned and vis.lastShopLevel == level then
        return
    end
    vis.shopSignsSpawned = true
    vis.lastShopLevel = level
    clear_shop_sign_objs()
    shop.activeKind = nil

    for i = 1, #SHOP_SIGNS do
        local s = SHOP_SIGNS[i]
        if s.level == level then
            spawn_shop_stall(s)
        end
    end
    if level == LEVEL_CASTLE_GROUNDS then
        spawn_tutorial_sign()
        spawn_hard_mode_sign()
        spawn_fishing_luigi()
    end
    spawn_kitty_decor()
end

function lock_mario_while_fishing(m)
    if m == nil then return end
    if ui.tugFrames ~= nil and ui.tugFrames > 0 then
        ui.tugFrames = ui.tugFrames - 1
        if m.vel ~= nil and m.vel.y ~= nil and m.vel.y > 8 then
            m.vel.y = 8
        end
        if ui.lockedPos ~= nil and m.pos ~= nil then
            ui.lockedPos.x = m.pos.x
            ui.lockedPos.z = m.pos.z
        end
        return
    end
    m.forwardVel = 0
    if m.vel ~= nil then
        m.vel.x = 0
        m.vel.z = 0
        if m.vel.y ~= nil and m.vel.y > 0 then
            m.vel.y = 0
        end
    end
    if ui.lockedPos ~= nil and m.pos ~= nil then
        m.pos.x = ui.lockedPos.x
        m.pos.z = ui.lockedPos.z
    end
end

function apply_heavy_fish_tug(m, pst)
    if not HEAVY_TUG_TEST then return end
    if m == nil or pst == nil then return end
    if pst.fishState ~= STATE.MINIGAME then return end
    if m.pos == nil or m.faceAngle == nil then return end

    local rec = ui.lastCaught
    if rec == nil then return end
    local w = tonumber(rec.weight)
    if w == nil or w < HEAVY_TUG_WEIGHT then return end

    local over = w - HEAVY_TUG_WEIGHT
    local tugChance = 4 + math.floor(over * 0.8)
    if tugChance > 18 then tugChance = 18 end
    if ui.struggleFight then
        tugChance = tugChance + 8
    end
    local tension = ui.tension or 0
    if tension >= 85 then
        tugChance = tugChance + 6
    end
    if math.random(1, 100) > tugChance then
        return
    end

    local yaw = m.faceAngle.y or 0
    local sy = 0
    local cy = 1
    if sins ~= nil then sy = sins(yaw) end
    if coss ~= nil then cy = coss(yaw) end

    local strength = 12 + over * 1.8
    if strength > 55 then strength = 55 end
    local back = 6 + over * 0.7
    if back > 28 then back = 28 end

    if m.vel ~= nil then
        m.vel.x = (m.vel.x or 0) - sy * strength
        m.vel.z = (m.vel.z or 0) - cy * strength
    end
    local fv = 8 + over * 0.6
    if fv > 28 then fv = 28 end
    m.forwardVel = -fv
    m.pos.x = m.pos.x - sy * back * 0.35
    m.pos.z = m.pos.z - cy * back * 0.35
    if ui.lockedPos ~= nil then
        ui.lockedPos.x = m.pos.x
        ui.lockedPos.z = m.pos.z
    end
    local frames = 10 + math.floor(over * 0.4)
    if (ui.tugFrames or 0) < frames then
        ui.tugFrames = frames
    end
    ui.reelPulse = 14

    local fallChance = math.floor(over * 0.9)
    if fallChance > 20 then fallChance = 20 end
    if w >= 20 and math.random(1, 100) <= fallChance then
        local act = nil
        if ACT_SOFT_BACKWARD_GROUND_KB ~= nil then
            act = ACT_SOFT_BACKWARD_GROUND_KB
        elseif ACT_BACKWARD_GROUND_KB ~= nil then
            act = ACT_BACKWARD_GROUND_KB
        elseif ACT_BACKWARD_AIR_KB ~= nil then
            act = ACT_BACKWARD_AIR_KB
        end
        if set_mario_action ~= nil and act ~= nil then
            pcall(set_mario_action, m, act, 0)
        end
        if SOUND_ACTION_BONK ~= nil then
            sfx(SOUND_ACTION_BONK, m)
        elseif SOUND_ACTION_HIT ~= nil then
            sfx(SOUND_ACTION_HIT, m)
        end
    else
        if SOUND_ACTION_BONK ~= nil then
            sfx(SOUND_ACTION_BONK, m)
        elseif SOUND_GENERAL_POUND_WOOD_POST ~= nil then
            sfx(SOUND_GENERAL_POUND_WOOD_POST, m)
        end
    end
end

function cancel_if_needed(m, pst, ctrl)
    if pst.fishState == STATE.IDLE or pst.fishState == STATE.CATCH then
        return
    end
    if (ctrl.buttonPressed & B_BUTTON) ~= 0 then
        local refunded = refund_cast_bait(pst)
        reset_fishing_state(pst)
        if refunded then
            djui_chat_message_create("Cancelled. Bait returned. (" .. total_bait(pst) .. " left)")
        else
            djui_chat_message_create("Reeled in. Fishing cancelled.")
        end
    end
end


