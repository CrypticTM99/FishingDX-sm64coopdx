-- FDX data: rods, fish, bait, map lines, ui defaults
-- Rod tiers. cost = wallet to unlock. luck = rare bias. Gold uses pole_geo.
ROD_TIERS = {
    {name = "Wood",      body = nil,                         bx = 0.20, by = 0.14, bz = 0.07, cost = 0,    luck = 0,  useWoodRod = true},
    {name = "Metal",     body = nil,                         bx = 0.20, by = 0.20, bz = 0.20, cost = 40,   luck = 6,  useMetalPole = true},
    {name = "Steel",     body = nil,                         bx = 0.20, by = 0.20, bz = 0.20, cost = 40,   luck = 5,  useMetalPole = true},
    {name = "Iron",      body = nil,                         bx = 0.20, by = 0.20, bz = 0.20, cost = 80,   luck = 8,  useMetalPole = true},
    {name = "Gold",      body = nil,                         bx = 0.20, by = 0.20, bz = 0.20, cost = 100,  luck = 14, useGoldPole = true},
    {name = "Master",    body = nil,                         bx = 0.20, by = 0.20, bz = 0.20, cost = 200,  luck = 25, useMasterPole = true},
    {name = "Legendary", body = nil,
     -- Legendary mesh scale and hand offset.
     bx = 0.0035, by = 0.0035, bz = 0.0035,
     ox = -8.7, oy = 0, oz = -10.0,
     cost = 1500, luck = 40, useLegendaryRod = true},
    -- mythic rod
    {name = "Mythic", body = nil,
     bx = 0.90, by = 0.90, bz = 0.90,
     ox = 0.0, oy = 0.0, oz = 0.0,
     cost = 3000, luck = 55, useMythicRod = true},
}

rodTier = 1

COOK_BOOST_FRAMES = 3000
cook = {
    boostTimer = 0,
    rareTimer = 0,
    rareBonus = 0,
    luckTimer = 0,
    luckBonus = 0,
    jumpTimer = 0,
    jumpBonus = 0,
    fireObjs = {},
    fireSpawned = false,
    fireLevel = -1,
    campfireObj = nil,
    prompt = false,
    cooldown = 0,
    menuOpen = false,
    selectedIndex = 1,
}

STATE = {
    IDLE = 0,
    CASTING = 1,
    WAITING = 2,
    BITE = 3,
    MINIGAME = 4,
    CATCH = 5,
}

FISH = {
    {id = 1,  name = "Cheep Cheep",    rarity = 28, value = 5,   minSize = 18, maxSize = 32, minWeight = 1.2, maxWeight = 3.8, difficulty = 1},
    {id = 2,  name = "Blooper",        rarity = 16, value = 12,  minSize = 25, maxSize = 45, minWeight = 2.5, maxWeight = 7.0, difficulty = 1},
    {id = 3,  name = "Goomba Fish",    rarity = 12, value = 8,   minSize = 12, maxSize = 22, minWeight = 0.6, maxWeight = 1.8, difficulty = 1},
    {id = 4,  name = "Unagi",          rarity = 11, value = 22,  minSize = 40, maxSize = 70, minWeight = 4.0, maxWeight = 12.0, difficulty = 2},
    {id = 5,  name = "Spiny Cheep",    rarity = 9,  value = 28,  minSize = 22, maxSize = 38, minWeight = 2.0, maxWeight = 5.5, difficulty = 2},
    {id = 6,  name = "Bob-omb Bass",   rarity = 7,  value = 35,  minSize = 28, maxSize = 48, minWeight = 3.0, maxWeight = 9.0, difficulty = 2},
    {id = 7,  name = "Star Fish",      rarity = 5,  value = 55,  minSize = 15, maxSize = 28, minWeight = 0.8, maxWeight = 2.2, difficulty = 3},
    {id = 8,  name = "Bubba",          rarity = 3,  value = 90,  minSize = 55, maxSize = 95, minWeight = 15.0, maxWeight = 40.0, difficulty = 3},
    {id = 9,  name = "Golden Cheep",   rarity = 2,  value = 120, minSize = 20, maxSize = 36, minWeight = 2.0, maxWeight = 5.0, difficulty = 3},
    {id = 10, name = "Giant Unagi",            rarity = 2,  value = 150, minSize = 50, maxSize = 90, minWeight = 20.0, maxWeight = 45.0, difficulty = 3},
    {id = 11, name = "Onion Sardine",  rarity = 10, value = 18,  minSize = 10, maxSize = 20, minWeight = 0.4, maxWeight = 1.5, difficulty = 1, onlyLevel = LEVEL_CASTLE_GROUNDS},
    -- CCM bottom pond + also catchable on Peach's Slide
    {id = 12, name = "Ice Minnow",     rarity = 14, value = 15,  minSize = 14, maxSize = 26, minWeight = 0.8, maxWeight = 2.4, difficulty = 1, onlyLevels = {LEVEL_CCM, LEVEL_PSS}},
    {id = 13, name = "Penguin Puffer", rarity = 6,  value = 48,  minSize = 30, maxSize = 52, minWeight = 4.0, maxWeight = 11.0, difficulty = 2, onlyLevels = {LEVEL_CCM, LEVEL_PSS}},
    {id = 14, name = "Frosty Unagi",   rarity = 4,  value = 75,  minSize = 45, maxSize = 80, minWeight = 8.0, maxWeight = 22.0, difficulty = 3, onlyLevels = {LEVEL_CCM, LEVEL_PSS}},
    -- VOID fish: Peach's Slide only. Rare, hardest, decays in inventory if not sold in time.
    {id = 15, name = "VOID Fish",      rarity = 3,  value = 220, minSize = 40, maxSize = 70, minWeight = 12.0, maxWeight = 35.0, difficulty = 5, onlyLevel = LEVEL_PSS, isVoid = true, decayFrames = 5400},
    -- Fire fish: Lethal Lava Land only
    {id = 16, name = "Magma Cheep",    rarity = 16, value = 22,  minSize = 16, maxSize = 30, minWeight = 1.0, maxWeight = 3.5, difficulty = 1, onlyLevel = LEVEL_LLL},
    {id = 17, name = "Podoboo Piranha",rarity = 10, value = 32,  minSize = 20, maxSize = 36, minWeight = 1.5, maxWeight = 5.0, difficulty = 2, onlyLevel = LEVEL_LLL},
    {id = 18, name = "Lava Eel",       rarity = 7,  value = 55,  minSize = 35, maxSize = 65, minWeight = 4.0, maxWeight = 14.0, difficulty = 2, onlyLevel = LEVEL_LLL},
    {id = 19, name = "Flame Bass",     rarity = 4,  value = 85,  minSize = 28, maxSize = 50, minWeight = 3.5, maxWeight = 10.0, difficulty = 3, onlyLevel = LEVEL_LLL},
    {id = 20, name = "Blargg",         rarity = 2,  value = 140, minSize = 50, maxSize = 90, minWeight = 18.0, maxWeight = 42.0, difficulty = 4, onlyLevel = LEVEL_LLL},
    -- Tower of the Wing Cap: cloudy edge pool
    {id = 21, name = "Angel Fish",     rarity = 14, value = 22,  minSize = 16, maxSize = 28, minWeight = 0.8, maxWeight = 2.5, difficulty = 1, onlyLevel = LEVEL_TOTWC},
    {id = 22, name = "Angel Swimmer",  rarity = 9,  value = 38,  minSize = 22, maxSize = 40, minWeight = 1.5, maxWeight = 4.5, difficulty = 2, onlyLevel = LEVEL_TOTWC},
    {id = 23, name = "Glory Fish",     rarity = 5,  value = 70,  minSize = 25, maxSize = 45, minWeight = 2.0, maxWeight = 6.0, difficulty = 3, onlyLevel = LEVEL_TOTWC},
    {id = 24, name = "Sunmo-rae",      rarity = 2,  value = 160, minSize = 30, maxSize = 55, minWeight = 3.0, maxWeight = 9.0, difficulty = 4, onlyLevel = LEVEL_TOTWC},
    -- Tall Tall Mountain only. 6% bite chance, hardest fight, global announce on catch.
    {id = 25, name = "Hollowfin",      rarity = 1,  value = 300, minSize = 55, maxSize = 95, minWeight = 22.0, maxWeight = 55.0, difficulty = 5, onlyLevel = LEVEL_TTM, isMystery = true},
    -- Dire Dire Docks fish
    {id = 26, name = "Dreadmaw",       rarity = 4,  value = 175, minSize = 60, maxSize = 110, minWeight = 28.0, maxWeight = 65.0, difficulty = 4, onlyLevel = LEVEL_DDD},
    {id = 27, name = "Moonveil Ray",   rarity = 6,  value = 95,  minSize = 45, maxSize = 85,  minWeight = 12.0, maxWeight = 30.0, difficulty = 3, onlyLevel = LEVEL_DDD},
    -- Bob-omb Battlefield
    {id = 28, name = "Koopa Catfish",  rarity = 8,  value = 42,  minSize = 24, maxSize = 44, minWeight = 2.5, maxWeight = 8.0, difficulty = 2, onlyLevel = LEVEL_BOB},
    -- Dire Dire Docks trophy shark
    {id = 29, name = "Henry the Shark", rarity = 2, value = 340, minSize = 70, maxSize = 120, minWeight = 35.0, maxWeight = 80.0, difficulty = 4, onlyLevel = LEVEL_DDD},
    {id = 30, name = "Ga. Fish",    rarity = 4 , value = 200, minSize = 30, maxSize = 100, minWeight = 15.0, maxWeight = 40.0, difficulty = 5, onlyLevel = LEVEL_BOB, isGa = true},
    {id = 31, name = "Bubble Bass",     rarity = 7,  value = 55,  minSize = 28, maxSize = 50, minWeight = 3.0, maxWeight = 10.0, difficulty = 2, onlyLevel = LEVEL_TTC},
    {id = 32, name = "Whippersnapper",  rarity = 5,  value = 80,  minSize = 22, maxSize = 40, minWeight = 2.0, maxWeight = 7.0, difficulty = 3, onlyLevel = LEVEL_TTC},
    {id = 33, name = "Drybones Shark",  rarity = 3,  value = 160, minSize = 55, maxSize = 95, minWeight = 18.0, maxWeight = 42.0, difficulty = 4, onlyLevel = LEVEL_RR},
    {id = 34, name = "Prismwraith",    rarity = 1,  value = 320, minSize = 50, maxSize = 90, minWeight = 20.0, maxWeight = 50.0, difficulty = 5, onlyLevel = LEVEL_RR, isMystery = true},

    -- Additional general and stage fish
    {id = 35, name = "Kelp Skipper",     rarity = 18, value = 9,   minSize = 14, maxSize = 26, minWeight = 0.7, maxWeight = 2.2, difficulty = 1},
    {id = 36, name = "Spiny Snapper",    rarity = 11, value = 26,  minSize = 20, maxSize = 38, minWeight = 1.8, maxWeight = 5.5, difficulty = 2},
    {id = 37, name = "Moat Minnow",      rarity = 14, value = 14,  minSize = 10, maxSize = 18, minWeight = 0.4, maxWeight = 1.4, difficulty = 1, onlyLevel = LEVEL_CASTLE_GROUNDS},
    {id = 38, name = "Bay Lantern",      rarity = 8,  value = 48,  minSize = 22, maxSize = 40, minWeight = 2.0, maxWeight = 6.5, difficulty = 2, onlyLevel = LEVEL_JRB},
    {id = 39, name = "Dock Stalker",     rarity = 5,  value = 95,  minSize = 40, maxSize = 75, minWeight = 8.0, maxWeight = 22.0, difficulty = 3, onlyLevel = LEVEL_DDD},
    {id = 40, name = "Battlefield Pike", rarity = 7,  value = 52,  minSize = 28, maxSize = 50, minWeight = 3.0, maxWeight = 9.5, difficulty = 2, onlyLevel = LEVEL_BOB},
    {id = 41, name = "Glacier Trout",    rarity = 9,  value = 38,  minSize = 18, maxSize = 34, minWeight = 1.2, maxWeight = 4.0, difficulty = 2, onlyLevels = {LEVEL_CCM, LEVEL_PSS}},
    {id = 42, name = "Wingcap Wisp",     rarity = 4,  value = 110, minSize = 20, maxSize = 42, minWeight = 1.5, maxWeight = 5.0, difficulty = 3, onlyLevel = LEVEL_TOTWC},

    -- Tick Tock Clock mystery (6% roll)
    {id = 43, name = "Chronofin",        rarity = 1,  value = 340, minSize = 60, maxSize = 105, minWeight = 24.0, maxWeight = 58.0, difficulty = 5, onlyLevel = LEVEL_TTC, isMystery = true},

    -- pike catch
    {id = 44, name = "Foreman's Pike", rarity = 5, value = 95, minSize = 45, maxSize = 85, minWeight = 8.0, maxWeight = 22.0, difficulty = 3},
    {id = 45, name = "Kiwi Cheep", rarity = 10, value = 24, minSize = 16, maxSize = 30, minWeight = 1.0, maxWeight = 3.2, difficulty = 2, onlyLevels = {LEVEL_CASTLE_GROUNDS, LEVEL_JRB}},
    {id = 46, name = "Eel", rarity = 8, value = 48, minSize = 38, maxSize = 72, minWeight = 5.0, maxWeight = 16.0, difficulty = 2},
    {id = 47, name = "Kelp Skipper", rarity = 9, value = 36, minSize = 20, maxSize = 40, minWeight = 1.5, maxWeight = 5.5, difficulty = 2},
}

-- Tiny-Huge Island uses a random mix of these existing fish (by id)
THI_FISH_IDS = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 30}
function is_thi_pool_fish(fishData)
    if fishData == nil then return false end
    for i = 1, #THI_FISH_IDS do
        if THI_FISH_IDS[i] == fishData.id then
            return true
        end
    end
    return false
end

LEVEL_NAMES = {
    [LEVEL_CASTLE_GROUNDS] = "Castle Grounds",
    [LEVEL_CCM] = "Cool Cool Mountain",
    [LEVEL_PSS] = "Peach Secret Slide",
    [LEVEL_LLL] = "Lethal Lava Land",
    [LEVEL_TOTWC] = "Tower of the Wing Cap",
    [LEVEL_THI] = "Tiny-Huge Island",
    [LEVEL_BOB] = "BOB lakes",
    [LEVEL_JRB] = "Jolly Roger Bay",
    [LEVEL_DDD] = "Dire Dire Docks",
    [LEVEL_TTM] = "Tall Tall Mountain",
    [LEVEL_TTC] = "Tick Tock Clock",
    [LEVEL_RR] = "Rainbow Ride",
}

function fish_location_text(f)
    if f == nil then return "Unknown" end
    if f.isMystery then
        local loc = LEVEL_NAMES[f.onlyLevel] or "Special stage"
        return loc .. " only (mystery)"
    end
    if f.isVoid then
        return "Peach Slide only (sell fast)"
    end
    if f.onlyLevels ~= nil then
        local parts = {}
        for i = 1, #f.onlyLevels do
            local n = LEVEL_NAMES[f.onlyLevels[i]] or ("Level " .. tostring(f.onlyLevels[i]))
            table.insert(parts, n)
        end
        return table.concat(parts, " / ")
    end
    if f.onlyLevel ~= nil then
        return LEVEL_NAMES[f.onlyLevel] or ("Level " .. tostring(f.onlyLevel))
    end
    -- general pool: anywhere with water, plus THI shore mix
    if is_thi_pool_fish(f) then
        return "Any water + THI shores"
    end
    return "Any water stage"
end

function fish_can_be_caught_at_level(f, level)
    if f == nil or level == nil then return false end
    if f.onlyLevels ~= nil then
        for i = 1, #f.onlyLevels do
            if f.onlyLevels[i] == level then return true end
        end
        return false
    end
    if f.onlyLevel ~= nil then
        return f.onlyLevel == level
    end
    -- General fish are available in the normal spots
    return level == LEVEL_CASTLE_GROUNDS
        or level == LEVEL_JRB
        or level == LEVEL_DDD
        or level == LEVEL_BOB
        or level == LEVEL_THI
end

FISH_MAP_LOCATIONS = {
    {id = "general", name = "GENERAL WATERS", level = nil, note = "Any stage with fishable water"},
    {id = "cg", name = "CASTLE GROUNDS", level = LEVEL_CASTLE_GROUNDS, note = "Moat + lake. Shops nearby."},
    {id = "jrb", name = "JOLLY ROGER BAY", level = LEVEL_JRB, note = "Bay waters + custom boat dock. Fish Market."},
    {id = "ddd", name = "DIRE DIRE DOCKS", level = LEVEL_DDD, note = "Deep docks. Bait shops + boat."},
    {id = "bob", name = "BOB-OMB BATTLEFIELD", level = LEVEL_BOB, note = "Lakes. Bait + market."},
    {id = "lll", name = "LETHAL LAVA LAND", level = LEVEL_LLL, note = "Lava pool. Fish Market."},
    {id = "ccm", name = "COOL COOL MOUNTAIN", level = LEVEL_CCM, note = "Bottom pond (cold fish)."},
    {id = "pss", name = "PEACH SECRET SLIDE", level = LEVEL_PSS, note = "Slide water. VOID fish decay."},
    {id = "totwc", name = "TOWER OF THE WING CAP", level = LEVEL_TOTWC, note = "Cloud water."},
    {id = "ttm", name = "TALL TALL MOUNTAIN", level = LEVEL_TTM, note = "6% Hollowfin mystery chance."},
    {id = "thi", name = "TINY-HUGE ISLAND", level = LEVEL_THI, note = "Shore mix of general + Ga. Fish."},
    {id = "ttc", name = "TICK TOCK CLOCK", level = LEVEL_TTC, note = "Clock waters. 6% Chronofin mystery chance."},
    {id = "rr", name = "RAINBOW RIDE", level = LEVEL_RR, note = "6% Prismwraith mystery chance."},
}

local function fish_map_tag(f)
    local tags = {}
    if f.isVoid then table.insert(tags, "VOID") end
    if f.isMystery then table.insert(tags, "MYSTERY") end
    if f.isGa then table.insert(tags, "GA") end
    if #tags == 0 then return "" end
    return " [" .. table.concat(tags, "/") .. "]"
end

local function fish_rarity_label(r)
    r = tonumber(r) or 0
    if r >= 20 then return "Common"
    elseif r >= 10 then return "Uncommon"
    elseif r >= 5 then return "Rare"
    elseif r >= 3 then return "Epic"
    else return "Legendary"
    end
end

local function fish_map_row_for(f)
    local hardValue = math.floor((f.value or 0) * HARD_MODE_SELL_MULT)
    local diff = f.difficulty or 1
    local size = string.format("%.0f-%.0f cm", f.minSize or 0, f.maxSize or 0)
    local weight = string.format("%.1f-%.1f kg", f.minWeight or 0, f.maxWeight or 0)
    return {
        title = false,
        text = string.format("%s%s", f.name, fish_map_tag(f)),
        sub = string.format(
            "%s  |  $%d / $%d hard  |  Diff %d  |  %s  |  %s",
            fish_rarity_label(f.rarity),
            f.value or 0,
            hardValue,
            diff,
            size,
            weight
        ),
        rarity = f.rarity or 0,
        difficulty = diff,
        isMystery = f.isMystery == true,
        isVoid = f.isVoid == true,
    }
end

function build_fish_map_lines()
    local lines = {}
    for li = 1, #FISH_MAP_LOCATIONS do
        local loc = FISH_MAP_LOCATIONS[li]
        table.insert(lines, {title = true, text = loc.name})
        if loc.note ~= nil then
            table.insert(lines, {title = false, text = loc.note, note = true})
        end

        local found = 0
        local rows = {}
        for i = 1, #FISH do
            local f = FISH[i]
            local available = false
            if loc.id == "general" then
                available = (f.onlyLevel == nil and f.onlyLevels == nil)
            elseif loc.level == LEVEL_THI then
                available = is_thi_pool_fish(f)
            else
                if fish_can_be_caught_at_level(f, loc.level) then
                    available = true
                elseif f.onlyLevel == nil and f.onlyLevels == nil then
                    -- General fish can bite in any fishable water (matches roll_fish)
                    available = true
                end
            end

            if available then
                found = found + 1
                table.insert(rows, fish_map_row_for(f))
            end
        end

        table.sort(rows, function(a, b)
            if a.isMystery ~= b.isMystery then return a.isMystery end
            if a.isVoid ~= b.isVoid then return a.isVoid end
            if a.rarity ~= b.rarity then return a.rarity < b.rarity end
            return tostring(a.text) < tostring(b.text)
        end)
        for i = 1, #rows do
            table.insert(lines, rows[i])
        end

        if found == 0 then
            table.insert(lines, {title = false, text = "No fish listed for this location."})
        end
    end

    table.insert(lines, {title = true, text = "SHOP SPAWNS"})
    table.insert(lines, {title = false, text = "Castle Grounds - Bait Shop + Fish Market", note = true})
    table.insert(lines, {title = false, text = "Castle Lobby - Fish Market", note = true})
    table.insert(lines, {title = false, text = "Jolly Roger Bay - Fish Market", note = true})
    table.insert(lines, {title = false, text = "Dire Dire Docks - Bait Shops (2)", note = true})
    table.insert(lines, {title = false, text = "Bob-omb Battlefield - Bait Shop + Fish Market", note = true})
    table.insert(lines, {title = false, text = "Lethal Lava Land - Fish Market", note = true})
    table.insert(lines, {title = false, text = "Castle Courtyard - Bait Shop", note = true})

    table.insert(lines, {title = true, text = "MAP NOTES"})
    table.insert(lines, {title = false, text = "No bait still works: only Common / Diff 1 fish bite.", note = true})
    table.insert(lines, {title = false, text = "Hard Mode: harder fights, 2x sell on new catches.", note = true})
    table.insert(lines, {title = false, text = "Prestige raises fight difficulty by rank.", note = true})
    table.insert(lines, {title = false, text = "VOID Fish decay after about 3 minutes - sell fast.", note = true})
    table.insert(lines, {title = false, text = "Mystery fish: fixed 6% roll on their stage only.", note = true})
    table.insert(lines, {title = false, text = "Better bait and rods bias toward rarer fish.", note = true})
    return lines
end

FISH_MAP_LINES = nil
function get_fish_map_lines()
    if FISH_MAP_LINES == nil then
        FISH_MAP_LINES = build_fish_map_lines()
    end
    return FISH_MAP_LINES
end

ui = {
    textScale = 1.1,
    inventory = {},
    showInventory = false,
    showFishMap = false,
    fishMapPage = 1,
    shopPrompt = false,
    shopCooldown = 0,
    catchStreak = 0,
    catchDisplayTimer = 0,
    lastCaught = {name = "", size = 0, weight = 0, value = 0, isVoid = false},
    currentDifficulty = 1,
    struggleTimer = 0,
    struggleFight = false,
    tension = 0,
    handFishObj = nil,
    catchAnimFrames = 0,
    biteFlash = 0,
    reelPulse = 0,
    tugFrames = 0,
    lockedPos = nil,
    personalRecord = {name = "", size = 0, weight = 0},
    prBannerTimer = 0,
    prBannerData = {player = "", name = "", size = 0, weight = 0},
    progressLoaded = false,
    saveCooldown = 0,
    baitBuyIndex = 1,
    baitTypeIndex = 1,
    showTutorial = false,
    tutorialCooldown = 0,
    showHardMode = false,
    hardModeCooldown = 0,
    lastResetSeq = 0,
    lastPrestige = 0,
    -- Bubba FATALITY cutscene
    bubbaActive = false,
    bubbaPhase = 0,
    bubbaTimer = 0,
    bubbaQteHits = 0,
    bubbaQteNeeded = 8,
    bubbaDialogue = "",
    bubbaObj = nil,
    bubbaSpawnPos = nil,
    bubbaPlayerStart = nil,
    bubbaShake = 0,
    bubbaSlowmo = false,
    bubbaBlackout = 0,
    bubbaFatalityText = false,
    bubbaUsedNativeDialog = false,
}

function open_fish_map()
    ui.showFishMap = true
    ui.showInventory = false
    ui.fishMapPage = 1
    if fishingList ~= nil then fishingList.open() end
end

function close_fish_map()
    ui.showFishMap = false
    if fishingList ~= nil then fishingList.close() end
end

function toggle_fish_map()
    if ui.showFishMap then
        close_fish_map()
    else
        open_fish_map()
    end
end



BAIT_AMOUNTS = {1, 5, 10}

BAIT_TYPES = {
    {id = 1, name = "Worm",         cost = 5,  luck = 0,  waitMul = 1.00, desc = "Basic. Steady bites."},
    {id = 2, name = "Cricket",      cost = 12, luck = 8,  waitMul = 0.85, desc = "Faster bites, better luck."},
    {id = 3, name = "Super Mushroom", cost = 18, luck = 14, waitMul = 0.75, desc = "Rare fish magnet."},
    {id = 4, name = "Golden Lure",  cost = 30, luck = 28, waitMul = 0.60, desc = "Top tier rare hunter."},
    {id = 5, name = "Barbed Hook",  cost = 45, luck = 36, waitMul = 0.50, diffAdd = 2, requireRod = 5, desc = "Gold rod+. More rares, harder reels."},
}

function is_bait_unlocked(bt, pst)
    if bt == nil then return false end
    if bt.requireRod == nil then return true end
    local maxU = 1
    if pst ~= nil then maxU = pst.rodMaxUnlocked or 1 end
    return maxU >= bt.requireRod
end

function get_bait_type(id)
    for i = 1, #BAIT_TYPES do
        if BAIT_TYPES[i].id == id then return BAIT_TYPES[i] end
    end
    return BAIT_TYPES[1]
end


