-- FDX models: custom geo / texture loaders
function load_fishing_luigi_model()
    if E_MODEL_FISHING_LUIGI ~= nil then return E_MODEL_FISHING_LUIGI end
    local ok, id = pcall(smlua_model_util_get_id, "luigi_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_FISHING_LUIGI = id end
    return E_MODEL_FISHING_LUIGI
end

E_MODEL_WOODROD_GEO = nil
function load_wood_rod_model()
    if E_MODEL_WOODROD_GEO ~= nil then return E_MODEL_WOODROD_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "woodrod_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_WOODROD_GEO = id end
    return E_MODEL_WOODROD_GEO
end

E_MODEL_CAMPFIRE_GEO = nil
function load_campfire_model()
    if E_MODEL_CAMPFIRE_GEO ~= nil then return E_MODEL_CAMPFIRE_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "campfire_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_CAMPFIRE_GEO = id end
    return E_MODEL_CAMPFIRE_GEO
end

E_MODEL_BAITSHOP_GEO = nil
function load_baitshop_model()
    if E_MODEL_BAITSHOP_GEO ~= nil then return E_MODEL_BAITSHOP_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "baitshop_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_BAITSHOP_GEO = id end
    return E_MODEL_BAITSHOP_GEO
end

E_MODEL_FISHINGROD_LEGENDARY_GEO = nil
function load_legendary_rod_model()
    if E_MODEL_FISHINGROD_LEGENDARY_GEO ~= nil then return E_MODEL_FISHINGROD_LEGENDARY_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "fishingrod_legendary_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_FISHINGROD_LEGENDARY_GEO = id end
    return E_MODEL_FISHINGROD_LEGENDARY_GEO
end

E_MODEL_POLE_GEO = nil
function load_gold_pole_model()
    if E_MODEL_POLE_GEO ~= nil then return E_MODEL_POLE_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "pole_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_POLE_GEO = id end
    return E_MODEL_POLE_GEO
end

E_MODEL_METALPOLE_GEO = nil
function load_metal_pole_model()
    if E_MODEL_METALPOLE_GEO ~= nil then return E_MODEL_METALPOLE_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "metalpole_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_METALPOLE_GEO = id end
    return E_MODEL_METALPOLE_GEO
end

E_MODEL_MASTERPOLE_GEO = nil
function load_master_pole_model()
    if E_MODEL_MASTERPOLE_GEO ~= nil then return E_MODEL_MASTERPOLE_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "masterpole_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_MASTERPOLE_GEO = id end
    return E_MODEL_MASTERPOLE_GEO
end

E_MODEL_FISHING_ROD_GEO = nil
function load_mythic_rod_model()
    if E_MODEL_FISHING_ROD_GEO ~= nil then return E_MODEL_FISHING_ROD_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "FISHING_ROD_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_FISHING_ROD_GEO = id end
    return E_MODEL_FISHING_ROD_GEO
end

E_MODEL_PIKE_GEO = nil
function load_pike_model()
    if E_MODEL_PIKE_GEO ~= nil then return E_MODEL_PIKE_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "Pike_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_PIKE_GEO = id end
    return E_MODEL_PIKE_GEO
end

CUSTOM_FISH_MODELS = {}
local function load_named_fish_model(key, geoName)
    if CUSTOM_FISH_MODELS[key] ~= nil then return CUSTOM_FISH_MODELS[key] end
    if smlua_model_util_get_id == nil then return nil end
    local ok, id = pcall(smlua_model_util_get_id, geoName)
    if ok and id ~= nil and id ~= 0 then
        CUSTOM_FISH_MODELS[key] = id
        return id
    end
    return nil
end

function load_goldcheep_model()
    return load_named_fish_model("goldcheep", "goldcheep_geo")
end
function load_lavacheep_model()
    return load_named_fish_model("lavacheep", "lavacheep_geo")
end
function load_newcheep_model()
    return load_named_fish_model("newcheep", "newcheep_geo")
end
function load_cherrycheep_model()
    return load_named_fish_model("cherrycheep", "cherrycheep_geo")
end
function load_eel_model()
    return load_named_fish_model("eel", "eel_geo")
end
function load_eellava_model()
    return load_named_fish_model("eellava", "eellava_geo")
end
function load_fishab_model()
    return load_named_fish_model("fishAB", "fishAB_geo")
end
function load_fish4_model()
    return load_named_fish_model("fish_4", "fish_4_geo")
end
function load_goombafish_model()
    return load_named_fish_model("goombafish", "goombafish_geo")
end
function load_candya_model()
    return load_named_fish_model("candyA", "candyA_geo")
end
function load_candyb_model()
    return load_named_fish_model("candyB", "candyB_geo")
end
function load_candyc_model()
    return load_named_fish_model("candyC", "candyC_geo")
end

E_MODEL_BOAT_GEO = nil
function load_boat_model()
    if E_MODEL_BOAT_GEO ~= nil then return E_MODEL_BOAT_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "Boat_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_BOAT_GEO = id end
    return E_MODEL_BOAT_GEO
end

E_MODEL_BOAT3_GEO = nil
function load_boat3_model()
    if E_MODEL_BOAT3_GEO ~= nil then return E_MODEL_BOAT3_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "Boat3_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_BOAT3_GEO = id end
    return E_MODEL_BOAT3_GEO
end

E_MODEL_KITTY_GEO = nil
function load_kitty_model()
    if E_MODEL_KITTY_GEO ~= nil then return E_MODEL_KITTY_GEO end
    local ok, id = pcall(smlua_model_util_get_id, "kitty_geo")
    if ok and id ~= nil and id ~= 0 then E_MODEL_KITTY_GEO = id end
    return E_MODEL_KITTY_GEO
end

-- Hollowfin custom catch sprite (textures/hollowfin.png)
TEX_HOLLOWFIN = nil
TEX_HOLLOWFIN_TRIED = false
function load_hollowfin_texture()
    if TEX_HOLLOWFIN ~= nil then
        return TEX_HOLLOWFIN
    end
    if TEX_HOLLOWFIN_TRIED and TEX_HOLLOWFIN == nil then
        -- Retry a few times if assets load late
    end
    TEX_HOLLOWFIN_TRIED = true
    if get_texture_info == nil then
        return nil
    end
    local names = {
        "textures/hollowfin",
        "hollowfin",
        "textures/fishA",
        "fishA",
    }
    for i = 1, #names do
        local ok, tex = pcall(get_texture_info, names[i])
        if ok and tex ~= nil then
            TEX_HOLLOWFIN = tex
            return TEX_HOLLOWFIN
        end
    end
    return nil
end

HOLLOWFIN_ID = 25

function is_hollowfin_active()
    local pst = gPlayerSyncTable[0]
    if pst == nil then return false end
    if (pst.caughtId or 0) == HOLLOWFIN_ID then return true end
    if ui ~= nil and ui.lastCaught ~= nil then
        if ui.lastCaught.id == HOLLOWFIN_ID or ui.lastCaught.isMystery then
            -- Hollowfin only during fight or catch
            if pst.fishState == STATE.MINIGAME or pst.fishState == STATE.CATCH then
                if ui.lastCaught.id == HOLLOWFIN_ID then return true end
            end
        end
    end
    return false
end


