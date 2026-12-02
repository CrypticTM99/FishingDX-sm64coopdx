-- FDX runtime state: vis, boats tables and related helpers before travel dest
vis = {
    rodObj = nil,
    rodTipObj = nil,
    bobberObj = nil,
    aimMarkers = {},
    aimHoldFrames = 0,
    wasHoldingL = false,
    aimActive = false,
    fishObj = nil,
    shopSignsSpawned = false,
    lastShopLevel = -1,
    castBaitId = 0,
    fishRespawnCooldown = 0,
    rodRespawnCooldown = 0,
    -- Active tossed / held fish objects
    fishRagdolls = {},
    candyDrops = {},
}

function ensure_sync()
    local pst = gPlayerSyncTable[0]
    if pst == nil then
        return {
            fishInit = true,
            bait = 8,
            bait1 = 8,
            bait2 = 0,
            bait3 = 0,
            bait4 = 0,
            bait5 = 0,
            activeBait = 1,
            fishState = STATE.IDLE,
            fishTimer = 0,
            biteTimer = 0,
            miniProgress = 0,
            caughtId = 0,
            castPrompt = false,
            rodTier = 1,
            rodMaxUnlocked = 1,
            wallet = 0,
            prestige = 0,
            hardMode = false,
            fdxResetSeq = 0,
        }
    end
    if pst.fishInit ~= true then
        pst.fishInit = true
        pst.bait = 8
        pst.bait1 = 8
        pst.bait2 = 0
        pst.bait3 = 0
        pst.bait4 = 0
        pst.bait5 = 0
        pst.activeBait = 1
        pst.fishState = STATE.IDLE
        pst.fishTimer = 0
        pst.biteTimer = 0
        pst.miniProgress = 0
        pst.caughtId = 0
        pst.castPrompt = false
        pst.rodTier = 1
        pst.rodMaxUnlocked = 1
        pst.prestige = 0
        pst.hardMode = false
        pst.fdxResetSeq = 0
        pst.wallet = 0
    end
    if pst.wallet == nil then pst.wallet = 0 end
    if type(pst.wallet) == "number" then
        if pst.wallet > get_max_coins() then pst.wallet = get_max_coins() end
        if pst.wallet < 0 then pst.wallet = 0 end
    else
        pst.wallet = 0
    end
    if pst.bait1 == nil then pst.bait1 = pst.bait or 8 end
    if pst.bait2 == nil then pst.bait2 = 0 end
    if pst.bait3 == nil then pst.bait3 = 0 end
    if pst.bait4 == nil then pst.bait4 = 0 end
    if pst.activeBait == nil then pst.activeBait = 1 end
    pst.bait = (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0)
    if pst.fishState == nil then pst.fishState = STATE.IDLE end
    if pst.fishTimer == nil then pst.fishTimer = 0 end
    if pst.biteTimer == nil then pst.biteTimer = 0 end
    if pst.miniProgress == nil then pst.miniProgress = 0 end
    if pst.caughtId == nil then pst.caughtId = 0 end
    if pst.castPrompt == nil then pst.castPrompt = false end
    if pst.rodTier == nil then pst.rodTier = 1 end
    if pst.rodMaxUnlocked == nil then pst.rodMaxUnlocked = pst.rodTier or 1 end
    if type(pst.rodTier) == "number" and pst.rodTier >= 1 and pst.rodTier <= #ROD_TIERS then
        rodTier = math.floor(pst.rodTier)
    else
        rodTier = 1
        pst.rodTier = 1
    end
    if type(pst.rodMaxUnlocked) ~= "number" or pst.rodMaxUnlocked < 1 then
        pst.rodMaxUnlocked = 1
    end
    if pst.rodMaxUnlocked < rodTier then
        pst.rodMaxUnlocked = rodTier
    end
    if pst.rodMaxUnlocked > #ROD_TIERS then
        pst.rodMaxUnlocked = #ROD_TIERS
    end

    load_progress_into_pst(pst)
    fix_active_bait(pst)
    return pst
end

function clear_rod_visuals()
    if vis.rodObj ~= nil then
        obj_mark_for_deletion(vis.rodObj)
        vis.rodObj = nil
    end
    if vis.rodTipObj ~= nil then
        obj_mark_for_deletion(vis.rodTipObj)
        vis.rodTipObj = nil
    end
end

function set_rod_tier(tier, announce)
    local pst = ensure_sync()
    local maxU = pst.rodMaxUnlocked or 1
    if tier < 1 then tier = 1 end
    if tier > maxU then tier = maxU end
    if tier > #ROD_TIERS then tier = #ROD_TIERS end
    if tier == rodTier then
        return false
    end
    rodTier = tier
    pst.rodTier = tier
    clear_rod_visuals()
    queue_save()
    if announce then
        local style = ROD_TIERS[rodTier]
        local name = style and style.name or ("Tier " .. tostring(tier))
        djui_chat_message_create("Rod equipped: " .. name)
    end
    return true
end

function cycle_rod_left()
    local pst = ensure_sync()
    local maxU = pst.rodMaxUnlocked or 1
    if maxU <= 1 then
        djui_chat_message_create("Only Wood rod unlocked. Upgrade at the Fish Market.")
        return
    end
    local nextTier = rodTier - 1
    if nextTier < 1 then
        nextTier = maxU
    end
    set_rod_tier(nextTier, true)
end

function cycle_rod_right()
    local pst = ensure_sync()
    local maxU = pst.rodMaxUnlocked or 1
    if maxU <= 1 then
        return
    end
    local nextTier = rodTier + 1
    if nextTier > maxU then
        nextTier = 1
    end
    set_rod_tier(nextTier, true)
end

function get_bait_count(pst, baitId)
    if baitId == 1 then return pst.bait1 or 0 end
    if baitId == 2 then return pst.bait2 or 0 end
    if baitId == 3 then return pst.bait3 or 0 end
    if baitId == 4 then return pst.bait4 or 0 end
    if baitId == 5 then return pst.bait5 or 0 end
    return 0
end

function set_bait_count(pst, baitId, n)
    if n < 0 then n = 0 end
    if baitId == 1 then pst.bait1 = n
    elseif baitId == 2 then pst.bait2 = n
    elseif baitId == 3 then pst.bait3 = n
    elseif baitId == 4 then pst.bait4 = n
    elseif baitId == 5 then pst.bait5 = n end
    pst.bait = (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0) + (pst.bait5 or 0)
    queue_save()
end

function total_bait(pst)
    return (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0) + (pst.bait5 or 0)
end


function consume_active_bait(pst)
    fix_active_bait(pst)
    local id = pst.activeBait or 1
    local n = get_bait_count(pst, id)
    if n <= 0 then return false end
    set_bait_count(pst, id, n - 1)
    vis.castBaitId = id
    fix_active_bait(pst)
    queue_save()
    return true
end

function refund_cast_bait(pst)
    if vis.castBaitId == nil or vis.castBaitId < 1 then
        vis.castBaitId = 0
        return false
    end
    local id = vis.castBaitId
    vis.castBaitId = 0
    local n = get_bait_count(pst, id)
    if n >= get_max_bait() then
        return false
    end
    set_bait_count(pst, id, n + 1)
    fix_active_bait(pst)
    queue_save()
    return true
end

function clear_cast_bait()
    vis.castBaitId = 0
end

function get_rod_style()
    local s = ROD_TIERS[rodTier]
    if s == nil then
        rodTier = 1
        s = ROD_TIERS[1]
    end
    if s.useWoodRod then
        return {
            name = s.name,
            body = load_wood_rod_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            cost = s.cost,
            luck = s.luck,
            useWoodRod = true,
        }
    end
    if s.useLegendaryRod then
        return {
            name = s.name,
            body = load_legendary_rod_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            ox = s.ox or 0,
            oy = s.oy or 0,
            oz = s.oz or 0,
            cost = s.cost,
            luck = s.luck,
            useLegendaryRod = true,
        }
    end
    if s.useMetalPole then
        return {
            name = s.name,
            body = load_metal_pole_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            cost = s.cost,
            luck = s.luck,
            useMetalPole = true,
        }
    end
    if s.useMythicRod then
        return {
            name = s.name,
            body = load_mythic_rod_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            ox = s.ox or 0,
            oy = s.oy or 0,
            oz = s.oz or 0,
            cost = s.cost,
            luck = s.luck,
            useMythicRod = true,
        }
    end
    if s.useMasterPole then
        return {
            name = s.name,
            body = load_master_pole_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            cost = s.cost,
            luck = s.luck,
            useMasterPole = true,
        }
    end
    if s.useGoldPole then
        return {
            name = s.name,
            body = load_gold_pole_model(),
            bx = s.bx,
            by = s.by,
            bz = s.bz,
            cost = s.cost,
            luck = s.luck,
            useGoldPole = true,
        }
    end
    return s
end

function get_next_rod_tier()
    local pst = gPlayerSyncTable[0]
    local maxU = 1
    if pst ~= nil and type(pst.rodMaxUnlocked) == "number" then
        maxU = pst.rodMaxUnlocked
    end
    if maxU >= #ROD_TIERS then
        return nil
    end
    return ROD_TIERS[maxU + 1]
end

function get_wallet()
    local pst = ensure_sync()
    local w = pst.wallet or 0
    if type(w) ~= "number" then w = 0 end
    if w > get_max_coins() then w = get_max_coins() end
    if w < 0 then w = 0 end
    return w
end

function set_wallet(amount)
    local pst = ensure_sync()
    if amount == nil then amount = 0 end
    if type(amount) ~= "number" then amount = 0 end
    if amount > get_max_coins() then amount = get_max_coins() end
    if amount < 0 then amount = 0 end
    pst.wallet = amount
    queue_save()
    return pst.wallet
end

function add_wallet(amount)
    if amount == nil or amount == 0 then return 0 end
    local before = get_wallet()
    local after = before + amount
    set_wallet(after)
    return get_wallet() - before
end

function spend_wallet(amount)
    if amount == nil or amount <= 0 then return true end
    local w = get_wallet()
    if w < amount then return false end
    set_wallet(w - amount)
    return true
end

function maybe_seed_wallet_from_coins(m)
    local pst = ensure_sync()
    if pst.walletSeeded == true then return end
    pst.walletSeeded = true
    if storage_load_num("fdx_saved", 0) == 1 then return end
    if (pst.wallet or 0) > 0 then return end
    if m ~= nil and m.numCoins ~= nil and m.numCoins > 0 then
        set_wallet(m.numCoins)
    end
end

function try_upgrade_rod(m)
    local pst = ensure_sync()
    local maxU = pst.rodMaxUnlocked or 1
    if maxU >= #ROD_TIERS then
        local top = ROD_TIERS[#ROD_TIERS]
        djui_chat_message_create("Rod is already maxed: " .. (top and top.name or "Max"))
        return false
    end
    local newTier = maxU + 1
    local nextStyle = ROD_TIERS[newTier]
    if nextStyle == nil then
        local top = ROD_TIERS[#ROD_TIERS]
        djui_chat_message_create("Rod is already maxed: " .. (top and top.name or "Max"))
        return false
    end
    if get_wallet == nil or spend_wallet == nil then
        djui_chat_message_create("Money system failed to load. Re-enable Fishing DX.")
        return false
    end
    local wallet = get_wallet()
    if wallet < nextStyle.cost then
        djui_chat_message_create(string.format(
            "Need $%d for %s rod. You have $%d / $%d.",
            nextStyle.cost, nextStyle.name, wallet, get_max_coins()
        ))
        return false
    end
    if not spend_wallet(nextStyle.cost) then
        return false
    end
    pst.rodMaxUnlocked = newTier
    rodTier = newTier
    pst.rodTier = newTier
    clear_rod_visuals()
    save_progress()
    djui_chat_message_create(string.format(
        "Rod unlocked & equipped: %s! (-$%d)  Balance: $%d / $%d",
        nextStyle.name, nextStyle.cost, get_wallet(), get_max_coins()
    ))
    djui_chat_message_create("Left D-Pad cycles unlocked rods")
    sfx(SOUND_GENERAL_COIN, m)
    return true
end

function get_player_name()
    local np = gNetworkPlayers[0]
    if np ~= nil and np.name ~= nil and tostring(np.name) ~= "" then
        return tostring(np.name)
    end
    return "Mario"
end

function get_current_level()
    local np = gNetworkPlayers[0]
    if np ~= nil then
        return np.currLevelNum
    end
    return 0
end


local id_bhvDDDBoatIdle = hook_behavior(nil, OBJ_LIST_DEFAULT, true,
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
        obj.oHomeX = obj.oPosX
        obj.oHomeY = obj.oPosY
        obj.oHomeZ = obj.oPosZ
        obj.oFaceAnglePitch = 0x400
        obj.oMoveAnglePitch = 0x400
        obj.oFaceAngleRoll = 0
        obj.oMoveAngleRoll = 0
    end,
    function(obj)
        if obj == nil or obj.activeFlags == nil or obj.activeFlags == 0 then return end

        local t = get_global_timer()
        local bob = math.sin(t / 38.0) * 4.0 + math.sin(t / 73.0 + 1.15) * 1.5
        local pitch = 0x400 + math.floor(math.sin(t / 58.0) * 0x70)
        local roll = math.floor(math.sin(t / 67.0 + 0.8) * 0x90)

        obj.oPosX = obj.oHomeX
        obj.oPosY = obj.oHomeY + bob
        obj.oPosZ = obj.oHomeZ
        obj.oFaceAnglePitch = pitch
        obj.oMoveAnglePitch = pitch
        obj.oFaceAngleRoll = roll
        obj.oMoveAngleRoll = roll
    end,
    "bhvDDDBoatIdle")

boats = {
    travel = nil,
    travelParts = {},
    travelLevel = -1,
    travelCols = {}, -- invisible solid pads under CG stage-select boat
    menuOpen = false,
    index = 1,
    cooldown = 0,
    ddd = nil,
    dddCols = {},
    dddLevel = 1,
    boat3 = nil,
    boat3Cols = {},
    -- JRB custom Boat_geo dock (same mesh as DDD)
    jrb = nil,
    jrbCols = {},
    jrbLevel = -1,
}

pendingTravel = {
    active = false,
    level = 0,
    area = 1,
    frames = 0,
    x = 0,
    y = -10,
    z = 0,
    yaw = 0,
}

local travelWarpGuard = {
    active = false,
    level = 0,
    frames = 0,
}


