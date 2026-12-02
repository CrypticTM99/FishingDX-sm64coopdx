-- Fishing list / postcard map module for Fishing DX

local TEX_POSTCARD = nil

local function load_postcard_texture()
    if TEX_POSTCARD ~= nil then return TEX_POSTCARD end
    if get_texture_info == nil then return nil end
    local names = {
        "fishmap_postcard",
        "textures/fishmap_postcard",
    }
    for i = 1, #names do
        local ok, tex = pcall(get_texture_info, names[i])
        if ok and tex ~= nil then
            TEX_POSTCARD = tex
            return TEX_POSTCARD
        end
    end
    return nil
end

local state = {
    open = false,
    page = 1,
}

local function fishing_list_is_open()
    return state.open
end

local function fishing_list_open()
    state.open = true
    state.page = 1
end

local function fishing_list_close()
    state.open = false
end

local function fishing_list_toggle()
    if state.open then
        fishing_list_close()
    else
        fishing_list_open()
    end
end

local function fishing_list_handle_input(ctrl)
    if not state.open then return false end
    if (ctrl.buttonPressed & B_BUTTON) ~= 0 then
        fishing_list_close()
        return true
    end
    if (ctrl.buttonPressed & L_JPAD) ~= 0 or (ctrl.buttonPressed & U_JPAD) ~= 0 then
        state.page = math.max(1, state.page - 1)
        return true
    end
    if (ctrl.buttonPressed & R_JPAD) ~= 0 or (ctrl.buttonPressed & D_JPAD) ~= 0 then
        state.page = state.page + 1
        return true
    end
    return true
end

local function fishing_list_draw(lines)
    if not state.open then return end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()

    djui_hud_set_color(0, 0, 0, 170)
    djui_hud_render_rect(0, 0, sw, sh)

    local cardW = math.min(560, sw - 40)
    local cardH = math.min(520, sh - 30)
    local cx = (sw - cardW) * 0.5
    local cy = (sh - cardH) * 0.5

    local tex = load_postcard_texture()
    if tex ~= nil then
        local tw = tex.width or 512
        local th = tex.height or 480
        local scale = math.min(cardW / tw, cardH / th)
        local drawW = tw * scale
        local drawH = th * scale
        local dx = (sw - drawW) * 0.5
        local dy = (sh - drawH) * 0.5 - 8
        djui_hud_set_color(255, 255, 255, 255)
        djui_hud_render_texture(tex, dx, dy, scale, scale)
        cx, cy, cardW, cardH = dx, dy, drawW, drawH
    else
        djui_hud_set_color(236, 220, 185, 255)
        djui_hud_render_rect(cx, cy, cardW, cardH)
        djui_hud_set_color(120, 80, 40, 255)
        djui_hud_render_rect(cx, cy, cardW, 4)
        djui_hud_render_rect(cx, cy + cardH - 4, cardW, 4)
        djui_hud_render_rect(cx, cy, 4, cardH)
        djui_hud_render_rect(cx + cardW - 4, cy, 4, cardH)
        djui_hud_set_font(FONT_MENU)
        djui_hud_set_color(90, 50, 25, 255)
        local t = "FISHING MAP"
        local ts = 0.7
        local tw = djui_hud_measure_text(t) * ts
        djui_hud_print_text(t, cx + (cardW - tw) * 0.5, cy + 16, ts)
    end

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(40, 30, 20, 220)
    local tip = "B: close postcard"
    local sc = 0.40
    local tipW = djui_hud_measure_text(tip) * sc
    djui_hud_print_text(tip, (sw - tipW) * 0.5, sh - 28, sc)
end

_G.FdxFishingList = {
    open = fishing_list_open,
    close = fishing_list_close,
    toggle = fishing_list_toggle,
    is_open = fishing_list_is_open,
    handle_input = fishing_list_handle_input,
    draw = fishing_list_draw,
}
