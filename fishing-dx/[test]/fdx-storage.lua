-- FDX storage: save/load, achievements, session banners init
function storage_save_num(key, value)
    if mod_storage_save_number ~= nil then
        mod_storage_save_number(key, value or 0)
    elseif mod_storage_save ~= nil then
        mod_storage_save(key, tostring(value or 0))
    end
end

function storage_load_num(key, default)
    if mod_storage_load_number ~= nil then
        local v = mod_storage_load_number(key)
        if v ~= nil then return v end
    end
    if mod_storage_load ~= nil then
        local s = mod_storage_load(key)
        if s ~= nil and s ~= "" then
            local n = tonumber(s)
            if n ~= nil then return n end
        end
    end
    return default
end

function storage_save_str(key, value)
    if mod_storage_save ~= nil then
        mod_storage_save(key, value or "")
    end
end

function storage_load_str(key, default)
    if mod_storage_load ~= nil then
        local s = mod_storage_load(key)
        if s ~= nil then return s end
    end
    return default or ""
end

function serialize_inventory()
    local parts = {}
    for i = 1, #ui.inventory do
        local r = ui.inventory[i]
        if r ~= nil then
            local name = tostring(r.name or "Fish"):gsub("[|;]", "")
            local voidFlag = (r.isVoid and 1) or 0
            local decayLeft = r.decayLeft or 0
            table.insert(parts, string.format(
                "%d|%s|%.1f|%.1f|%d|%d|%d",
                r.id or 0, name, r.size or 0, r.weight or 0, r.value or 0, voidFlag, decayLeft
            ))
        end
    end
    return table.concat(parts, ";")
end

function deserialize_inventory(str)
    ui.inventory = {}
    if str == nil or str == "" then return end
    for row in string.gmatch(str, "[^;]+") do
        local id, name, size, weight, value, voidFlag, decayLeft = string.match(
            row, "^(%d+)|([^|]+)|([%d%.]+)|([%d%.]+)|(%d+)|(%d*)|(%d*)$"
        )
        if id == nil then
            id, name, size, weight, value = string.match(row, "^(%d+)|([^|]+)|([%d%.]+)|([%d%.]+)|(%d+)$")
        end
        if id ~= nil then
            local rec = {
                id = tonumber(id) or 0,
                name = name or "Fish",
                size = tonumber(size) or 0,
                weight = tonumber(weight) or 0,
                value = tonumber(value) or 0,
            }
            if voidFlag ~= nil and voidFlag ~= "" and tonumber(voidFlag) == 1 then
                rec.isVoid = true
                rec.decayLeft = tonumber(decayLeft) or 5400
            end
            table.insert(ui.inventory, rec)
        end
    end
end


-- Achievements (15 + mystery ???)
ACHIEVEMENTS = {
    {id = "first_catch", name = "First Catch", desc = "Catch your first fish"},
    {id = "catches_10", name = "Getting Hooked", desc = "Catch 10 fish"},
    {id = "catches_50", name = "Dedicated Angler", desc = "Catch 50 fish"},
    {id = "catches_100", name = "Master Fisher", desc = "Catch 100 fish"},
    {id = "earn_500", name = "Market Regular", desc = "Earn $500 from selling fish"},
    {id = "earn_2000", name = "Big Haul", desc = "Earn $2000 from selling fish"},
    {id = "rod_metal", name = "Iron Will", desc = "Unlock the Metal rod"},
    {id = "rod_gold", name = "Golden Line", desc = "Unlock the Gold rod"},
    {id = "rod_legend", name = "Legend in the Making", desc = "Unlock the Legendary rod"},
    {id = "streak_3", name = "On a Roll", desc = "Get a 3+ catch streak"},
    {id = "heavy_50", name = "Heavy Hitter", desc = "Catch a fish weighing 50 kg or more"},
    {id = "size_80", name = "Trophy Length", desc = "Catch a fish 80 cm or longer"},
    {id = "explorer", name = "Stage Hopper", desc = "Catch fish in 5 different stages"},
    {id = "barbed", name = "Barbed Ambition", desc = "Land a catch using a Barbed Hook"},
    {id = "prestige_1", name = "Prestige Bound", desc = "Reach Prestige 1"},
    {id = "mystery", name = "???", desc = "Catch a mystery fish", secret = true},
}

local achState = {
    unlocked = {},
    totalCatches = 0,
    totalEarned = 0,
    levelsBit = 0,
    loaded = false,
}

local function ach_level_bit(level)
    if level == nil then return 0 end
    local map = {
        [LEVEL_CASTLE_GROUNDS] = 1,
        [LEVEL_BOB] = 2,
        [LEVEL_WF] = 4,
        [LEVEL_JRB] = 8,
        [LEVEL_CCM] = 16,
        [LEVEL_BBH] = 32,
        [LEVEL_HMC] = 64,
        [LEVEL_LLL] = 128,
        [LEVEL_SSL] = 256,
        [LEVEL_DDD] = 512,
        [LEVEL_SL] = 1024,
        [LEVEL_WDW] = 2048,
        [LEVEL_TTM] = 4096,
        [LEVEL_THI] = 8192,
        [LEVEL_TTC] = 16384,
        [LEVEL_RR] = 32768,
        [LEVEL_PSS] = 65536,
    }
    return map[level] or 0
end

local function ach_count_levels(bits)
    local n = 0
    local v = bits or 0
    while v > 0 do
        if (v % 2) == 1 then n = n + 1 end
        v = math.floor(v / 2)
    end
    return n
end

function ach_is_unlocked(id)
    return achState.unlocked[id] == true
end

function ach_unlock(id)
    if id == nil or achState.unlocked[id] then return false end
    local def = nil
    for i = 1, #ACHIEVEMENTS do
        if ACHIEVEMENTS[i].id == id then def = ACHIEVEMENTS[i]; break end
    end
    if def == nil then return false end
    achState.unlocked[id] = true
    local label = def.name
    if def.secret then label = def.name .. " (" .. def.desc .. ")" end
    djui_chat_message_create(string.format("[Achievement] %s - %s", label, def.desc))
    if sfx ~= nil then
        local m = gMarioStates[0]
        if m ~= nil then sfx(SOUND_MENU_STAR_SOUND, m) end
    end
    queue_save()
    return true
end

function ach_serialize()
    local parts = {}
    for i = 1, #ACHIEVEMENTS do
        local id = ACHIEVEMENTS[i].id
        if achState.unlocked[id] then table.insert(parts, id) end
    end
    return table.concat(parts, ",")
end

function ach_deserialize(s)
    achState.unlocked = {}
    if s == nil or s == "" then return end
    for token in string.gmatch(s, "[^,]+") do
        achState.unlocked[token] = true
    end
end

function ach_check_progress()
    local pst = gPlayerSyncTable[0]
    if achState.totalCatches >= 1 then ach_unlock("first_catch") end
    if achState.totalCatches >= 10 then ach_unlock("catches_10") end
    if achState.totalCatches >= 50 then ach_unlock("catches_50") end
    if achState.totalCatches >= 100 then ach_unlock("catches_100") end
    if achState.totalEarned >= 500 then ach_unlock("earn_500") end
    if achState.totalEarned >= 2000 then ach_unlock("earn_2000") end
    if pst ~= nil then
        local maxR = math.floor(tonumber(pst.rodMaxUnlocked) or 1)
        if maxR >= 2 then ach_unlock("rod_metal") end
        if maxR >= 5 then ach_unlock("rod_gold") end
        if maxR >= 7 then ach_unlock("rod_legend") end
        if (tonumber(pst.prestige) or 0) >= 1 then ach_unlock("prestige_1") end
    end
    if ach_count_levels(achState.levelsBit) >= 5 then ach_unlock("explorer") end
end

function ach_on_catch(record)
    if record == nil then return end
    achState.totalCatches = (achState.totalCatches or 0) + 1
    local bit = ach_level_bit(get_current_level())
    if bit ~= 0 then achState.levelsBit = (achState.levelsBit or 0) | bit end
    if (record.weight or 0) >= 50 then ach_unlock("heavy_50") end
    if (record.size or 0) >= 80 then ach_unlock("size_80") end
    if record.isMystery then ach_unlock("mystery") end
    if vis ~= nil and vis.castBaitId == 5 then ach_unlock("barbed") end
    if (ui.catchStreak or 0) >= 3 then ach_unlock("streak_3") end
    ach_check_progress()
    queue_save()
end

function ach_on_sell(gained)
    achState.totalEarned = (achState.totalEarned or 0) + (gained or 0)
    ach_check_progress()
    queue_save()
end

function ach_list_to_chat()
    local unlocked = 0
    for i = 1, #ACHIEVEMENTS do
        if achState.unlocked[ACHIEVEMENTS[i].id] then unlocked = unlocked + 1 end
    end
    djui_chat_message_create(string.format("--- Achievements (%d/%d) ---", unlocked, #ACHIEVEMENTS))
    for i = 1, #ACHIEVEMENTS do
        local a = ACHIEVEMENTS[i]
        local done = achState.unlocked[a.id] == true
        if a.secret and not done then
            djui_chat_message_create(string.format("[ ] ??? - %s", "????????????"))
        elseif done then
            djui_chat_message_create(string.format("[x] %s - %s", a.name, a.desc))
        else
            djui_chat_message_create(string.format("[ ] %s - %s", a.name, a.desc))
        end
    end
    djui_chat_message_create(string.format("Stats: %d catches, $%d earned, %d stages",
        achState.totalCatches or 0, achState.totalEarned or 0, ach_count_levels(achState.levelsBit)))
end

function save_progress()
    local pst = gPlayerSyncTable[0]
    if pst == nil then return end
    storage_save_num("fdx_wallet", pst.wallet or 0)
    storage_save_num("fdx_bait1", pst.bait1 or 0)
    storage_save_num("fdx_bait2", pst.bait2 or 0)
    storage_save_num("fdx_bait3", pst.bait3 or 0)
    storage_save_num("fdx_bait4", pst.bait4 or 0)
    storage_save_num("fdx_bait5", pst.bait5 or 0)
    storage_save_num("fdx_activeBait", pst.activeBait or 1)
    storage_save_num("fdx_rodTier", pst.rodTier or 1)
    storage_save_num("fdx_rodMax", pst.rodMaxUnlocked or 1)
    storage_save_num("fdx_prestige", pst.prestige or 0)
    storage_save_num("fdx_hardMode", pst.hardMode and 1 or 0)
    storage_save_str("fdx_inv", serialize_inventory())
    storage_save_str("fdx_pr_name", ui.personalRecord.name or "")
    storage_save_num("fdx_pr_size", ui.personalRecord.size or 0)
    storage_save_num("fdx_pr_weight", ui.personalRecord.weight or 0)
    storage_save_str("fdx_ach", ach_serialize())
    storage_save_num("fdx_ach_catches", achState.totalCatches or 0)
    storage_save_num("fdx_ach_earned", achState.totalEarned or 0)
    storage_save_num("fdx_ach_levels", achState.levelsBit or 0)
    storage_save_num("fdx_saved", 1)
end

function queue_save()
    ui.saveCooldown = 30
end

function load_progress_into_pst(pst)
    if ui.progressLoaded or pst == nil then return end
    ui.progressLoaded = true

    local hasSave = storage_load_num("fdx_saved", 0)
    if hasSave ~= 1 then
        return
    end

    pst.wallet = storage_load_num("fdx_wallet", pst.wallet or 0)
    if pst.wallet > get_max_coins() then pst.wallet = get_max_coins() end
    if pst.wallet < 0 then pst.wallet = 0 end

    pst.bait1 = storage_load_num("fdx_bait1", pst.bait1 or 0)
    pst.bait2 = storage_load_num("fdx_bait2", pst.bait2 or 0)
    pst.bait3 = storage_load_num("fdx_bait3", pst.bait3 or 0)
    pst.bait4 = storage_load_num("fdx_bait4", pst.bait4 or 0)
    pst.bait5 = storage_load_num("fdx_bait5", pst.bait5 or 0)
    pst.activeBait = storage_load_num("fdx_activeBait", 1)
    if pst.activeBait < 1 or pst.activeBait > #BAIT_TYPES then
        pst.activeBait = 1
    end

    pst.rodTier = storage_load_num("fdx_rodTier", 1)
    pst.rodMaxUnlocked = storage_load_num("fdx_rodMax", pst.rodTier or 1)
    if pst.rodTier < 1 then pst.rodTier = 1 end
    if pst.rodTier > #ROD_TIERS then pst.rodTier = #ROD_TIERS end
    if pst.rodMaxUnlocked < pst.rodTier then pst.rodMaxUnlocked = pst.rodTier end
    if pst.rodMaxUnlocked > #ROD_TIERS then pst.rodMaxUnlocked = #ROD_TIERS end

    deserialize_inventory(storage_load_str("fdx_inv", ""))
    ui.personalRecord.name = storage_load_str("fdx_pr_name", "")
    ui.personalRecord.size = storage_load_num("fdx_pr_size", 0)
    ui.personalRecord.weight = storage_load_num("fdx_pr_weight", 0)
    ach_deserialize(storage_load_str("fdx_ach", ""))
    achState.totalCatches = storage_load_num("fdx_ach_catches", 0)
    achState.totalEarned = storage_load_num("fdx_ach_earned", 0)
    achState.levelsBit = storage_load_num("fdx_ach_levels", 0)
    achState.loaded = true
    ui.textScale = clamp_text_scale(storage_load_num("fdx_text_scale", ui.textScale or 1.1))

    pst.bait = (pst.bait1 or 0) + (pst.bait2 or 0) + (pst.bait3 or 0) + (pst.bait4 or 0)
    rodTier = pst.rodTier
end

function reset_fishing_progress(pst)
    if pst == nil then return end
    pst.wallet = 0
    pst.bait1 = 0
    pst.bait2 = 0
    pst.bait3 = 0
    pst.bait4 = 0
    pst.bait = 0
    pst.activeBait = 1
    pst.rodTier = 1
    pst.rodMaxUnlocked = 1
    pst.prestige = 0
    pst.hardMode = false
    reset_fishing_state(pst)
    ui.inventory = {}
    ui.personalRecord = {name = "", size = 0, weight = 0}
    ui.catchStreak = 0
    ui.lastCaught = {name = "", size = 0, weight = 0, value = 0, isVoid = false}
    ui.showInventory = false
    ui.showFishMap = false
    ui.showTutorial = false
    ui.showHardMode = false
    ui.lockedPos = nil
    ui.lastPrestige = 0
    save_progress()
end

function apply_admin_progress_updates(pst)
    if pst == nil then return end
    local seq = pst.fdxResetSeq or 0
    if seq > (ui.lastResetSeq or 0) then
        ui.lastResetSeq = seq
        reset_fishing_progress(pst)
        djui_chat_message_create("Your Fishing DX progress was reset by the host.")
        return
    end
    local prestige = math.floor(tonumber(pst.prestige) or 0)
    if prestige < 0 then prestige = 0 end
    if prestige > MAX_PRESTIGE then prestige = MAX_PRESTIGE end
    if prestige ~= (ui.lastPrestige or 0) then
        ui.lastPrestige = prestige
        queue_save()
    end
end

function get_fishing_challenge_level(pst, baseDifficulty)
    local d = math.floor(tonumber(baseDifficulty) or 1)
    d = d + math.floor(tonumber(pst and pst.prestige or 0) or 0)
    if pst ~= nil and pst.hardMode then d = d + 1 end
    if pst ~= nil then
        local bt = get_bait_type(pst.activeBait or 1)
        if bt ~= nil and bt.diffAdd ~= nil then
            d = d + math.floor(bt.diffAdd)
        end
    end
    if d > 5 then d = 5 end
    if d < 1 then d = 1 end
    return d
end

function equip_bait(pst, baitId, silent)
    if pst == nil then return false end
    baitId = math.floor(tonumber(baitId) or 1)
    if baitId < 1 or baitId > #BAIT_TYPES then return false end
    local n = 0
    if baitId == 1 then n = pst.bait1 or 0
    elseif baitId == 2 then n = pst.bait2 or 0
    elseif baitId == 3 then n = pst.bait3 or 0
    elseif baitId == 4 then n = pst.bait4 or 0
    elseif baitId == 5 then n = pst.bait5 or 0
    end
    local btCheck = get_bait_type(baitId)
    if not is_bait_unlocked(btCheck, pst) then
        if not silent then
            djui_chat_message_create(btCheck.name .. " unlocks after you get the Gold rod.")
        end
        return false
    end
    if n <= 0 then
        if not silent then
            local bt = get_bait_type(baitId)
            djui_chat_message_create("No " .. bt.name .. " left. Buy some at a Bait Shop.")
        end
        return false
    end
    pst.activeBait = baitId
    queue_save()
    if not silent then
        local bt = get_bait_type(baitId)
        djui_chat_message_create("Equipped bait: " .. bt.name .. " (x" .. tostring(n) .. ")")
    end
    return true
end

function fix_active_bait(pst)
    if pst == nil then return end
    local id = pst.activeBait or 1
    local function count(i)
        if i == 1 then return pst.bait1 or 0 end
        if i == 2 then return pst.bait2 or 0 end
        if i == 3 then return pst.bait3 or 0 end
        if i == 4 then return pst.bait4 or 0 end
        if i == 5 then return pst.bait5 or 0 end
        return 0
    end
    if count(id) > 0 then
        pst.activeBait = id
        return
    end
    for i = 1, #BAIT_TYPES do
        if count(BAIT_TYPES[i].id) > 0 then
            pst.activeBait = BAIT_TYPES[i].id
            return
        end
    end
    pst.activeBait = 1
end

banners = {
    lastSeenSessionSeq = 0,
    lastSeenHotSeq = 0,
    hotTimer = 0,
    hotText = "",
    lastSeenMysterySeq = 0,
    mysteryTimer = 0,
    mysteryData = {player = "", name = "", size = 0, weight = 0},
    mysteryHookTimer = 0,
    hotRotateTimer = 0,
}

HOT_STAGE_POOL = {
    {level = LEVEL_BOB,            name = "Bob-omb Battlefield"},
    {level = LEVEL_JRB,            name = "Jolly Roger Bay"},
    {level = LEVEL_DDD,            name = "Dire Dire Docks"},
    {level = LEVEL_CASTLE_GROUNDS, name = "Castle Grounds"},
}
function try_add_hot(levelConst, name)
    if levelConst ~= nil then
        table.insert(HOT_STAGE_POOL, {level = levelConst, name = name})
    end
end
try_add_hot(LEVEL_WF, "Whomp's Fortress")
try_add_hot(LEVEL_CCM, "Cool Cool Mountain")
try_add_hot(LEVEL_BBH, "Big Boo's Haunt")
try_add_hot(LEVEL_HMC, "Hazy Maze Cave")
try_add_hot(LEVEL_LLL, "Lethal Lava Land")
try_add_hot(LEVEL_SSL, "Shifting Sand Land")
try_add_hot(LEVEL_SL, "Snowman's Land")
try_add_hot(LEVEL_WDW, "Wet Dry World")
try_add_hot(LEVEL_TTM, "Tall Tall Mountain")
try_add_hot(LEVEL_THI, "Tiny Huge Island")
try_add_hot(LEVEL_TTC, "Tick Tock Clock")
try_add_hot(LEVEL_RR, "Rainbow Ride")
try_add_hot(LEVEL_PSS, "Peach's Secret Slide")
try_add_hot(LEVEL_TOTWC, "Tower of the Wing Cap")

function level_display_name(levelNum)
    for i = 1, #HOT_STAGE_POOL do
        if HOT_STAGE_POOL[i].level == levelNum then
            return HOT_STAGE_POOL[i].name
        end
    end
    return "Unknown Stage"
end

function init_session_sync_fields()
    if gGlobalSyncTable.fdxSessionWeight == nil then gGlobalSyncTable.fdxSessionWeight = 0 end
    if gGlobalSyncTable.fdxSessionSize == nil then gGlobalSyncTable.fdxSessionSize = 0 end
    if gGlobalSyncTable.fdxSessionName == nil then gGlobalSyncTable.fdxSessionName = "" end
    if gGlobalSyncTable.fdxSessionPlayer == nil then gGlobalSyncTable.fdxSessionPlayer = "" end
    if gGlobalSyncTable.fdxSessionSeq == nil then gGlobalSyncTable.fdxSessionSeq = 0 end
    if gGlobalSyncTable.fdxHotLevel == nil then gGlobalSyncTable.fdxHotLevel = 0 end
    if gGlobalSyncTable.fdxHotLuck == nil then gGlobalSyncTable.fdxHotLuck = 0 end
    if gGlobalSyncTable.fdxHotSeq == nil then gGlobalSyncTable.fdxHotSeq = 0 end
    if gGlobalSyncTable.fdxMysterySeq == nil then gGlobalSyncTable.fdxMysterySeq = 0 end
    if gGlobalSyncTable.fdxMysteryPlayer == nil then gGlobalSyncTable.fdxMysteryPlayer = "" end
    if gGlobalSyncTable.fdxMysteryName == nil then gGlobalSyncTable.fdxMysteryName = "" end
    if gGlobalSyncTable.fdxMysterySize == nil then gGlobalSyncTable.fdxMysterySize = 0 end
    if gGlobalSyncTable.fdxMysteryWeight == nil then gGlobalSyncTable.fdxMysteryWeight = 0 end
end

HOT_ROTATE_FRAMES = 18000

function roll_hot_stage(force)
    init_session_sync_fields()
    local isServer = true
    if network_is_server ~= nil then isServer = network_is_server() end
    if not isServer then return end
    if #HOT_STAGE_POOL < 1 then return end

    local prev = gGlobalSyncTable.fdxHotLevel or 0
    local pick = HOT_STAGE_POOL[math.random(1, #HOT_STAGE_POOL)]
    if #HOT_STAGE_POOL > 1 and not force then
        local tries = 0
        while pick.level == prev and tries < 8 do
            pick = HOT_STAGE_POOL[math.random(1, #HOT_STAGE_POOL)]
            tries = tries + 1
        end
    end
    gGlobalSyncTable.fdxHotLevel = pick.level
    gGlobalSyncTable.fdxHotLuck = math.random(18, 35)
    gGlobalSyncTable.fdxHotSeq = (gGlobalSyncTable.fdxHotSeq or 0) + 1
    banners.hotRotateTimer = HOT_ROTATE_FRAMES
end

function ensure_hot_stage_rolled()
    init_session_sync_fields()
    local isServer = true
    if network_is_server ~= nil then isServer = network_is_server() end
    if not isServer then return end

    if (gGlobalSyncTable.fdxHotSeq or 0) <= 0 then
        roll_hot_stage(true)
        return
    end

    if banners.hotRotateTimer <= 0 then
        banners.hotRotateTimer = HOT_ROTATE_FRAMES
        return
    end

    banners.hotRotateTimer = banners.hotRotateTimer - 1
    if banners.hotRotateTimer <= 0 then
        roll_hot_stage(false)
    end
end

function broadcast_session_record(pname, record)
    init_session_sync_fields()
    gGlobalSyncTable.fdxSessionPlayer = tostring(pname or "Mario")
    gGlobalSyncTable.fdxSessionName = tostring(record.name or "Fish")
    gGlobalSyncTable.fdxSessionSize = record.size or 0
    gGlobalSyncTable.fdxSessionWeight = record.weight or 0
    gGlobalSyncTable.fdxSessionSeq = (gGlobalSyncTable.fdxSessionSeq or 0) + 1
end

function broadcast_mystery_catch(pname, record)
    init_session_sync_fields()
    gGlobalSyncTable.fdxMysteryPlayer = tostring(pname or "Mario")
    gGlobalSyncTable.fdxMysteryName = tostring(record.name or "Hollowfin")
    gGlobalSyncTable.fdxMysterySize = record.size or 0
    gGlobalSyncTable.fdxMysteryWeight = record.weight or 0
    gGlobalSyncTable.fdxMysterySeq = (gGlobalSyncTable.fdxMysterySeq or 0) + 1
end

function apply_incoming_session_announcements()
    init_session_sync_fields()
    local sSeq = gGlobalSyncTable.fdxSessionSeq or 0
    if sSeq > banners.lastSeenSessionSeq then
        banners.lastSeenSessionSeq = sSeq
        if sSeq > 0 and (gGlobalSyncTable.fdxSessionWeight or 0) > 0 then
            ui.prBannerData.player = gGlobalSyncTable.fdxSessionPlayer or "Mario"
            ui.prBannerData.name = gGlobalSyncTable.fdxSessionName or "Fish"
            ui.prBannerData.size = gGlobalSyncTable.fdxSessionSize or 0
            ui.prBannerData.weight = gGlobalSyncTable.fdxSessionWeight or 0
            ui.prBannerTimer = 260
            djui_chat_message_create(string.format(
                "[Session PR] %s landed the biggest catch: %s (%.1f cm, %.1f kg)",
                ui.prBannerData.player, ui.prBannerData.name, ui.prBannerData.size, ui.prBannerData.weight
            ))
        end
    end
    local hSeq = gGlobalSyncTable.fdxHotSeq or 0
    if hSeq > banners.lastSeenHotSeq then
        banners.lastSeenHotSeq = hSeq
        if hSeq > 0 and (gGlobalSyncTable.fdxHotLevel or 0) ~= 0 then
            local lname = level_display_name(gGlobalSyncTable.fdxHotLevel)
            local luck = gGlobalSyncTable.fdxHotLuck or 20
            banners.hotText = string.format("HOT STAGE: %s  (+%d rare luck)", lname, luck)
            banners.hotTimer = 360
            djui_chat_message_create(string.format(
                "[Fishing] Rare hotspot: %s (+%d luck). Rotates about every 10 minutes.",
                lname, luck
            ))
        end
    end
    local mSeq = gGlobalSyncTable.fdxMysterySeq or 0
    if mSeq > banners.lastSeenMysterySeq then
        banners.lastSeenMysterySeq = mSeq
        if mSeq > 0 and (gGlobalSyncTable.fdxMysteryName or "") ~= "" then
            banners.mysteryData.player = gGlobalSyncTable.fdxMysteryPlayer or "Mario"
            banners.mysteryData.name = gGlobalSyncTable.fdxMysteryName or "Hollowfin"
            banners.mysteryData.size = gGlobalSyncTable.fdxMysterySize or 0
            banners.mysteryData.weight = gGlobalSyncTable.fdxMysteryWeight or 0
            banners.mysteryTimer = 420
            djui_chat_message_create(string.format(
                "[MYSTERY] %s caught the %s! (%.1f cm, %.1f kg)",
                banners.mysteryData.player, banners.mysteryData.name,
                banners.mysteryData.size, banners.mysteryData.weight
            ))
        end
    end
end

local CAST_DIST = 210
local AIM_MIN_HOLD = 8

