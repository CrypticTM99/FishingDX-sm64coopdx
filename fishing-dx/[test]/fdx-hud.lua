-- FDX HUD: menus, tutorial, map, cook, hollowfin sprite
function draw_text_centered(text, y, scale, r, g, b, a)
    local sw = djui_hud_get_screen_width()
    local w = djui_hud_measure_text(text) * scale
    djui_hud_set_color(r, g, b, a)
    djui_hud_print_text(text, (sw - w) * 0.5, y, scale)
end

function hud_ui_scale()
    return ui.textScale or 1.1
end

function hud_scaled(base)
    return (base or 0) * hud_ui_scale()
end

function hud_draw_tint_box(x, y, w, h, a)
    djui_hud_set_color(8, 22, 32, a or 150)
    djui_hud_render_rect(x, y, w, h)
end


function game_is_paused()
    if is_game_paused ~= nil then
        return is_game_paused()
    end
    if djui_is_pause_menu_showing ~= nil then
        return djui_is_pause_menu_showing()
    end
    return false
end

function count_bits_u32(flags)
    local n = 0
    local v = flags or 0
    while v > 0 do
        if (v % 2) == 1 then n = n + 1 end
        v = math.floor(v / 2)
    end
    return n
end

function get_pause_star_info()
    local course = 0
    local np = gNetworkPlayers[0]
    if np ~= nil and np.currCourseNum ~= nil then
        course = np.currCourseNum
    elseif get_current_course_num ~= nil then
        course = get_current_course_num()
    end

    local fileIndex = 0
    if get_current_save_file_num ~= nil then
        fileIndex = get_current_save_file_num() - 1
        if fileIndex < 0 then fileIndex = 0 end
    end

    local courseStars = 0
    local courseMax = 7
    if course ~= nil and course > 0 then
        if save_file_get_course_star_count ~= nil then
            courseStars = save_file_get_course_star_count(fileIndex, course - 1) or 0
        elseif save_file_get_star_flags ~= nil then
            local flags = save_file_get_star_flags(fileIndex, course - 1) or 0
            courseStars = count_bits_u32(flags)
            if courseStars > courseMax then courseStars = courseMax end
        end
    end

    local totalStars = 0
    local m = gMarioStates[0]
    if m ~= nil and m.numStars ~= nil then
        totalStars = m.numStars
    elseif hud_get_value ~= nil and HUD_DISPLAY_STARS ~= nil then
        totalStars = hud_get_value(HUD_DISPLAY_STARS) or 0
    elseif save_file_get_total_star_count ~= nil then
        totalStars = save_file_get_total_star_count(fileIndex, 0, 24) or 0
    end

    local levelName = LEVEL_NAMES[get_current_level()] or "Current Level"
    return levelName, course, courseStars, courseMax, totalStars
end

function draw_fishing_dx_pause_menu()
    if not game_is_paused() then return end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    local us = hud_ui_scale()
    local line = 20 * us
    local left = 18
    local y = 12

    djui_hud_set_font(FONT_MENU)
    local title = "FISHING DX"
    local titleScale = 0.72
    local tw = djui_hud_measure_text(title) * titleScale
    djui_hud_set_color(128, 232, 255, 255)
    djui_hud_print_text(title, (sw - tw) * 0.5, y, titleScale)
    y = y + line * 1.35

    djui_hud_set_font(FONT_NORMAL)
    local sub = "v" .. tostring(VERSION or "1.3.1")
    local swt = djui_hud_measure_text(sub) * 0.34
    djui_hud_set_color(151, 215, 206, 235)
    djui_hud_print_text(sub, (sw - swt) * 0.5, y, 0.34)
    y = y + line * 1.05

    local levelName, course, courseStars, courseMax, totalStars = get_pause_star_info()
    djui_hud_set_color(255, 230, 120, 255)
    djui_hud_print_text("LEVEL  " .. tostring(levelName), left, y, 0.36)
    y = y + line * 0.90

    local starLine
    if course ~= nil and course > 0 then
        starLine = string.format("Course Stars: %d / %d", courseStars, courseMax)
    else
        starLine = "Course Stars: --"
    end
    djui_hud_set_color(255, 220, 90, 255)
    djui_hud_print_text(starLine, left, y, 0.34)
    y = y + line * 0.85

    djui_hud_set_color(200, 230, 240, 255)
    djui_hud_print_text(string.format("Total Stars: %d", totalStars), left, y, 0.34)
    y = y + line * 1.00

    djui_hud_set_color(65, 197, 191, 255)
    djui_hud_print_text("PLAYERS", left, y, 0.34)
    y = y + line * 0.85

    local row = 0
    for i = 0, (MAX_PLAYERS or 16) - 1 do
        local np = gNetworkPlayers[i]
        if np ~= nil and np.connected then
            local name = np.name
            if name == nil or name == "" then
                name = "Player " .. tostring(i)
            end
            if y + line > sh * 0.45 then
                break
            end
            djui_hud_set_color(230, 245, 250, 255)
            djui_hud_print_text("- " .. tostring(name), left + 8, y, 0.32)
            y = y + line * 0.80
            row = row + 1
        end
    end

    if row == 0 then
        djui_hud_set_color(155, 180, 188, 210)
        djui_hud_print_text("No players connected", left + 8, y, 0.32)
        y = y + line * 0.80
    end

    y = y + line * 0.30
    djui_hud_set_color(135, 177, 185, 220)
    djui_hud_print_text("PAUSED", left, y, 0.32)
end

function draw_hard_mode()
    if not ui.showHardMode then return end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()

    local pw = math.min(650, sw - 28)
    local ph = math.min(300, sh - 24)
    local px = (sw - pw) * 0.5
    local py = (sh - ph) * 0.5

    -- Match the Fishing Guide signpost presentation so B opens a proper panel
    -- and A is the action button for the toggle.
    djui_hud_set_color(0, 0, 0, 160)
    djui_hud_render_rect(0, 0, sw, sh)
    djui_hud_set_color(40, 18, 24, 255)
    djui_hud_render_rect(px, py, pw, ph)

    djui_hud_set_color(220, 70, 70, 255)
    djui_hud_render_rect(px, py, pw, 6)
    djui_hud_render_rect(px, py + ph - 6, pw, 6)
    djui_hud_render_rect(px, py, 6, ph)
    djui_hud_render_rect(px + pw - 6, py, 6, ph)
    djui_hud_set_color(100, 42, 48, 255)
    djui_hud_render_rect(px + 18, py + 70, pw - 36, 2)

    djui_hud_set_font(FONT_MENU)
    local title = "HARD MODE"
    local titleScale = 0.70
    local titleW = djui_hud_measure_text(title) * titleScale
    djui_hud_set_color(255, 105, 105, 255)
    djui_hud_print_text(title, px + (pw - titleW) * 0.5, py + 16, titleScale)
    djui_hud_set_font(FONT_NORMAL)

    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_print_text("Harder fish fights", px + 42, py + 100, 0.45)
    djui_hud_print_text("Fish sell for 2x their normal value", px + 42, py + 132, 0.45)

    if gPlayerSyncTable[0] ~= nil and gPlayerSyncTable[0].hardMode then
        djui_hud_set_color(120, 255, 140, 255)
        djui_hud_print_text("STATUS: ENABLED", px + 42, py + 174, 0.48)
    else
        djui_hud_set_color(220, 220, 220, 255)
        djui_hud_print_text("STATUS: DISABLED", px + 42, py + 174, 0.48)
    end

    djui_hud_set_color(210, 230, 235, 255)
    djui_hud_print_text("A: Toggle Hard Mode", px + 42, py + ph - 58, 0.40)
    djui_hud_set_color(160, 180, 185, 255)
    djui_hud_print_text("B: Close", px + pw - 130, py + ph - 58, 0.40)
end

function draw_fishing_tutorial()
    if not ui.showTutorial then return end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    local us = hud_ui_scale()

    local pw = math.min(820 * math.min(us, 1.25), sw - 20)
    local ph = math.min(580 * math.min(us, 1.20), sh - 16)
    local px = (sw - pw) * 0.5
    local py = (sh - ph) * 0.5

    djui_hud_set_color(0, 0, 0, 180)
    djui_hud_render_rect(0, 0, sw, sh)

    djui_hud_set_color(8, 18, 28, 255)
    djui_hud_render_rect(px, py, pw, ph)

    djui_hud_set_color(70, 210, 230, 255)
    djui_hud_render_rect(px, py, pw, 5)
    djui_hud_render_rect(px, py + ph - 5, pw, 5)
    djui_hud_render_rect(px, py, 5, ph)
    djui_hud_render_rect(px + pw - 5, py, 5, ph)

    djui_hud_set_font(FONT_MENU)
    local title = "FISHING GUIDE"
    local titleScale = 0.85
    local titleW = djui_hud_measure_text(title) * titleScale
    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_print_text(title, px + (pw - titleW) * 0.5, py + 16, titleScale)

    djui_hud_set_color(30, 90, 110, 255)
    djui_hud_render_rect(px + 20, py + 58, pw - 40, 2)

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(210, 235, 245, 255)
    local sub = "--"
    local subScale = 0.58
    local subW = djui_hud_measure_text(sub) * subScale
    djui_hud_print_text(sub, px + (pw - subW) * 0.5, py + 66, subScale)

    local leftX = px + 28
    local rightX = px + pw * 0.52
    local y = py + 100
    local head = 0.62
    local body = 0.55
    local note = 0.50
    local shopName = 0.55
    local shopDetail = 0.50
    local gap = 28 * math.min(us, 1.15)

    djui_hud_set_color(90, 230, 220, 255)
    djui_hud_print_text("HOW TO FISH", leftX, y, head)
    y = y + gap * 1.15
    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_print_text("1. Bait is optional. Equip bait for better luck.", leftX + 4, y, body)
    y = y + gap
    djui_hud_print_text("2. Stand near water and hold L to cast.", leftX + 4, y, body)
    y = y + gap
    djui_hud_print_text("3. Wait for a bite, then reel with the mini-game.", leftX + 4, y, body)
    y = y + gap
    djui_hud_print_text("4. Sell fish at markets for coins and rods.", leftX + 4, y, body)

    y = y + gap * 1.25
    djui_hud_set_color(90, 230, 220, 255)
    djui_hud_print_text("REELING", leftX, y, head)
    y = y + gap * 1.15
    djui_hud_set_color(140, 255, 160, 255)
    djui_hud_print_text("EASY: Hold A to reel in.", leftX + 4, y, body)
    y = y + gap
    djui_hud_set_color(255, 220, 100, 255)
    djui_hud_print_text("MEDIUM: TIRED = hold A. FIGHTING = release A.", leftX + 4, y, body)
    y = y + gap
    djui_hud_set_color(255, 220, 100, 255)
    djui_hud_print_text("Watch Tension. Too high drains progress.", leftX + 4, y, body)
    y = y + gap
    djui_hud_set_color(255, 120, 120, 255)
    djui_hud_print_text("HARD: TIRED = tap A. FIGHTING = let go.", leftX + 4, y, body)
    y = y + gap
    djui_hud_set_color(255, 180, 180, 255)
    djui_hud_print_text("Hard fights start at 50% on the reel bar.", leftX + 4, y, note)

    y = y + gap * 1.25
    djui_hud_set_color(90, 230, 220, 255)
    djui_hud_print_text("BAIT", leftX, y, head)
    y = y + gap * 1.15
    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_print_text("Worm $5  |  Cricket $12  |  Super Mushroom $18", leftX + 4, y, body)
    y = y + gap
    djui_hud_print_text("Golden Lure $30  |  Barbed Hook $45 (Gold rod+)", leftX + 4, y, body)

    local ry = py + 96
    djui_hud_set_color(90, 230, 220, 255)
    djui_hud_print_text("WHERE TO FIND SHOPS", rightX, ry, head)
    ry = ry + gap * 1.15

    local shops = {
        {"Castle Grounds", "Bait Shop and Fish Market"},
        {"Jolly Roger Bay", "Fish Market"},
        {"Dire Dire Docks", "Bait Shops"},
        {"Bob-omb Battlefield", "Bait Shop and Fish Market"},
        {"Lethal Lava Land", "Fish Market"},
        {"Castle Courtyard", "Bait Shop"},
        {"Castle Lobby", "Fish Market"},
    }
    for i = 1, #shops do
        if ry + gap * 2 > py + ph - 44 then break end
        djui_hud_set_color(255, 255, 255, 255)
        djui_hud_print_text(shops[i][1], rightX + 4, ry, shopName)
        ry = ry + gap * 0.95
        djui_hud_set_color(200, 225, 235, 255)
        djui_hud_print_text("  " .. shops[i][2], rightX + 4, ry, shopDetail)
        ry = ry + gap * 1.05
    end

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(180, 210, 220, 255)
    local close = "B: Close Guide"
    local cs = 0.55
    local cw = djui_hud_measure_text(close) * cs
    djui_hud_print_text(close, px + (pw - cw) * 0.5, py + ph - 34, cs)
end


FISHMAP_PAGE_COUNT = 2
FISHMAP_TEX = {}
FISHMAP_LABELS = {
    "Castle Grounds",
    "Jolly Roger Bay",
}
FISHMAP_NAMES = {
    { "textures/fishmap_postcard", "fishmap_postcard" },
    { "textures/fishmap_postcard2", "fishmap_postcard2" },
}

function load_fishmap_page_texture(page)
    local cached = FISHMAP_TEX[page]
    if cached then return cached end
    local names = FISHMAP_NAMES[page]
    if not names then return nil end
    for i = 1, #names do
        local ok, tex = pcall(get_texture_info, names[i])
        if ok and tex and tex.width and tex.height and tex.width > 0 and tex.height > 0 then
            FISHMAP_TEX[page] = tex
            return tex
        end
    end
    return nil
end

function draw_fish_map_postcard()
    if not ui.showFishMap then return end
    ui.fishMapPage = tonumber(ui.fishMapPage) or 1
    if ui.fishMapPage < 1 then ui.fishMapPage = 1 end
    if ui.fishMapPage > FISHMAP_PAGE_COUNT then ui.fishMapPage = FISHMAP_PAGE_COUNT end
    local page = ui.fishMapPage

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()

    djui_hud_set_color(0, 0, 0, 180)
    djui_hud_render_rect(0, 0, sw, sh)

    local cardW = math.min(560, sw - 40)
    local cardH = math.min(520, sh - 36)
    local cx = (sw - cardW) * 0.5
    local cy = (sh - cardH) * 0.5 - 8
    local drawn = false
    local tex = load_fishmap_page_texture(page)
    if tex then
        local tw = tonumber(tex.width) or 0
        local th = tonumber(tex.height) or 0
        if tw > 0 and th > 0 then
            local scale = math.min(cardW / tw, cardH / th)
            if scale > 8 then scale = 8 end
            if scale < 0.05 then scale = 0.05 end
            local dx = (sw - tw * scale) * 0.5
            local dy = (sh - th * scale) * 0.5 - 10
            djui_hud_set_color(255, 255, 255, 255)
            drawn = pcall(djui_hud_render_texture, tex, dx, dy, scale, scale)
            if not drawn then
                FISHMAP_TEX[page] = nil
            end
        end
    end

    if not drawn then
        djui_hud_set_color(236, 220, 185, 255)
        djui_hud_render_rect(cx, cy, cardW, cardH)
        djui_hud_set_color(120, 80, 40, 255)
        djui_hud_render_rect(cx, cy, cardW, 5)
        djui_hud_render_rect(cx, cy + cardH - 5, cardW, 5)
        djui_hud_render_rect(cx, cy, 5, cardH)
        djui_hud_render_rect(cx + cardW - 5, cy, 5, cardH)
        djui_hud_set_font(FONT_MENU)
        local t = FISHMAP_LABELS[page] or "FISHING MAP"
        local ts = 0.70
        local tw = djui_hud_measure_text(t) * ts
        djui_hud_set_color(90, 50, 25, 255)
        djui_hud_print_text(t, cx + (cardW - tw) * 0.5, cy + 20, ts)
    end

    djui_hud_set_font(FONT_NORMAL)
    local label = FISHMAP_LABELS[page] or ("Page " .. tostring(page))
    local footer = string.format("%s  (%d/%d)   Left/Right: page   B: close", label, page, FISHMAP_PAGE_COUNT)
    local sc = 0.48
    local fw = djui_hud_measure_text(footer) * sc
    djui_hud_set_color(255, 240, 210, 255)
    djui_hud_print_text(footer, (sw - fw) * 0.5, sh - 32, sc)
end

function draw_cook_menu()
    if not cook.menuOpen then return end
    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    local us = hud_ui_scale()
    local pw = math.min(820 * math.min(us, 1.25), sw - 20)
    local ph = math.min(560 * math.min(us, 1.20), sh - 16)
    local px = (sw - pw) * 0.5
    local py = (sh - ph) * 0.5

    djui_hud_set_color(0, 0, 0, 180)
    djui_hud_render_rect(0, 0, sw, sh)

    djui_hud_set_color(8, 18, 28, 255)
    djui_hud_render_rect(px, py, pw, ph)

    djui_hud_set_color(70, 210, 230, 255)
    djui_hud_render_rect(px, py, pw, 5)
    djui_hud_render_rect(px, py + ph - 5, pw, 5)
    djui_hud_render_rect(px, py, 5, ph)
    djui_hud_render_rect(px + pw - 5, py, 5, ph)

    djui_hud_set_font(FONT_MENU)
    local title = "FIREPLACE COOKING"
    local ts = 0.85
    local tw = djui_hud_measure_text(title) * ts
    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_print_text(title, px + (pw - tw) * 0.5, py + 16, ts)

    djui_hud_set_color(30, 90, 110, 255)
    djui_hud_render_rect(px + 20, py + 58, pw - 40, 2)

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(210, 235, 245, 255)
    local sub = "Choose a fish. Each fish creates a different meal."
    local subScale = 0.58
    local subW = djui_hud_measure_text(sub) * subScale
    djui_hud_print_text(sub, px + (pw - subW) * 0.5, py + 66, subScale)

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(180, 220, 190, 255)
    djui_hud_print_text("Meals: Speed / Power / Lucky / Hot / Void / Mystic", px + 36, py + 98, 0.55)

    local visible = math.min(7, #ui.inventory)
    local first = math.max(1, cook.selectedIndex - 3)
    if first + visible - 1 > #ui.inventory then first = math.max(1, #ui.inventory - visible + 1) end
    local rowY = py + 136
    for i = first, first + visible - 1 do
        local rec = ui.inventory[i]
        local recipe = get_cook_recipe(rec)
        if i == cook.selectedIndex then
            djui_hud_set_color(20, 55, 70, 240)
            djui_hud_render_rect(px + 28, rowY - 6, pw - 56, 52)
            djui_hud_set_color(90, 230, 220, 255)
            djui_hud_print_text("> " .. (rec.name or "Fish"), px + 42, rowY + 6, 0.62)
        else
            djui_hud_set_color(210, 235, 245, 255)
            djui_hud_print_text("  " .. (rec.name or "Fish"), px + 42, rowY + 6, 0.62)
        end
        djui_hud_set_color(160, 200, 215, 255)
        djui_hud_print_text(string.format("%s - %ds", recipe.name, recipe.seconds), px + pw * 0.50, rowY + 8, 0.58)
        rowY = rowY + 54
    end

    local rec = ui.inventory[cook.selectedIndex]
    if rec ~= nil then
        local recipe = get_cook_recipe(rec)
        local infoY = py + ph - 120
        djui_hud_set_color(90, 230, 220, 255)
        djui_hud_print_text("MEAL: " .. recipe.name, px + 36, infoY, 0.62)
        djui_hud_set_color(210, 235, 245, 255)
        djui_hud_print_text(recipe.desc, px + 36, infoY + 32, 0.55)
        if recipe.rare > 0 then
            djui_hud_print_text("Rare spawn bonus: +" .. tostring(recipe.rare) .. "% weight for " .. tostring(recipe.seconds) .. "s", px + 36, infoY + 60, 0.52)
        end
    end
    djui_hud_set_color(160, 180, 185, 255)
    djui_hud_print_text("Up/Down: Choose Fish   A: Cook   B: Close", px + 36, py + ph - 34, 0.55)
end


function draw_hollowfin_on_line()
    if not is_hollowfin_active() then return end
    local tex = load_hollowfin_texture()
    if tex == nil then return end
    if djui_hud_render_texture == nil then return end

    local pst = ensure_sync()
    if pst.fishState ~= STATE.MINIGAME and pst.fishState ~= STATE.CATCH and pst.fishState ~= STATE.BITE then
        return
    end

    local m = gMarioStates[0]
    if m == nil then return end

    local x, y, z
    if obj_is_alive(vis.fishObj) then
        x = vis.fishObj.oPosX
        y = vis.fishObj.oPosY
        z = vis.fishObj.oPosZ
    elseif obj_is_alive(vis.bobberObj) then
        x = vis.bobberObj.oPosX
        y = vis.bobberObj.oPosY - 20
        z = vis.bobberObj.oPosZ
    else
        local yaw = m.faceAngle.y
        local waterY = get_fishing_water_y(m) or (m.pos.y - 80)
        x = m.pos.x + sins(yaw) * 235
        y = waterY - 12
        z = m.pos.z + coss(yaw) * 235
    end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sx, sy = nil, nil
    if djui_hud_world_pos_to_screen_pos ~= nil then
        local out = { x = 0, y = 0, z = 0 }
        local ok = djui_hud_world_pos_to_screen_pos({ x = x, y = y, z = z }, out)
        if ok and out.z ~= nil and out.z > -0.01 then
            -- behind camera
            return
        end
        if ok then
            sx = out.x
            sy = out.y
        end
    end

    -- Fallback: approximate on-screen position near bobber HUD area
    if sx == nil or sy == nil then
        local sw = djui_hud_get_screen_width()
        local sh = djui_hud_get_screen_height()
        sx = sw * 0.55
        sy = sh * 0.58
    end

    local pulse = 1.0 + 0.08 * math.sin(get_global_timer() / 6)
    local scale = 3.2 * pulse
    local tw = 32 * scale
    local th = 32 * scale

    djui_hud_set_color(255, 255, 255, 255)
    djui_hud_render_texture(tex, sx - tw * 0.5, sy - th * 0.5, scale, scale)
end


