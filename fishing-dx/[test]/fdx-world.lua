-- FDX world: shops, signs, luigi, kitty, cat feed, fireplace cook
-- Shop signs: must walk up and press B to open (no free-range auto shop)
-- kind: "bait" or "sell"
SHOP_SIGNS = {
    {level = LEVEL_CASTLE_GROUNDS, kind = "sell", x = -1400, y = 280, z = 3800, label = "Fish Market"},
    {level = LEVEL_CASTLE_GROUNDS, kind = "bait", x = -1799,   y = 260, z = 4500, label = "Bait Shop"},
    {level = LEVEL_JRB,            kind = "sell", x = -5548, y = 1126, z = 55, label = "Fish Market"},
    {level = LEVEL_DDD,            kind = "bait", x = -3000, y = 80, z = 0,    label = "Bait Shop"},
    {level = LEVEL_DDD,            kind = "bait", x = 3500,  y = 80, z = -2000, label = "Bait Shop"},
    {level = LEVEL_DDD,            kind = "bait", x = -3400, y = -50, z = 2222.86, label = "Bait Shop", useBoat3 = true},
    {level = LEVEL_BOB,            kind = "bait", x = -2800, y = 0,  z = 4550, label = "Bait Shop"},
    {level = LEVEL_BOB,            kind = "sell", x = -3400,   y = 50,  z = 6600,  label = "Fish Market"},
    {level = LEVEL_LLL,            kind = "sell", x = -3000, y = 307, z = 3600, label = "Fish Market"},
    {level = LEVEL_CASTLE_COURTYARD, kind = "bait", x = 0, y = 0, z = -1800, label = "Bait Shop"},
    {level = LEVEL_CASTLE, kind = "sell", x = -1700, y = 70, z = -550, label = "Fish Market"},
}

shop = {
    activeKind = nil,
    nearSign = nil,
    objs = {},
}

TUTORIAL_SIGN = {
    level = LEVEL_CASTLE_GROUNDS,
    x = -2817, y = 260, z = 3673,
}

tutorial = {
    objs = {},
    near = false,
}

-- Castle Grounds hard-mode signpost, positioned near the existing bridge/guide area.
HARD_MODE_SIGN = {
    level = LEVEL_CASTLE_GROUNDS,
    x = -2500, y = 260, z = 3673,
}
hardModeSign = {
    objs = {},
    near = false,
}

-- Between the Castle Grounds bait/sell signs
FISHING_LUIGI = {
    level = LEVEL_CASTLE_GROUNDS,
    x = -2658, y = 310, z = 3673,
    yaw = 0,
    scale = 1.0,
}
fishingLuigi = {
    objs = {},
}

-- wip: CG luigi stays idle, no hit/move
local id_bhvFishingLuigiIdle = nil
if hook_behavior ~= nil then
    id_bhvFishingLuigiIdle = hook_behavior(nil, OBJ_LIST_DEFAULT, false, function(o)
        if o == nil then return end
        o.oInteractType = 0
        o.oIntangibleTimer = -1
        o.oDamageOrCoinValue = 0
        o.oNumLootCoins = 0
        o.oInteractStatus = 0
        o.oVelX = 0
        o.oVelY = 0
        o.oVelZ = 0
        o.oForwardVel = 0
        if o.oHomeX ~= nil then
            o.oPosX = o.oHomeX
            o.oPosY = o.oHomeY
            o.oPosZ = o.oHomeZ
        end
    end, nil)
end

kittyDecor = {
    objs = {},
}

catFeed = {
    near = false,
    cooldown = 0,
    phase = 0,
    dialogReady = false,
    cx = 0,
    cy = 0,
    cz = 0,
}
local CAT_FEED_DIALOG_ID = 1
if DIALOG_002 ~= nil then
    CAT_FEED_DIALOG_ID = DIALOG_002
elseif DIALOG_001 ~= nil then
    CAT_FEED_DIALOG_ID = DIALOG_001
elseif DIALOG_000 ~= nil then
    CAT_FEED_DIALOG_ID = DIALOG_000
end

function set_fishing_luigi_idle_animation(obj)
    if obj == nil or obj.header == nil or obj.header.gfx == nil then
        return
    end

    local gfx = obj.header.gfx
    local animInfo = gfx.animInfo
    if animInfo == nil then
        return
    end

    local idleId = MARIO_ANIM_IDLE_HEAD_CENTER
    if idleId == nil then
        idleId = MARIO_ANIM_IDLE_WITH_LIGHT_OBJ
    end
    if idleId == nil then
        idleId = MARIO_ANIM_STAND_AGAINST_WALL
    end
    if idleId == nil then
        return
    end

    if animInfo.animID == idleId and animInfo.curAnim ~= nil then
        return
    end

    if get_mario_vanilla_animation ~= nil then
        local ok, anim = pcall(get_mario_vanilla_animation, idleId)
        if ok and anim ~= nil then
            animInfo.curAnim = anim
            animInfo.animID = idleId
            animInfo.prevAnimID = idleId
            animInfo.prevAnimPtr = anim
            animInfo.animFrame = 0
            animInfo.prevAnimFrame = 0
            animInfo.prevAnimFrameTimestamp = 0
            animInfo.animFrameAccelAssist = 0
            animInfo.animAccel = 0x10000
            animInfo.animTimer = 0
            animInfo.animYTrans = 0
            return
        end
    end

    animInfo.animID = idleId
    animInfo.animFrame = 0
    animInfo.animAccel = 0x10000
end

function clear_fishing_luigi()
    for i = 1, #fishingLuigi.objs do
        if fishingLuigi.objs[i] ~= nil then
            obj_mark_for_deletion(fishingLuigi.objs[i])
        end
    end
    fishingLuigi.objs = {}
end

function clear_kitty_decor()
    for i = 1, #kittyDecor.objs do
        if kittyDecor.objs[i] ~= nil then
            pcall(obj_mark_for_deletion, kittyDecor.objs[i])
        end
    end
    kittyDecor.objs = {}
end

function spawn_kitty_at(x, y, z)
    local model = load_kitty_model()
    if model == nil then return nil end
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    if bhv == nil then return nil end
    local sc = 1.15
    local foot = 28 * sc
    local ok, o = pcall(spawn_non_sync_object, bhv, model, x, y + foot, z, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oFaceAngleYaw = 0
        obj.oMoveAngleYaw = 0
        obj.oFaceAnglePitch = 0
        obj.oMoveAnglePitch = 0
        obj.oFaceAngleRoll = 0
        obj.oMoveAngleRoll = 0
        if obj.header ~= nil and obj.header.gfx ~= nil then
            obj.header.gfx.scale.x = sc
            obj.header.gfx.scale.y = sc
            obj.header.gfx.scale.z = sc
        end
    end)
    if not ok or o == nil then return nil end
    o.oPosX = x
    o.oPosY = y + foot
    o.oPosZ = z
    o.oFaceAngleYaw = 0
    o.oMoveAngleYaw = 0
    o.oFaceAnglePitch = 0
    o.oMoveAnglePitch = 0
    o.oFaceAngleRoll = 0
    o.oMoveAngleRoll = 0
    if o.header ~= nil and o.header.gfx ~= nil then
        o.header.gfx.scale.x = sc
        o.header.gfx.scale.y = sc
        o.header.gfx.scale.z = sc
        if o.header.gfx.pos ~= nil then
            o.header.gfx.pos.x = x
            o.header.gfx.pos.y = y + foot
            o.header.gfx.pos.z = z
        end
    end
    table.insert(kittyDecor.objs, o)
    return o
end

function spawn_kitty_decor()
    clear_kitty_decor()
    local level = get_current_level()
    if level == LEVEL_CASTLE_GROUNDS then
        catFeed.cx = FISHING_LUIGI.x - 70
        catFeed.cy = FISHING_LUIGI.y - 25
        catFeed.cz = FISHING_LUIGI.z + 40
        spawn_kitty_at(catFeed.cx, catFeed.cy, catFeed.cz)
    elseif level == LEVEL_DDD then
        catFeed.cx = -3288 + 55
        catFeed.cy = -40 + 95
        catFeed.cz = 2222.86 - 40
        spawn_kitty_at(catFeed.cx, catFeed.cy, catFeed.cz)
    end
end

function cat_feed_distance(m)
    if m == nil then return 99999 end
    local dx = m.pos.x - catFeed.cx
    local dy = m.pos.y - catFeed.cy
    local dz = m.pos.z - catFeed.cz
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function cat_feed_facing_cat(m)
    if m == nil or m.faceAngle == nil then return false end
    local dx = catFeed.cx - m.pos.x
    local dz = catFeed.cz - m.pos.z
    local targetYaw = atan2s(dz, dx)
    local diff = targetYaw - m.faceAngle.y
    while diff > 32767 do diff = diff - 65536 end
    while diff < -32768 do diff = diff + 65536 end
    if diff < 0 then diff = -diff end
    return diff < 0x3000
end

function cat_feed_wrap_dialog(text, maxChars)
    if maxChars == nil then maxChars = 16 end
    if text == nil then return "" end
    text = tostring(text):gsub("\r", "")
    local out = {}
    for rawLine in string.gmatch(text .. "\n", "(.-)\n") do
        local line = rawLine
        while #line > maxChars do
            local cut = maxChars
            local space = nil
            for i = maxChars, 8, -1 do
                if string.sub(line, i, i) == " " then
                    space = i
                    break
                end
            end
            if space ~= nil then cut = space end
            table.insert(out, string.sub(line, 1, cut))
            line = string.sub(line, cut + 1)
            line = line:gsub("^%s+", "")
        end
        table.insert(out, line)
    end
    while #out > 0 and out[#out] == "" do
        table.remove(out)
    end
    return table.concat(out, "\n")
end

function cat_feed_setup_dialog(text)
    if smlua_text_utils_dialog_replace == nil then return false end
    local wrapped = cat_feed_wrap_dialog(text, 16)
    local ok = pcall(
        smlua_text_utils_dialog_replace,
        CAT_FEED_DIALOG_ID,
        1,
        5,
        30,
        200,
        wrapped
    )
    return ok == true or ok == nil
end

function cat_feed_open_dialog(text)
    if not cat_feed_setup_dialog(text) then
        if djui_chat_message_create ~= nil then
            djui_chat_message_create(text:gsub("\n", " "))
        end
        return false
    end
    if create_dialog_box ~= nil then
        pcall(create_dialog_box, CAT_FEED_DIALOG_ID)
        return true
    end
    return false
end

function cat_feed_dialog_open()
    if get_dialog_id ~= nil then
        local ok, id = pcall(get_dialog_id)
        if ok and id ~= nil and id == CAT_FEED_DIALOG_ID then
            return true
        end
    end
    if get_dialog_box_state ~= nil then
        local ok, st = pcall(get_dialog_box_state)
        if ok and st ~= nil and st ~= 0 then
            return true
        end
    end
    return false
end

function cat_feed_close_dialog()
    if reset_dialog_render_state ~= nil then
        pcall(reset_dialog_render_state)
    end
    if smlua_text_utils_dialog_restore ~= nil then
        pcall(smlua_text_utils_dialog_restore, CAT_FEED_DIALOG_ID)
    end
end

function cat_feed_pick_fish_index()
    if #ui.inventory < 1 then return nil end
    return #ui.inventory
end

function cat_feed_apply_bonus(pst, fishName)
    local roll = math.random(1, 5)
    if roll == 1 then
        local coins = math.random(15, 40)
        pst.wallet = (pst.wallet or 0) + coins
        if pst.wallet > get_max_coins() then pst.wallet = get_max_coins() end
        return "Meow!\nThe cat leaves\nyou " .. tostring(coins) .. " coins."
    elseif roll == 2 then
        pst.bait1 = (pst.bait1 or 0) + 2
        pst.bait = (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0)
        return "Meow!\nThe cat digs up\n2 Worms for you."
    elseif roll == 3 then
        cook.luckTimer = math.max(cook.luckTimer or 0, 30 * 45)
        cook.luckBonus = math.max(cook.luckBonus or 0, 12)
        return "Meow!\nYou feel luckier\nfor a while."
    elseif roll == 4 then
        cook.rareTimer = math.max(cook.rareTimer or 0, 30 * 40)
        cook.rareBonus = math.max(cook.rareBonus or 0, 10)
        return "Meow!\nRare fish seem\ncloser now."
    else
        local coins = math.random(5, 15)
        pst.wallet = (pst.wallet or 0) + coins
        if pst.wallet > get_max_coins() then pst.wallet = get_max_coins() end
        pst.bait2 = (pst.bait2 or 0) + 1
        pst.bait = (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0)
        local n = tostring(fishName or "fish")
        if #n > 14 then n = string.sub(n, 1, 14) end
        return "Meow!\nA tip and a\nCricket. Thanks\nfor the " .. n .. "!"
    end
end

function update_cat_feed(m, ctrl, pst)
    catFeed.near = false
    local lvl = get_current_level()
    if lvl ~= LEVEL_CASTLE_GROUNDS and lvl ~= LEVEL_DDD then
        if catFeed.phase ~= 0 then
            cat_feed_close_dialog()
            catFeed.phase = 0
        end
        return
    end
    if pst == nil or pst.fishState ~= STATE.IDLE then return end
    if ui.showTutorial or ui.showHardMode or ui.showInventory or cook.menuOpen then return end

    if catFeed.cooldown > 0 then
        catFeed.cooldown = catFeed.cooldown - 1
    end

    local dist = cat_feed_distance(m)
    if dist < 220 and cat_feed_facing_cat(m) then
        catFeed.near = true
    end

    if catFeed.phase == 1 then
        if not cat_feed_dialog_open() then
            catFeed.phase = 0
            catFeed.cooldown = 20
        end
        return
    end

    if not catFeed.near or catFeed.cooldown > 0 then
        return
    end

    if (ctrl.buttonPressed & A_BUTTON) ~= 0 then
        local idx = cat_feed_pick_fish_index()
        if idx == nil then
            cat_feed_open_dialog("Meow...\nYou don't have any\nfish to share.")
            catFeed.phase = 1
            catFeed.cooldown = 15
            return
        end
        local rec = ui.inventory[idx]
        local fishName = "fish"
        if rec ~= nil and rec.name ~= nil then fishName = rec.name end
        table.remove(ui.inventory, idx)
        local msg = cat_feed_apply_bonus(pst, fishName)
        queue_save()
        cat_feed_open_dialog(msg)
        catFeed.phase = 1
        catFeed.cooldown = 25
    end
end

function clear_boat3()
    if boats.boat3 ~= nil then
        pcall(obj_mark_for_deletion, boats.boat3)
        boats.boat3 = nil
    end
    for i = 1, #boats.boat3Cols do
        if boats.boat3Cols[i] ~= nil then
            pcall(obj_mark_for_deletion, boats.boat3Cols[i])
        end
    end
    boats.boat3Cols = {}
end

function spawn_fishing_luigi()
    if get_current_level() ~= FISHING_LUIGI.level then
        clear_fishing_luigi()
        return
    end
    if #fishingLuigi.objs > 0 then return end

    local model = load_fishing_luigi_model()
    local bhv = id_bhvFishingLuigiIdle
    if bhv == nil then bhv = id_bhvStaticObject end
    if bhv == nil then bhv = id_bhvYellowCoin end
    if model == nil or model == E_MODEL_NONE or bhv == nil then return end

    local o = spawn_non_sync_object(bhv, model,
        FISHING_LUIGI.x, FISHING_LUIGI.y, FISHING_LUIGI.z,
        function(obj)
            obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
            obj.oInteractType = 0
            obj.oIntangibleTimer = -1
            obj.oDamageOrCoinValue = 0
            obj.oNumLootCoins = 0
            obj.oInteractStatus = 0
            obj.oHealth = 0
            obj.oVelX = 0
            obj.oVelY = 0
            obj.oVelZ = 0
            obj.oForwardVel = 0
            obj.oAngleVelPitch = 0
            obj.oAngleVelYaw = 0
            obj.oAngleVelRoll = 0
            obj.oFaceAnglePitch = 0
            obj.oMoveAnglePitch = 0
            obj.oFaceAngleRoll = 0
            obj.oMoveAngleRoll = 0
            obj.oFaceAngleYaw = FISHING_LUIGI.yaw
            obj.oMoveAngleYaw = FISHING_LUIGI.yaw
            obj.oHomeX = FISHING_LUIGI.x
            obj.oHomeY = FISHING_LUIGI.y
            obj.oHomeZ = FISHING_LUIGI.z
            if obj.header ~= nil and obj.header.gfx ~= nil then
                obj.header.gfx.scale.x = FISHING_LUIGI.scale
                obj.header.gfx.scale.y = FISHING_LUIGI.scale
                obj.header.gfx.scale.z = FISHING_LUIGI.scale
                obj.header.gfx.angle.x = 0
                obj.header.gfx.angle.y = FISHING_LUIGI.yaw
                obj.header.gfx.angle.z = 0
                set_fishing_luigi_idle_animation(obj)
                if obj.header.gfx.node ~= nil then
                    obj.header.gfx.node.flags = obj.header.gfx.node.flags | GRAPH_RENDER_ACTIVE
                end
            end
        end)

    if o ~= nil then
        o.oPosX = FISHING_LUIGI.x
        o.oPosY = FISHING_LUIGI.y
        o.oPosZ = FISHING_LUIGI.z
        o.oFaceAnglePitch = 0
        o.oMoveAnglePitch = 0
        o.oFaceAngleRoll = 0
        o.oMoveAngleRoll = 0
        o.oFaceAngleYaw = FISHING_LUIGI.yaw
        o.oMoveAngleYaw = FISHING_LUIGI.yaw
        o.oInteractType = 0
        o.oIntangibleTimer = -1
        o.oInteractStatus = 0
        table.insert(fishingLuigi.objs, o)
    end
end

function update_fishing_luigi()
    if get_current_level() ~= FISHING_LUIGI.level then
        clear_fishing_luigi()
        return
    end

    -- wip: pin CG luigi idle every frame
    for i = #fishingLuigi.objs, 1, -1 do
        local obj = fishingLuigi.objs[i]
        if obj == nil or obj.header == nil or obj.header.gfx == nil then
            table.remove(fishingLuigi.objs, i)
        else
            obj.oPosX = FISHING_LUIGI.x
            obj.oPosY = FISHING_LUIGI.y
            obj.oPosZ = FISHING_LUIGI.z
            obj.oHomeX = FISHING_LUIGI.x
            obj.oHomeY = FISHING_LUIGI.y
            obj.oHomeZ = FISHING_LUIGI.z
            obj.oVelX = 0
            obj.oVelY = 0
            obj.oVelZ = 0
            obj.oForwardVel = 0
            obj.oAngleVelPitch = 0
            obj.oAngleVelYaw = 0
            obj.oAngleVelRoll = 0
            obj.oInteractType = 0
            obj.oIntangibleTimer = -1
            obj.oInteractStatus = 0
            obj.oDamageOrCoinValue = 0
            obj.oFaceAnglePitch = 0
            obj.oMoveAnglePitch = 0
            obj.oFaceAngleYaw = FISHING_LUIGI.yaw
            obj.oMoveAngleYaw = FISHING_LUIGI.yaw
            obj.oFaceAngleRoll = 0
            obj.oMoveAngleRoll = 0
            obj.header.gfx.pos.x = FISHING_LUIGI.x
            obj.header.gfx.pos.y = FISHING_LUIGI.y
            obj.header.gfx.pos.z = FISHING_LUIGI.z
            obj.header.gfx.angle.x = 0
            obj.header.gfx.angle.y = FISHING_LUIGI.yaw
            obj.header.gfx.angle.z = 0
            obj.header.gfx.scale.x = FISHING_LUIGI.scale
            obj.header.gfx.scale.y = FISHING_LUIGI.scale
            obj.header.gfx.scale.z = FISHING_LUIGI.scale
            set_fishing_luigi_idle_animation(obj)
        end
    end

    if #fishingLuigi.objs == 0 then
        spawn_fishing_luigi()
    end
end

local function tutorial_distance(m)
    if m == nil then return 99999 end
    local dx = m.pos.x - TUTORIAL_SIGN.x
    local dy = m.pos.y - TUTORIAL_SIGN.y
    local dz = m.pos.z - TUTORIAL_SIGN.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function clear_tutorial_sign()
    for i = 1, #tutorial.objs do
        if tutorial.objs[i] ~= nil then
            obj_mark_for_deletion(tutorial.objs[i])
        end
    end
    tutorial.objs = {}
    tutorial.near = false
    ui.showTutorial = false
end

function spawn_tutorial_sign()
    if get_current_level() ~= LEVEL_CASTLE_GROUNDS then
        clear_tutorial_sign()
        return
    end
    if #tutorial.objs > 0 then return end

    local signModel = E_MODEL_WOODEN_SIGNPOST
    if signModel == nil or signModel == E_MODEL_NONE then
        signModel = E_MODEL_WOODEN_POST
    end
    if signModel == nil or signModel == E_MODEL_NONE then
        return
    end

    local bhv = id_bhvStaticObject
    if bhv == nil then
        bhv = id_bhvWoodenPost
    end
    if bhv == nil then
        bhv = id_bhvBreakableBox
    end
    if bhv == nil then return end

    local o = spawn_non_sync_object(bhv, signModel,
        TUTORIAL_SIGN.x, TUTORIAL_SIGN.y, TUTORIAL_SIGN.z,
        function(obj)
            obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
            obj.oInteractType = 0
            obj.oIntangibleTimer = -1
            obj.oDamageOrCoinValue = 0
            obj.oNumLootCoins = 0
            obj.oVelX = 0
            obj.oVelY = 0
            obj.oVelZ = 0
            obj.oForwardVel = 0
            obj.oHomeX = TUTORIAL_SIGN.x
            obj.oHomeY = TUTORIAL_SIGN.y
            obj.oHomeZ = TUTORIAL_SIGN.z
            -- Face the sign
            obj.oFaceAngleYaw = 0
            obj.oMoveAngleYaw = 0
            if obj.header ~= nil and obj.header.gfx ~= nil then
                obj.header.gfx.scale.x = 1.0
                obj.header.gfx.scale.y = 1.0
                obj.header.gfx.scale.z = 1.0
            end
        end)

    if o ~= nil then
        o.oPosX = TUTORIAL_SIGN.x
        o.oPosY = TUTORIAL_SIGN.y
        o.oPosZ = TUTORIAL_SIGN.z
        table.insert(tutorial.objs, o)
    end
end


function clear_hard_mode_sign()
    for i = 1, #hardModeSign.objs do
        if hardModeSign.objs[i] ~= nil then
            obj_mark_for_deletion(hardModeSign.objs[i])
        end
    end
    hardModeSign.objs = {}
    hardModeSign.near = false
    ui.showHardMode = false
end

function spawn_hard_mode_sign()
    if get_current_level() ~= LEVEL_CASTLE_GROUNDS then
        clear_hard_mode_sign()
        return
    end
    if #hardModeSign.objs > 0 then return end

    local signModel = E_MODEL_WOODEN_SIGNPOST
    if signModel == nil or signModel == E_MODEL_NONE then signModel = E_MODEL_WOODEN_POST end
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvWoodenPost end
    if bhv == nil then bhv = id_bhvBreakableBox end
    if signModel == nil or signModel == E_MODEL_NONE or bhv == nil then return end

    local o = spawn_non_sync_object(bhv, signModel,
        HARD_MODE_SIGN.x, HARD_MODE_SIGN.y, HARD_MODE_SIGN.z,
        function(obj)
            obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
            obj.oInteractType = 0
            obj.oIntangibleTimer = -1
            obj.oDamageOrCoinValue = 0
            obj.oNumLootCoins = 0
            obj.oVelX = 0
            obj.oVelY = 0
            obj.oVelZ = 0
            obj.oForwardVel = 0
            obj.oHomeX = HARD_MODE_SIGN.x
            obj.oHomeY = HARD_MODE_SIGN.y
            obj.oHomeZ = HARD_MODE_SIGN.z
            obj.oFaceAngleYaw = 0
            obj.oMoveAngleYaw = 0
            if obj.header ~= nil and obj.header.gfx ~= nil then
                obj.header.gfx.scale.x = 1.0
                obj.header.gfx.scale.y = 1.0
                obj.header.gfx.scale.z = 1.0
            end
        end)
    if o ~= nil then
        o.oPosX = HARD_MODE_SIGN.x
        o.oPosY = HARD_MODE_SIGN.y
        o.oPosZ = HARD_MODE_SIGN.z
        table.insert(hardModeSign.objs, o)
    end
end

function hard_mode_distance(m)
    if m == nil then return 99999 end
    local dx = m.pos.x - HARD_MODE_SIGN.x
    local dy = m.pos.y - HARD_MODE_SIGN.y
    local dz = m.pos.z - HARD_MODE_SIGN.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function dist_to_sign(m, sign)
    local dx = m.pos.x - sign.x
    local dy = m.pos.y - sign.y
    local dz = m.pos.z - sign.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function get_nearest_shop_sign(m)
    local level = get_current_level()
    local best = nil
    local bestD = 99999
    for i = 1, #SHOP_SIGNS do
        local s = SHOP_SIGNS[i]
        if s.level == level then
            local d = dist_to_sign(m, s)
            if d < bestD then
                bestD = d
                best = s
            end
        end
    end
    if best ~= nil and bestD < 280 then
        return best, bestD
    end
    return nil, bestD
end

function near_bait_shop(m)
    return shop.activeKind == "bait"
end

function near_sell_shop(m)
    return shop.activeKind == "sell"
end

function near_fireplace(m)
    local np = gNetworkPlayers[0]
    if np == nil then return false end
    if np.currLevelNum ~= LEVEL_CASTLE then return false end
    if np.currAreaIndex ~= 1 then return false end
    local x, y, z = m.pos.x, m.pos.y, m.pos.z
    if x > -400 and x < 400 and y > -50 and y < 400 and z > -600 and z < 200 then
        return true
    end
    return false
end

function destroy_fire_objs()
    for i = 1, #cook.fireObjs do
        if cook.fireObjs[i] ~= nil then
            obj_mark_for_deletion(cook.fireObjs[i])
        end
    end
    cook.fireObjs = {}
    cook.fireSpawned = false
    cook.campfireObj = nil
end

function spawn_fireplace()
    local np = gNetworkPlayers[0]
    if np == nil then return end
    if np.currLevelNum ~= LEVEL_CASTLE or np.currAreaIndex ~= 1 then
        destroy_fire_objs()
        cook.fireLevel = -1
        return
    end
    if cook.fireSpawned and cook.fireLevel == LEVEL_CASTLE and cook.campfireObj ~= nil then
        return
    end
    destroy_fire_objs()
    cook.campfireObj = nil
    cook.fireLevel = LEVEL_CASTLE

    local baseX, baseY, baseZ = 0, 0, -220
    local campModel = load_campfire_model()
    if campModel ~= nil then
        local bhv = id_bhvStaticObject
        if bhv == nil then bhv = id_bhvTree end
        if bhv ~= nil then
            local camp = spawn_non_sync_object(
                bhv,
                campModel,
                baseX, baseY, baseZ,
                function(obj)
                    obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
                    obj.oInteractType = 0
                    obj.oIntangibleTimer = -1
                    obj.header.gfx.scale.x = 0.45
                    obj.header.gfx.scale.y = 0.45
                    obj.header.gfx.scale.z = 0.45
                end
            )
            cook.campfireObj = camp
            table.insert(cook.fireObjs, camp)
        end
    end

    local flameY = baseY + 55
    local offsets = {
        {0, 0, 0}, {35, 8, 15}, {-35, 8, 15},
        {18, 20, -8}, {-18, 20, -8}, {0, 32, 8},
    }
    for i = 1, #offsets do
        local o = offsets[i]
        local flame = spawn_non_sync_object(
            id_bhvFlame,
            E_MODEL_RED_FLAME,
            baseX + o[1], flameY + o[2], baseZ + o[3],
            function(obj)
                obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
                obj.oInteractType = 0
                obj.oIntangibleTimer = -1
                obj.header.gfx.scale.x = 1.35
                obj.header.gfx.scale.y = 1.35
                obj.header.gfx.scale.z = 1.35
            end
        )
        table.insert(cook.fireObjs, flame)
    end
    if cook.campfireObj ~= nil then
        cook.fireSpawned = true
    else
        cook.fireSpawned = false
    end
end

function get_cook_recipe(record)
    if record == nil then return nil end
    local id = record.id or 0

    if id == 15 then
        return {name = "VOID FEAST", desc = "Huge rare-spawn chance", speed = 0, luck = 0, rare = 35, jump = 0, seconds = 90}
    elseif id == 25 or id == 34 then
        return {name = "MYSTIC FEAST", desc = "Massive rare-spawn chance", speed = 0, luck = 0, rare = 45, jump = 0, seconds = 90}
    elseif id == 7 or id == 9 or id == 13 or id == 21 or id == 23 or id == 24 or id == 27 then
        return {name = "LUCKY FEAST", desc = "Better rare fish odds", speed = 0, luck = 22, rare = 12, jump = 0, seconds = 90}
    elseif id == 4 or id == 8 or id == 10 or id == 14 or id == 26 or id == 29 or id == 31 or id == 33 or id == 44 then
        return {name = "POWER FEAST", desc = "Speed + stronger jumps", speed = 1, luck = 0, rare = 5, jump = 2, seconds = 100}
    elseif id == 16 or id == 17 or id == 18 or id == 19 or id == 20 then
        return {name = "HOT FEAST", desc = "Fast movement + rare odds", speed = 2, luck = 0, rare = 8, jump = 1, seconds = 90}
    else
        return {name = "SPEED FEAST", desc = "Movement speed boost", speed = 2, luck = 0, rare = 0, jump = 1, seconds = 100}
    end
end

function cook_one_fish(m, index)
    if #ui.inventory <= 0 then return false end
    index = index or 1
    if index < 1 or index > #ui.inventory then index = 1 end

    local cooked = ui.inventory[index]
    local recipe = get_cook_recipe(cooked)
    if cooked == nil or recipe == nil then return false end

    table.remove(ui.inventory, index)
    local frames = recipe.seconds * 30

    if recipe.speed > 0 then cook.boostTimer = math.max(cook.boostTimer, frames) end
    if recipe.rare > 0 then
        cook.rareTimer = math.max(cook.rareTimer, frames)
        cook.rareBonus = recipe.rare
    end
    if recipe.luck > 0 then
        cook.luckTimer = math.max(cook.luckTimer, frames)
        cook.luckBonus = recipe.luck
    end
    if recipe.jump > 0 then
        cook.jumpTimer = math.max(cook.jumpTimer, frames)
        cook.jumpBonus = recipe.jump
    end

    djui_chat_message_create(string.format(
        "Cooked %s: %s (%ds). %s",
        cooked.name or "fish", recipe.name, recipe.seconds, recipe.desc
    ))
    sfx(SOUND_GENERAL_COIN, m)
    save_progress()
    return true
end

function close_cook_menu()
    cook.menuOpen = false
    cook.selectedIndex = 1
end

function open_cook_menu()
    if #ui.inventory <= 0 then return false end
    cook.menuOpen = true
    if cook.selectedIndex < 1 or cook.selectedIndex > #ui.inventory then cook.selectedIndex = 1 end
    return true
end

function apply_cook_boost(m)
    if cook.boostTimer > 0 then
        cook.boostTimer = cook.boostTimer - 1
        if m.forwardVel > 8 then
            m.forwardVel = math.min(72, m.forwardVel + 1.15)
        end
    end

    if cook.rareTimer > 0 then cook.rareTimer = cook.rareTimer - 1 else cook.rareBonus = 0 end
    if cook.luckTimer > 0 then cook.luckTimer = cook.luckTimer - 1 else cook.luckBonus = 0 end

    if cook.jumpTimer > 0 then
        cook.jumpTimer = cook.jumpTimer - 1
        if m.action == ACT_JUMP or m.action == ACT_DOUBLE_JUMP or m.action == ACT_TRIPLE_JUMP then
            if m.vel.y > 0 and m.vel.y < 50 then m.vel.y = m.vel.y + (cook.jumpBonus or 0) * 0.18 end
        end
    else
        cook.jumpBonus = 0
    end
end

function destroy_aim_marker()
    for i = 1, #vis.aimMarkers do
        if vis.aimMarkers[i] ~= nil then
            obj_mark_for_deletion(vis.aimMarkers[i])
        end
    end
    vis.aimMarkers = {}
    vis.aimActive = false
end

function destroy_hand_fish()
    if ui.handFishObj ~= nil then
        pcall(obj_mark_for_deletion, ui.handFishObj)
        ui.handFishObj = nil
    end
end

function safe_set_scale(o, sx, sy, sz)
    if o == nil or o.header == nil or o.header.gfx == nil then return end
    o.header.gfx.scale.x = sx
    o.header.gfx.scale.y = sy
    o.header.gfx.scale.z = sz
end

function safe_set_invisible(o, hide)
    if o == nil or o.header == nil or o.header.gfx == nil or o.header.gfx.node == nil then return end
    if GRAPH_RENDER_INVISIBLE == nil then return end
    local flags = o.header.gfx.node.flags
    if flags == nil then flags = 0 end
    if hide then
        o.header.gfx.node.flags = flags | GRAPH_RENDER_INVISIBLE
    else
        o.header.gfx.node.flags = flags & ~GRAPH_RENDER_INVISIBLE
        if GRAPH_RENDER_ACTIVE ~= nil then
            o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_ACTIVE
        end
    end
end

function get_catch_fish_visual(caughtId)
    local id = caughtId or 0
    local model = E_MODEL_FISH
    local sx, sy, sz = 1.6, 1.6, 1.6
    local hx, hy, hz = 1.0, 1.0, 1.0

    if id == 1 then
        local m = E_MODEL_BUB
        if m == nil then m = E_MODEL_CYAN_FISH end
        if m ~= nil then
            model = m
            sx, sy, sz = 1.35, 1.35, 1.35
            hx, hy, hz = 1.0, 1.0, 1.0
        end
    elseif id == 3 then
        local m = load_goombafish_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 0.22, 0.22, 0.22
            hx, hy, hz = 0.16, 0.16, 0.16
        end
    elseif id == 5 then
        local m = load_cherrycheep_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 18.0, 18.0, 18.0
            hx, hy, hz = 12.0, 12.0, 12.0
        else
            local bm = E_MODEL_BUB
            if bm == nil then bm = E_MODEL_CYAN_FISH end
            if bm ~= nil then
                model = bm
                sx, sy, sz = 1.35, 1.35, 1.35
                hx, hy, hz = 1.0, 1.0, 1.0
            end
        end
    elseif id == 9 then
        local m = load_goldcheep_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 18.0, 18.0, 18.0
            hx, hy, hz = 12.0, 12.0, 12.0
        end
    elseif id == 45 then
        local m = load_newcheep_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 18.0, 18.0, 18.0
            hx, hy, hz = 12.0, 12.0, 12.0
        end
    elseif id == 16 or id == 17 or id == 19 or id == 20 then
        local m = load_lavacheep_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 18.0, 18.0, 18.0
            hx, hy, hz = 12.0, 12.0, 12.0
        end
    elseif id == 4 or id == 10 or id == 14 then
        if E_MODEL_UNAGI ~= nil then
            model = E_MODEL_UNAGI
            sx, sy, sz = 0.50, 0.50, 0.50
            hx, hy, hz = 0.32, 0.32, 0.32
        end
    elseif id == 46 then
        local m = load_eel_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 0.018, 0.018, 0.018
            hx, hy, hz = 0.014, 0.014, 0.014
        end
    elseif id == 18 then
        local m = load_eellava_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 0.018, 0.018, 0.018
            hx, hy, hz = 0.014, 0.014, 0.014
        end
    elseif id == 6 then
        local m = load_fishab_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 2.2, 2.2, 2.2
            hx, hy, hz = 1.5, 1.5, 1.5
        end
    elseif id == 7 then
        local sm = E_MODEL_STAR
        if sm == nil then sm = E_MODEL_TRANSPARENT_STAR end
        if sm == nil then sm = E_MODEL_FISH end
        if sm ~= nil then
            model = sm
            sx, sy, sz = 0.85, 0.85, 0.85
            hx, hy, hz = 0.60, 0.60, 0.60
        end
    elseif id == 47 then
        local m = load_fish4_model()
        if m ~= nil then
            model = m
            sx, sy, sz = 0.008, 0.008, 0.008
            hx, hy, hz = 0.006, 0.006, 0.006
        end
    elseif id == 8 then
        if E_MODEL_BUBBA ~= nil then
            model = E_MODEL_BUBBA
            sx, sy, sz = 0.55, 0.55, 0.55
            hx, hy, hz = 0.40, 0.40, 0.40
        end
    elseif id == 29 then
        local hm = E_MODEL_SUSHI
        if hm == nil then hm = E_MODEL_BUBBA end
        if hm == nil then hm = E_MODEL_FISH end
        if hm ~= nil then
            model = hm
            sx, sy, sz = 0.70, 0.70, 0.70
            hx, hy, hz = 0.50, 0.50, 0.50
        end
    elseif id == 44 then
        local pm = load_pike_model()
        if pm ~= nil then
            model = pm
            sx, sy, sz = 0.020, 0.020, 0.020
            hx, hy, hz = 0.016, 0.016, 0.016
        end
    end

    if model == nil then model = E_MODEL_FISH end
    return model, sx, sy, sz, hx, hy, hz
end

------------------------------------------------------------------------
-- Fish toss / hold / re-toss
-- On a successful catch, spawn the fish model at the water/bobber and
-- toss it toward the player (shore / near feet). Walk up and press B
-- to pick it up and hold it; press B again while holding to toss it.
------------------------------------------------------------------------
local FISH_TOSS_MAX = 8
local FISH_TOSS_LIFETIME = 1200  -- frames before auto-despawn on ground
local FISH_TOSS_PICKUP_DIST = 170
local FISH_TOSS_GRAVITY = 2.2
local FISH_TOSS_BOUNCE = 0.35

function fish_toss_floor_y(x, y, z)
    local fy = nil
    if find_floor_height ~= nil then
        local ok, h = pcall(find_floor_height, x, y + 50, z)
        if ok and h ~= nil then fy = h end
    end
    if fy == nil and find_floor ~= nil then
        local ok, floor, height = pcall(find_floor, x, y + 50, z)
        if ok and height ~= nil then fy = height end
    end
    if fy == nil then
        fy = y - 200
    end
    return fy
end

function destroy_fish_toss(entry)
    if entry == nil then return end
    if entry.obj ~= nil then
        pcall(obj_mark_for_deletion, entry.obj)
        entry.obj = nil
    end
end

function clear_all_fish_tosses()
    if vis.fishRagdolls == nil then
        vis.fishRagdolls = {}
    else
        for i = 1, #vis.fishRagdolls do
            destroy_fish_toss(vis.fishRagdolls[i])
        end
        vis.fishRagdolls = {}
    end
    if vis.candyDrops ~= nil then
        for i = 1, #vis.candyDrops do
            local e = vis.candyDrops[i]
            if e ~= nil and e.obj ~= nil then
                pcall(obj_mark_for_deletion, e.obj)
            end
        end
        vis.candyDrops = {}
    end
    -- also clear held fish
    if vis.heldFish ~= nil then
        if vis.heldFish.obj ~= nil then
            pcall(obj_mark_for_deletion, vis.heldFish.obj)
        end
        vis.heldFish = nil
    end
end

-- aliases used by level/warp hooks
function clear_all_fish_ragdolls()
    clear_all_fish_tosses()
end

function make_fish_toss_object(model, x, y, z, sx, sy, sz)
    local bhv = id_bhvStaticObject
    if bhv == nil then bhv = id_bhvYellowCoin end
    if bhv == nil then return nil end
    local ok, o = pcall(spawn_non_sync_object, bhv, model, x, y, z, function(obj)
        obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        obj.oInteractType = 0
        obj.oIntangibleTimer = -1
        obj.oDamageOrCoinValue = 0
        obj.oNumLootCoins = 0
        obj.oOpacity = 255
        obj.oVelX = 0
        obj.oVelY = 0
        obj.oVelZ = 0
        safe_set_scale(obj, sx, sy, sz)
        safe_set_invisible(obj, false)
    end)
    if not ok or o == nil then return nil end
    o.oPosX = x
    o.oPosY = y
    o.oPosZ = z
    o.oOpacity = 255
    safe_set_scale(o, sx, sy, sz)
    safe_set_invisible(o, false)
    return o
end

--- Spawn a fish model tossed from water toward the player (on catch).

local CANDY_DROP_MAX = 24
local CANDY_PICKUP_DIST = 140
local CANDY_SCALE = 1.6

function load_candy_model_by_kind(kind)
    if kind == "B" then return load_candyb_model() end
    if kind == "C" then return load_candyc_model() end
    return load_candya_model()
end


