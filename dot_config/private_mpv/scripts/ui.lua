-- Own player UI and the actions used by input.conf. Settings: script-opts/settings.conf
local assdraw = require("mp.assdraw")
local utils = require("mp.utils")

local o = {
    skip_small = 5, skip_jl = 10, skip_medium = 30, skip_large = 60, skip_total_seconds = 5,
    volume_step = 5, speed_step = 0.25, speeds = "0.5,0.75,1,1.25,1.5,1.75,2",
    ui_seconds = 2.5, slide_seconds = 0.25, watched_remaining_seconds = 180, watched_brightness = 0.4, watched_offer_seconds = 8, up_next_preview_seconds = 30, skip_segments = "Sponsor", pause_icon_seconds = 1.5, accent_color = "FFFFFF",
    thumbnail_width = 240, thumbnails_on_battery = false,
    boost_from_color = "FFC400", boost_to_color = "FF3B30", playlist_width = 500, playlist_row = 72, playlist_scroll = 1,
}
require("mp.options").read_options(o, "settings")

-- Icons on a 24x24 grid: Material Symbols (Apache-2.0)
local ICONS = {
    play = "m 8.00 17.55 l 8.00 6.30 b 8.00 6.07 8.07 5.88 8.22 5.75 b 8.38 5.62 8.55 5.55 8.75 5.55 b 8.82 5.55 8.88 5.56 8.95 5.58 b 9.02 5.59 9.08 5.62 9.15 5.65 l 18.00 11.30 b 18.12 11.38 18.20 11.47 18.26 11.57 b 18.32 11.68 18.35 11.79 18.35 11.93 b 18.35 12.06 18.32 12.18 18.26 12.28 b 18.20 12.38 18.12 12.47 18.00 12.55 l 9.15 18.20 b 9.08 18.23 9.02 18.26 8.95 18.27 b 8.88 18.29 8.82 18.30 8.75 18.30 b 8.55 18.30 8.38 18.23 8.22 18.10 b 8.07 17.97 8.00 17.78 8.00 17.55",
    pause = "m 15.38 19.00 b 14.96 19.00 14.61 18.85 14.32 18.56 b 14.02 18.27 13.88 17.91 13.88 17.50 l 13.88 6.50 b 13.88 6.09 14.02 5.73 14.32 5.44 b 14.61 5.15 14.96 5.00 15.38 5.00 l 16.75 5.00 b 17.16 5.00 17.52 5.15 17.81 5.44 b 18.10 5.73 18.25 6.09 18.25 6.50 l 18.25 17.50 b 18.25 17.91 18.10 18.27 17.81 18.56 b 17.52 18.85 17.16 19.00 16.75 19.00 l 15.38 19.00 m 7.25 19.00 b 6.84 19.00 6.48 18.85 6.19 18.56 b 5.90 18.27 5.75 17.91 5.75 17.50 l 5.75 6.50 b 5.75 6.09 5.90 5.73 6.19 5.44 b 6.48 5.15 6.84 5.00 7.25 5.00 l 8.62 5.00 b 9.04 5.00 9.39 5.15 9.68 5.44 b 9.98 5.73 10.12 6.09 10.12 6.50 l 10.12 17.50 b 10.12 17.91 9.98 18.27 9.68 18.56 b 9.39 18.85 9.04 19.00 8.62 19.00 l 7.25 19.00",
    volume = "m 3.00 10.00 l 3.00 14.00 b 3.00 14.55 3.45 15.00 4.00 15.00 l 7.00 15.00 l 10.29 18.29 b 10.92 18.92 12.00 18.47 12.00 17.58 l 12.00 6.41 b 12.00 5.52 10.92 5.07 10.29 5.70 l 7.00 9.00 l 4.00 9.00 b 3.45 9.00 3.00 9.45 3.00 10.00 m 16.50 12.00 b 16.50 10.29 15.53 8.73 14.00 7.97 l 14.00 16.02 b 15.48 15.29 16.50 13.77 16.50 12.00 m 14.00 4.45 l 14.00 4.65 b 14.00 5.03 14.25 5.36 14.60 5.50 b 17.18 6.53 19.00 9.06 19.00 12.00 b 19.00 14.94 17.18 17.47 14.60 18.50 b 14.24 18.64 14.00 18.97 14.00 19.35 l 14.00 19.55 b 14.00 20.18 14.63 20.62 15.21 20.40 b 18.60 19.11 21.00 15.84 21.00 12.00 b 21.00 8.16 18.60 4.89 15.21 3.60 b 14.63 3.37 14.00 3.82 14.00 4.45",
    muted = "m 3.63 3.63 b 3.44 3.82 3.34 4.07 3.34 4.33 b 3.34 4.60 3.44 4.85 3.63 5.04 l 7.29 8.70 l 7.00 9.00 l 4.00 9.00 b 3.45 9.00 3.00 9.45 3.00 10.00 l 3.00 14.00 b 3.00 14.55 3.45 15.00 4.00 15.00 l 7.00 15.00 l 10.29 18.29 b 10.92 18.92 12.00 18.47 12.00 17.58 l 12.00 13.41 l 16.18 17.59 b 15.69 17.96 15.16 18.27 14.58 18.50 b 14.22 18.65 14.00 19.03 14.00 19.42 b 14.00 20.14 14.73 20.60 15.39 20.33 b 16.19 20.00 16.94 19.56 17.61 19.02 l 18.95 20.36 b 19.34 20.75 19.97 20.75 20.36 20.36 b 20.75 19.97 20.75 19.34 20.36 18.95 l 5.05 3.63 b 4.66 3.24 4.03 3.24 3.63 3.63 m 19.00 12.00 b 19.00 12.82 18.85 13.61 18.59 14.34 l 20.12 15.87 b 20.68 14.70 21.00 13.39 21.00 12.00 b 21.00 8.17 18.60 4.89 15.22 3.60 b 14.63 3.37 14.00 3.83 14.00 4.46 l 14.00 4.65 b 14.00 5.03 14.25 5.36 14.61 5.50 b 17.18 6.54 19.00 9.06 19.00 12.00 m 10.29 5.71 l 10.12 5.88 l 12.00 7.76 l 12.00 6.41 b 12.00 5.52 10.92 5.08 10.29 5.71 m 16.50 12.00 b 16.50 10.29 15.53 8.73 14.00 7.97 l 14.00 9.76 l 16.48 12.24 b 16.49 12.16 16.50 12.08 16.50 12.00",
    trash = "m 9 3 l 15 3 16 4.5 20 4.5 20 6.5 4 6.5 4 4.5 8 4.5 m 5.5 8 l 18.5 8 17.5 21 6.5 21",
    captions = "m 4.50 20.00 b 4.10 20.00 3.75 19.85 3.45 19.55 b 3.15 19.25 3.00 18.90 3.00 18.50 l 3.00 5.50 b 3.00 5.10 3.15 4.75 3.45 4.45 b 3.75 4.15 4.10 4.00 4.50 4.00 l 19.50 4.00 b 19.90 4.00 20.25 4.15 20.55 4.45 b 20.85 4.75 21.00 5.10 21.00 5.50 l 21.00 18.50 b 21.00 18.90 20.85 19.25 20.55 19.55 b 20.25 19.85 19.90 20.00 19.50 20.00 l 4.50 20.00 m 4.50 18.50 l 19.50 18.50 l 19.50 5.50 l 4.50 5.50 l 4.50 18.50 m 6.75 14.97 l 10.30 14.97 b 10.51 14.97 10.69 14.90 10.83 14.76 b 10.98 14.62 11.05 14.44 11.05 14.22 l 11.05 13.72 b 11.05 13.56 11.00 13.42 10.89 13.31 b 10.78 13.20 10.64 13.15 10.47 13.15 l 10.38 13.15 b 10.21 13.15 10.07 13.20 9.96 13.31 b 9.85 13.42 9.80 13.56 9.80 13.72 l 7.25 13.72 l 7.25 10.28 l 9.80 10.28 b 9.80 10.44 9.85 10.58 9.96 10.69 b 10.07 10.80 10.21 10.85 10.38 10.85 l 10.47 10.85 b 10.64 10.85 10.78 10.80 10.89 10.69 b 11.00 10.58 11.05 10.44 11.05 10.28 l 11.05 9.78 b 11.05 9.56 10.98 9.38 10.83 9.24 b 10.69 9.10 10.51 9.03 10.30 9.03 l 6.75 9.03 b 6.54 9.03 6.36 9.10 6.22 9.24 b 6.07 9.38 6.00 9.56 6.00 9.78 l 6.00 14.22 b 6.00 14.44 6.07 14.62 6.22 14.76 b 6.36 14.90 6.54 14.97 6.75 14.97 m 17.27 9.03 l 13.72 9.03 b 13.51 9.03 13.33 9.10 13.19 9.24 b 13.05 9.38 12.97 9.56 12.97 9.78 l 12.97 14.22 b 12.97 14.44 13.05 14.62 13.19 14.76 b 13.33 14.90 13.51 14.97 13.72 14.97 l 17.27 14.97 b 17.49 14.97 17.67 14.90 17.81 14.76 b 17.95 14.62 18.02 14.44 18.02 14.22 l 18.02 13.72 b 18.02 13.56 17.97 13.42 17.86 13.31 b 17.75 13.20 17.61 13.15 17.45 13.15 l 17.35 13.15 b 17.19 13.15 17.05 13.20 16.94 13.31 b 16.83 13.42 16.78 13.56 16.77 13.72 l 14.22 13.72 l 14.22 10.28 l 16.77 10.28 b 16.77 10.44 16.83 10.58 16.94 10.69 b 17.05 10.80 17.19 10.85 17.35 10.85 l 17.45 10.85 b 17.61 10.85 17.75 10.80 17.86 10.69 b 17.97 10.58 18.02 10.44 18.02 10.28 l 18.02 9.78 b 18.02 9.56 17.95 9.38 17.81 9.24 b 17.67 9.10 17.49 9.03 17.27 9.03 m 4.50 18.50 l 4.50 5.50 l 4.50 18.50",
    fullscreen = "m 4.50 19.50 l 7.08 19.50 b 7.29 19.50 7.47 19.57 7.61 19.72 b 7.75 19.86 7.83 20.04 7.83 20.25 b 7.83 20.47 7.75 20.65 7.61 20.79 b 7.47 20.93 7.29 21.00 7.08 21.00 l 3.75 21.00 b 3.54 21.00 3.36 20.93 3.22 20.78 b 3.07 20.64 3.00 20.46 3.00 20.25 l 3.00 16.93 b 3.00 16.71 3.07 16.53 3.22 16.39 b 3.36 16.25 3.54 16.18 3.75 16.18 b 3.97 16.18 4.15 16.25 4.29 16.39 b 4.43 16.53 4.50 16.71 4.50 16.93 l 4.50 19.50 m 19.50 19.50 l 19.50 16.93 b 19.50 16.71 19.57 16.53 19.72 16.39 b 19.86 16.25 20.04 16.18 20.25 16.18 b 20.47 16.18 20.65 16.25 20.79 16.39 b 20.93 16.53 21.00 16.71 21.00 16.93 l 21.00 20.25 b 21.00 20.46 20.93 20.64 20.78 20.78 b 20.64 20.93 20.46 21.00 20.25 21.00 l 16.93 21.00 b 16.71 21.00 16.53 20.93 16.39 20.78 b 16.25 20.64 16.18 20.46 16.18 20.25 b 16.18 20.03 16.25 19.85 16.39 19.71 b 16.53 19.57 16.71 19.50 16.93 19.50 l 19.50 19.50 m 4.50 4.50 l 4.50 7.08 b 4.50 7.29 4.43 7.47 4.28 7.61 b 4.14 7.75 3.96 7.83 3.75 7.83 b 3.53 7.83 3.35 7.75 3.21 7.61 b 3.07 7.47 3.00 7.29 3.00 7.08 l 3.00 3.75 b 3.00 3.54 3.07 3.36 3.22 3.22 b 3.36 3.07 3.54 3.00 3.75 3.00 l 7.08 3.00 b 7.29 3.00 7.47 3.07 7.61 3.22 b 7.75 3.36 7.83 3.54 7.83 3.75 b 7.83 3.97 7.75 4.15 7.61 4.29 b 7.47 4.43 7.29 4.50 7.08 4.50 l 4.50 4.50 m 19.50 4.50 l 16.93 4.50 b 16.71 4.50 16.53 4.43 16.39 4.28 b 16.25 4.14 16.18 3.96 16.18 3.75 b 16.18 3.53 16.25 3.35 16.39 3.21 b 16.53 3.07 16.71 3.00 16.93 3.00 l 20.25 3.00 b 20.46 3.00 20.64 3.07 20.78 3.22 b 20.93 3.36 21.00 3.54 21.00 3.75 l 21.00 7.08 b 21.00 7.29 20.93 7.47 20.78 7.61 b 20.64 7.75 20.46 7.83 20.25 7.83 b 20.03 7.83 19.85 7.75 19.71 7.61 b 19.57 7.47 19.50 7.29 19.50 7.08 l 19.50 4.50",
    settings = "m 10.53 22.00 b 10.29 22.00 10.08 21.93 9.90 21.77 b 9.72 21.62 9.61 21.43 9.57 21.20 l 9.20 18.85 b 8.88 18.73 8.55 18.57 8.20 18.38 b 7.85 18.18 7.54 17.97 7.28 17.75 l 5.12 18.75 b 4.89 18.85 4.66 18.86 4.42 18.79 b 4.19 18.71 4.01 18.57 3.88 18.35 l 2.42 15.75 b 2.29 15.53 2.25 15.31 2.31 15.07 b 2.37 14.84 2.50 14.65 2.70 14.50 l 4.70 13.03 b 4.67 12.88 4.65 12.70 4.64 12.51 b 4.63 12.32 4.62 12.15 4.62 12.00 b 4.62 11.85 4.63 11.68 4.64 11.49 b 4.65 11.30 4.67 11.12 4.70 10.97 l 2.70 9.50 b 2.50 9.35 2.37 9.16 2.31 8.93 b 2.25 8.69 2.29 8.47 2.42 8.25 l 3.88 5.65 b 4.01 5.43 4.19 5.29 4.42 5.21 b 4.66 5.14 4.89 5.15 5.12 5.25 l 7.28 6.25 b 7.54 6.03 7.85 5.83 8.20 5.62 b 8.55 5.42 8.88 5.28 9.20 5.17 l 9.57 2.80 b 9.61 2.57 9.72 2.38 9.90 2.23 b 10.08 2.08 10.29 2.00 10.53 2.00 l 13.47 2.00 b 13.71 2.00 13.92 2.08 14.10 2.23 b 14.28 2.38 14.39 2.57 14.43 2.80 l 14.80 5.15 b 15.12 5.27 15.45 5.42 15.81 5.61 b 16.17 5.80 16.48 6.02 16.73 6.25 l 18.88 5.25 b 19.11 5.15 19.34 5.14 19.56 5.21 b 19.79 5.29 19.97 5.43 20.10 5.65 l 21.57 8.25 b 21.71 8.47 21.75 8.70 21.69 8.94 b 21.63 9.18 21.50 9.37 21.30 9.50 l 19.30 10.93 b 19.33 11.09 19.35 11.27 19.36 11.46 b 19.37 11.65 19.38 11.83 19.38 12.00 b 19.38 12.17 19.37 12.34 19.36 12.53 b 19.35 12.71 19.33 12.88 19.30 13.05 l 21.30 14.50 b 21.50 14.63 21.63 14.82 21.69 15.06 b 21.75 15.30 21.71 15.53 21.57 15.75 l 20.12 18.35 b 19.99 18.57 19.81 18.71 19.57 18.79 b 19.34 18.86 19.11 18.85 18.88 18.75 l 16.73 17.75 b 16.46 17.97 16.15 18.18 15.81 18.39 b 15.47 18.60 15.13 18.75 14.80 18.85 l 14.43 21.20 b 14.39 21.43 14.28 21.62 14.10 21.77 b 13.92 21.93 13.71 22.00 13.47 22.00 l 10.53 22.00 m 12.00 15.25 b 12.90 15.25 13.67 14.93 14.30 14.30 b 14.93 13.67 15.25 12.90 15.25 12.00 b 15.25 11.10 14.93 10.33 14.30 9.70 b 13.67 9.07 12.90 8.75 12.00 8.75 b 11.10 8.75 10.33 9.07 9.70 9.70 b 9.07 10.33 8.75 11.10 8.75 12.00 b 8.75 12.90 9.07 13.67 9.70 14.30 b 10.33 14.93 11.10 15.25 12.00 15.25",
}

local WHITE, BLACK, GREY = "FFFFFF", "000000", "AAAAAA"
local overlay = mp.create_osd_overlay("ass-events")
local meter = mp.create_osd_overlay("ass-events")
meter.hidden, meter.compute_bounds = true, true

local a, s, W, H = nil, 1, 0, 0
local zones, grabbed, dragging = {}, false, false
local mouse = { x = 0, y = 0, hover = false }
local full, peek, volume_open, volume_hover, flash = false, false, false, false, false
local skip_label, toast, total, last_skip = nil, nil, 0, 0
local info_open, help_rows = false, nil
local offer -- shown on a watched video: { next = unwatched playlist index, held = paused by us }
local soon -- playlist index announced shortly before the end
local doomed -- path whose trash icon was clicked once
local menu, playlist_open, scroll, selected = nil, false, 0, 1
local timers = {}
local drag_to
local menu_at -- pointer position of a right-click menu, nil for the settings button
local render, open_playlist, close_menu

-- RRGGBB to ASS BGR
local function bgr(rgb) return rgb:sub(5, 6) .. rgb:sub(3, 4) .. rgb:sub(1, 2) end
local ACCENT, DANGER = bgr(o.accent_color), bgr("E53935")

local function after(name, seconds, fn)
    if timers[name] then timers[name]:kill() end
    timers[name] = mp.add_timeout(seconds, function() fn() render() end)
end

local function say(message)
    toast = message
    after("toast", o.pause_icon_seconds, function() toast = nil end)
end

local offset = 0 -- vertical shift while the controls slide away
local slide_timer, slid = nil, 0

local function event(x, y, anchor, tags)
    a:new_event()
    a:pos(x, y + offset)
    a:append(string.format("{\\an%d\\bord0\\shad0%s}", anchor, tags))
end

local function box(x0, y0, x1, y1, color, alpha, r)
    if x1 - x0 < 0.5 then return end
    event(0, 0, 7, string.format("\\1c&H%s&\\1a&H%s&", color, alpha or "00"))
    a:draw_start()
    a:round_rect_cw(x0, y0, x1, y1, math.min(r or 0, (x1 - x0) / 2, (y1 - y0) / 2))
    a:draw_stop()
end

local function icon(name, cx, cy, size)
    local k = size * s / 24 * 8 -- \p4 draws in eighths of a pixel
    local path = ICONS[name]:gsub("[%d%.]+", function(n) return tostring(math.floor(n * k + 0.5)) end)
    event(cx - size * s / 2, cy - size * s / 2, 7, "\\1c&HFFFFFF&\\p4")
    a:append(path .. "{\\p0}")
end

local function escape(str) return mp.command_native({ "escape-ass", str }) end

local function width(str, size)
    meter.res_x, meter.res_y = W, H
    meter.data = string.format("{\\an7\\bord0\\fs%d}%s", size * s, escape(str))
    local r = meter:update()
    return r and r.x1 and r.x1 - r.x0 or 0
end

-- Shortens with an ellipsis, one UTF-8 character at a time
local function fit(str, size, room)
    local name, short = str, str
    while name ~= "" and width(short, size) > room do
        name = name:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
        short = name .. "…"
    end
    return short
end

local function text(x, y, anchor, str, size, bold, color)
    event(x, y, anchor, string.format("\\fs%d\\b%d\\1c&H%s&\\q2", size * s, bold and 1 or 0, color or WHITE))
    a:append(escape(str))
end

local function zone(x0, y0, x1, y1, click, drag) zones[#zones + 1] = { x0, y0, x1, y1, click, drag } end

local function button(name, x, y, action)
    icon(name, x, y, 26)
    zone(x - 17 * s, y - 20 * s, x + 17 * s, y + 20 * s, action)
end

local function clock(t)
    t = math.floor(t or 0)
    if t >= 3600 then return string.format("%d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60) end
    return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

-- "Channel YYMMDD - Title.ext", as named by the yt-dlp config
local function parse(filename)
    local name = filename:match("[^/]*$"):gsub("%.%w+$", "")
    local channel, title = name:match("^(.-) %d%d%d%d%d%d %- (.*)$")
    return ((title or name):gsub("_", " ")), channel and (channel:gsub("_", " "))
end

local function published(filename)
    local y, m, d = filename:match(" (%d%d)(%d%d)(%d%d) %- ")
    return y and string.format("%s/%s/20%s", d, m, y)
end

local function title()
    local stored = mp.get_property("media-title", "")
    if stored ~= mp.get_property("filename") then return stored end
    return (parse(stored))
end

local function author()
    local _, channel = parse(mp.get_property("filename", ""))
    return mp.get_property("metadata/by-key/artist") or channel
end

local function shade(y0, y1, down)
    local steps = 24
    for i = 0, steps - 1 do
        local strength = down and (1 - i / steps) or ((i + 1) / steps)
        local from = y0 + (y1 - y0) * i / steps
        box(0, from, W, y0 + (y1 - y0) * (i + 1) / steps, BLACK, string.format("%02X", 255 - math.floor(170 * strength)))
    end
end

-- Hover thumbnails: a few ffmpeg jobs prepare raw frames for the whole video, coarse positions
-- first, so the nearest ready one can be shown at once
local thumb = { dir = nil, running = 0, count = 0, set = nil, shown = nil, jobs = {} }
local JOBS, FRAMES = 4, 200

local function thumb_dir()
    if not thumb.dir then
        thumb.dir = string.format("%s/mpv-thumbs-%d", os.getenv("XDG_RUNTIME_DIR") or "/tmp", utils.getpid())
        mp.command_native({ name = "subprocess", playback_only = false, args = { "mkdir", "-p", thumb.dir } })
    end
    return thumb.dir
end

local function hide_thumbnail()
    if thumb.shown then mp.commandv("overlay-remove", 1) thumb.shown = nil end
end

local function next_bucket(set)
    if set.wanted and set.cache[set.wanted] == nil then return set.wanted end
    while #set.queue > 0 do
        local bucket = table.remove(set.queue)
        if set.cache[bucket] == nil then return bucket end
    end
end

local function work()
    local set = thumb.set
    while set and thumb.running < JOBS do
        local bucket = next_bucket(set)
        if not bucket then return end
        set.cache[bucket] = false -- in progress or failed
        thumb.running, thumb.count = thumb.running + 1, thumb.count + 1
        local out = string.format("%s/%d.bgra", thumb.dir, thumb.count)
        local job
        job = mp.command_native_async({ name = "subprocess", playback_only = false, args = {
            "nice", "ffmpeg", "-v", "error", "-threads", "2", "-noaccurate_seek", "-ss", tostring(bucket * set.step),
            "-i", set.path, "-map", "0:v:0", "-frames:v", "1", "-vf", string.format("scale=%d:%d", set.w, set.h),
            "-pix_fmt", "bgra", "-f", "rawvideo", "-y", out,
        } }, function(ok, result)
            thumb.running, thumb.jobs[job or out] = thumb.running - 1, nil
            local made = ok and result.status == 0 and utils.file_info(out)
            if set == thumb.set and made and made.size == set.w * set.h * 4 then
                set.cache[bucket] = out
                if set.wanted then render() end
            else
                os.remove(out)
            end
            work()
        end)
        thumb.jobs[job] = job
    end
end

local function on_battery()
    for _, name in ipairs(utils.readdir("/sys/class/power_supply") or {}) do
        local dir = "/sys/class/power_supply/" .. name .. "/"
        local kind, online = io.open(dir .. "type"), io.open(dir .. "online")
        local unplugged = kind and online and kind:read("*l") == "Mains" and online:read("*l") == "0"
        if kind then kind:close() end
        if online then online:close() end
        if unplugged then return true end
    end
    return false
end

-- The frames for the current file and window size, started on first use
local function thumbnail_set()
    local path = mp.get_property("path", "")
    local info = utils.file_info(path)
    local dw, dh = mp.get_property_number("dwidth"), mp.get_property_number("dheight")
    local duration = mp.get_property_number("duration", 0)
    if not (info and info.is_file and dw and dh and duration > 0) then return end
    -- capped: 200 frames are held in memory, and tall windows have a large scale
    local w = math.floor(o.thumbnail_width * math.min(s, 1.5) / 2) * 2
    local h = math.floor(w * dh / dw / 2) * 2
    local key = table.concat({ path, w, h }, "|")
    if thumb.set and thumb.set.key == key then return thumb.set end
    thumb_dir()
    for _, file in pairs(thumb.set and thumb.set.cache or {}) do
        if file then os.remove(file) end
    end
    hide_thumbnail()
    local step = math.max(duration / FRAMES, 2)
    local last = math.ceil(duration / step) - 1
    local set = { key = key, path = path, w = w, h = h, step = step, last = last, cache = {}, queue = {} }
    -- the queue is popped from the end, so add the finest spacing first
    -- on battery, only make the pictures actually hovered
    local ahead = (o.thumbnails_on_battery or not on_battery()) and { 1, 2, 4, 8, 16 } or {}
    for _, spacing in ipairs(ahead) do
        for bucket = last - last % spacing, 0, -spacing do
            if spacing == 16 or bucket % (spacing * 2) ~= 0 then set.queue[#set.queue + 1] = bucket end
        end
    end
    thumb.set = set
    work()
    return set
end

local function thumbnail(time, x, bottom)
    local set = thumbnail_set()
    if not set then return hide_thumbnail() end
    set.wanted = math.min(math.floor(time / set.step), set.last)
    work()
    local file
    for distance = 0, set.last do
        file = set.cache[set.wanted - distance] or set.cache[set.wanted + distance]
        if file then break end
    end
    if not file then return hide_thumbnail() end
    local left = math.floor(math.max(math.min(x - set.w / 2, W - set.w - 4), 4))
    local top = math.floor(bottom - set.h)
    local state = table.concat({ file, left, top }, "|")
    if thumb.shown ~= state then
        mp.commandv("overlay-add", 1, left, top, file, 0, "bgra", set.w, set.h, set.w * 4)
        thumb.shown = state
    end
end

-- How far each video was watched (0 to 1), for the line under its picture
local history_file = mp.command_native({ "expand-path", "~~state/progress.json" })
local position, length = nil, nil

local function read_history()
    local file = io.open(history_file)
    if not file then return {} end
    local data = utils.parse_json(file:read("*a"))
    file:close()
    return type(data) == "table" and data or {}
end

local history = read_history()

local function write_history()
    local file = io.open(history_file .. ".tmp", "w")
    if not file then return end
    file:write(utils.format_json(history))
    file:close()
    os.rename(history_file .. ".tmp", history_file)
end

-- By time left, so long videos are not cut short; the share stops short ones counting at once
local function watched(pos, len)
    return len - pos <= o.watched_remaining_seconds and pos / len >= 0.9
end

local function full_path(path) return utils.join_path(mp.get_property("working-directory", ""), path) end

mp.observe_property("time-pos", "number", function(_, value) position = value or position end)
mp.observe_property("duration", "number", function(_, value) length = value or length end)
mp.register_event("start-file", function() position, length = nil, nil end)

-- Runs on quit and on every switch to another video
mp.add_hook("on_unload", 50, function()
    local path = mp.get_property("path")
    if not (path and position and length and length > 0 and utils.file_info(path)) then return end
    local done = position / length
    -- a finished video starts over next time
    if watched(position, length) then
        done = 1
        mp.commandv("delete-watch-later-config")
    elseif mp.get_property_bool("save-position-on-quit") then
        mp.commandv("write-watch-later-config")
    end
    history = read_history() -- another mpv window may have written since
    -- watched stays watched, even when skipped or left early the next time
    if history[full_path(path)] == 1 then done = 1 end
    history[full_path(path)] = done
    write_history()
end)

-- Playlist pictures: the embedded cover art, or else a frame from the video
local art = { dim = {}, cache = {}, queue = {}, running = 0, count = 0, shown = {}, rows = {} }

local font_file
local function bold_font()
    font_file = font_file or mp.command_native({ name = "subprocess", playback_only = false, capture_stdout = true,
        args = { "fc-match", "-f", "%{file}", "sans:bold" } }).stdout
    return font_file
end

local function art_work()
    while art.running < JOBS and #art.queue > 0 do
        local want = table.remove(art.queue)
        art.running, art.count = art.running + 1, art.count + 1
        local out = string.format("%s/art-%d.bgra", thumb_dir(), art.count)
        local fit_box = string.format("scale=%d:%d:force_original_aspect_ratio=decrease,pad=%d:%d:(ow-iw)/2:(oh-ih)/2:color=black",
            want.w, want.h, want.w, want.h)
        local badge = ""
        local function extract(before, map, next_try)
            local args = { "nice", "ffmpeg", "-v", "error", "-threads", "1" }
            for _, v in ipairs(before) do args[#args + 1] = v end
            for _, v in ipairs({ "-i", want.path, "-map", map, "-frames:v", "1", "-vf", fit_box .. badge,
                "-pix_fmt", "bgra", "-f", "rawvideo", "-y", out }) do args[#args + 1] = v end
            local job
            job = mp.command_native_async({ name = "subprocess", playback_only = false, args = args }, function(ok, result)
                thumb.jobs[job or out] = nil
                local made = ok and result.status == 0 and utils.file_info(out)
                if made and made.size == want.w * want.h * 4 then
                    art.cache[want.key] = out
                elseif next_try then
                    return next_try()
                end
                art.running = art.running - 1
                render()
                art_work()
            end)
            thumb.jobs[job] = job
        end
        -- the length goes into the picture itself, bottom right
        local probe = "probe-" .. art.count
        thumb.jobs[probe] = mp.command_native_async({ name = "subprocess", playback_only = false, capture_stdout = true, args = {
            "ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", want.path,
        } }, function(ok, result)
            thumb.jobs[probe] = nil
            local seconds = ok and result.status == 0 and tonumber((result.stdout:match("[%d.]+")))
            if seconds and seconds >= 1 then
                badge = string.format(",drawtext=fontfile='%s':text='%s':fontcolor=white@0.8:fontsize=%d:" ..
                    "box=1:boxcolor=black@0.4:boxborderw=%d:x=w-text_w-%d:y=h-text_h-%d", bold_font(),
                    clock(seconds):gsub(":", "\\:"), math.floor(want.h * 0.2), math.floor(want.h * 0.05),
                    math.floor(want.h * 0.09), math.floor(want.h * 0.09))
            end
            extract({}, "0:disp:attached_pic", function() extract({ "-noaccurate_seek", "-ss", "10" }, "0:V:0") end)
        end)
    end
end

-- A darker, badged copy for watched videos; pictures are drawn above the ASS layer, so ffmpeg burns it in
local function dimmed(file, w, h)
    if art.dim[file] then return art.dim[file] end
    local b = o.watched_brightness
    local filter = string.format("colorchannelmixer=rr=%g:gg=%g:bb=%g,drawtext=fontfile='%s':text='Watched':" ..
        "fontcolor=white:fontsize=%d:x=(w-text_w)/2:y=(h-text_h)/2", b, b, b, bold_font(), math.floor(h * 0.22))
    local result = mp.command_native({ name = "subprocess", playback_only = false, args = {
        "ffmpeg", "-v", "error", "-f", "rawvideo", "-pix_fmt", "bgra", "-s", w .. "x" .. h, "-i", file,
        "-vf", filter, "-pix_fmt", "bgra", "-f", "rawvideo", "-y", file .. ".dim",
    } })
    art.dim[file] = result.status == 0 and file .. ".dim" or file
    return art.dim[file]
end

local autoplay_file = mp.command_native({ "expand-path", "~~state/autoplay" })
local autoplay = not utils.file_info(autoplay_file .. ".off")

local function next_unwatched()
    local list = mp.get_property_native("playlist", {})
    for i = mp.get_property_number("playlist-pos-1", 0) + 1, #list do
        if history[full_path(list[i].filename)] ~= 1 then return i, list[i] end
    end
end

local function toggle_autoplay()
    autoplay = not autoplay
    if autoplay then
        os.remove(autoplay_file .. ".off")
    else
        local file = io.open(autoplay_file .. ".off", "w")
        if file then file:close() end
    end
end

-- YouTube's switch: the knob slides right and shows play when on, pause when off
local function autoplay_switch(x, y, action)
    local cx = x + (autoplay and 8 or -8) * s
    box(x - 17 * s, y - 7 * s, x + 17 * s, y + 7 * s, WHITE, autoplay and "80" or "B4", 7 * s)
    box(cx - 10 * s, y - 10 * s, cx + 10 * s, y + 10 * s, autoplay and WHITE or GREY, "00", 10 * s)
    event(0, 0, 7, "\\1c&H000000&")
    a:draw_start()
    if autoplay then
        a:move_to(cx - 3 * s, y - 5 * s)
        a:line_to(cx + 5 * s, y)
        a:line_to(cx - 3 * s, y + 5 * s)
    else
        a:rect_cw(cx - 4 * s, y - 4.5 * s, cx - 1.5 * s, y + 4.5 * s)
        a:rect_cw(cx + 1.5 * s, y - 4.5 * s, cx + 4 * s, y + 4.5 * s)
    end
    a:draw_stop()
    zone(x - 20 * s, y - 20 * s, x + 20 * s, y + 20 * s, action)
end

-- The small announcement while the video is still playing
local function draw_soon()
    local item = mp.get_property_native("playlist", {})[soon]
    if not item then return end
    local w, h = math.floor(64 * s) * 2, math.floor(36 * s) * 2
    local x1, y1, pad = W - 12 * s, H - 76 * s, 8 * s
    local x0, y0 = x1 - w - 250 * s, y1 - h - pad * 2
    box(x0, y0, x1, y1, "181818", "18", 12 * s)
    zone(x0, y0, x1, y1, function() mp.set_property_number("playlist-pos-1", soon) end)
    local px, py = math.floor(x0 + pad), math.floor(y0 + pad)
    local path = full_path(item.filename)
    local key = table.concat({ path, w, h }, "|")
    box(px, py, px + w, py + h, BLACK, "40")
    art.rows[#art.rows + 1] = { key = key, x = px, y = py, w = w, h = h }
    if art.cache[key] == nil then
        art.cache[key] = false
        art.queue[#art.queue + 1] = { key = key, path = path, w = w, h = h }
    end
    local left = px + w + 12 * s
    local label = "Up next"
    local remaining = autoplay and not mp.get_property_bool("eof-reached") and mp.get_property_number("playtime-remaining")
    if remaining then label = label .. " in " .. math.ceil(remaining) .. " s" end
    text(left, y0 + 28 * s, 4, label, 14, false, GREY)
    text(left, y0 + 58 * s, 4, fit(item.title or (parse(item.filename)), 16, x1 - left - 12 * s), 16, true)
end

-- Puts the pictures for the visible rows on screen and removes the others
local function show_art()
    for slot = 1, math.max(#art.rows, #art.shown) do
        local row, state = art.rows[slot], nil
        local file = row and art.cache[row.key]
        if file and row.dim then file = dimmed(file, row.w, row.h) end
        if file then state = table.concat({ file, row.x, row.y }, "|") end
        if art.shown[slot] ~= state then
            if state then
                mp.commandv("overlay-add", slot + 1, row.x, row.y, file, 0, "bgra", row.w, row.h, row.w * 4)
            else
                mp.commandv("overlay-remove", slot + 1)
            end
            art.shown[slot] = state
        end
    end
end

mp.register_event("shutdown", function()
    -- stop the jobs first, or they write into the folder while it is removed
    thumb.set = nil
    for _, job in pairs(thumb.jobs) do mp.abort_async_command(job) end
    if thumb.dir then mp.command_native({ name = "subprocess", playback_only = false, args = { "rm", "-rf", thumb.dir } }) end
end)

local function bar(x0, x1, y)
    local duration = mp.get_property_number("duration", 0)
    if duration <= 0 then return hide_thumbnail() end
    local hover = full and not menu and not playlist_open and (dragging == "bar"
        or mouse.hover and math.abs(mouse.y - y) < 14 * s and mouse.x >= x0 and mouse.x <= x1)
    local h = (hover and 7 or 4) * s
    local function at(t) return x0 + (x1 - x0) * math.min(t / duration, 1) end
    local played = at(mp.get_property_number("time-pos", 0))
    local buffered = at(mp.get_property_number("demuxer-cache-time", 0))
    local chapters = mp.get_property_native("chapter-list", {})
    local edges = { x0 }
    for _, c in ipairs(chapters) do
        if c.time > 0 and c.time < duration then edges[#edges + 1] = at(c.time) end
    end
    edges[#edges + 1] = x1
    for i = 1, #edges - 1 do
        local from, to = edges[i] + (i > 1 and 1.5 * s or 0), edges[i + 1] - (i < #edges - 1 and 1.5 * s or 0)
        box(from, y - h / 2, to, y + h / 2, WHITE, "B4")
        box(from, y - h / 2, math.min(to, buffered), y + h / 2, WHITE, "80")
        box(from, y - h / 2, math.min(to, played), y + h / 2, ACCENT)
    end
    if skip_label then
        local half = (#skip_label * 4.5 + 10) * s
        local x = math.max(math.min(played, x1 - half), x0 + half)
        box(x - half, y - 12 * s, x + half, y + 12 * s, ACCENT, "00", 12 * s)
        text(x, y, 5, skip_label, 16, true, BLACK)
    else
        box(played - 7 * s, y - 7 * s, played + 7 * s, y + 7 * s, ACCENT, "00", 7 * s)
    end
    if hover then
        local t = math.max(math.min((mouse.x - x0) / (x1 - x0), 1), 0) * duration
        local label = clock(t)
        for _, c in ipairs(chapters) do
            if c.time <= t and c.title then label = c.title .. "  " .. clock(t) end
        end
        local half = width(label, 16) / 2
        text(math.max(math.min(mouse.x, x1 - half), x0 + half), y - 14 * s, 2, label, 16, true)
        thumbnail(t, mouse.x, y - 38 * s)
    else
        if thumb.set then thumb.set.wanted = nil end
        hide_thumbnail()
    end
    local function seek(x, mode)
        mp.commandv("seek", math.max(math.min((x - x0) / (x1 - x0), 1), 0) * duration, "absolute+" .. (mode or "exact"))
    end
    zone(x0, y - 14 * s, x1, y + 14 * s, function(x) dragging = "bar" seek(x) end, function(x) seek(x, "keyframes") end)
end

local function mix(from, to, amount)
    local out = {}
    for i = 1, 5, 2 do
        local a0, b0 = tonumber(from:sub(i, i + 1), 16), tonumber(to:sub(i, i + 1), 16)
        out[#out + 1] = string.format("%02X", math.floor(a0 + (b0 - a0) * amount + 0.5))
    end
    return bgr(table.concat(out))
end

local function volume_state()
    local volume = mp.get_property_bool("mute") and 0 or mp.get_property_number("volume", 0)
    local max = mp.get_property_number("volume-max", 130)
    local color = volume > 100 and mix(o.boost_from_color, o.boost_to_color, math.min((volume - 100) / (max - 100), 1)) or ACCENT
    return volume, max, color
end

-- The part above 100% fades from one boost color to the other
local function boost(volume, max, cap, segment)
    local steps = 16
    for i = 0, steps - 1 do
        local low, high = 100 + (max - 100) * i / steps, 100 + (max - 100) * (i + 1) / steps
        if volume - cap > low then
            segment(low, math.min(high, volume - cap), mix(o.boost_from_color, o.boost_to_color, i / (steps - 1)))
        end
    end
end

-- Shown on the right for Up/Down and the wheel
local function volume_meter()
    local volume, max, color = volume_state()
    local x, top, bottom = W - 36 * s, H / 2 - 110 * s, H / 2 + 110 * s
    local function at(v) return bottom - (bottom - top) * math.min(v / max, 1) end
    box(x - 24 * s, top - 40 * s, x + 24 * s, bottom + 44 * s, BLACK, "70", 24 * s)
    box(x - 3 * s, top, x + 3 * s, bottom, WHITE, "B4", 3 * s)
    box(x - 3 * s, at(math.min(volume, 100)), x + 3 * s, bottom, ACCENT, "00", 3 * s)
    -- rounded end first, then the fade stops short of it
    if volume > 100 then box(x - 3 * s, at(volume), x + 3 * s, at(100), color, "00", 3 * s) end
    boost(volume, max, 3 * s * max / (bottom - top), function(low, high, c) box(x - 3 * s, at(high), x + 3 * s, at(low), c) end)
    box(x - 10 * s, at(100) - s, x + 10 * s, at(100) + s, WHITE, "40")
    text(x, top - 20 * s, 5, string.format("%d%%", math.floor(volume + 0.5)), 16, true, color)
    icon(mp.get_property_bool("mute") and "muted" or "volume", x, bottom + 22 * s, 22)
end

local function volume_slider(row, x0)
    local from, to = x0 + 76 * s, x0 + 156 * s
    local volume, max, color = volume_state()
    local function at(v) return from + (to - from) * math.min(v / max, 1) end
    box(from, row - 2 * s, to, row + 2 * s, WHITE, "B4", 2 * s)
    box(from, row - 2 * s, at(math.min(volume, 100)), row + 2 * s, ACCENT, "00", 2 * s)
    if volume > 100 then box(at(100), row - 2 * s, at(volume), row + 2 * s, color, "00", 2 * s) end
    boost(volume, max, 2 * s * max / (to - from), function(low, high, c) box(at(low), row - 2 * s, at(high), row + 2 * s, c) end)
    box(at(volume) - 6 * s, row - 6 * s, at(volume) + 6 * s, row + 6 * s, color, "00", 6 * s)
    text(to + 14 * s, row, 4, string.format("%d%%", math.floor(volume + 0.5)), 17, false, color)
    local function set(x)
        mp.set_property_bool("mute", false)
        mp.set_property_number("volume", math.floor(math.max(math.min((x - from) / (to - from), 1), 0) * max + 0.5))
    end
    zone(from - 6 * s, row - 16 * s, to + 6 * s, row + 16 * s, function(x) dragging = "volume" set(x) end, set)
end

local function tracks(kind)
    local found = {}
    for _, track in ipairs(mp.get_property_native("track-list", {})) do
        if track.type == kind then found[#found + 1] = track end
    end
    return found
end

local function track_name(track) return track.title or track.lang or ("Track " .. track.id) end

local function captions()
    if #tracks("sub") == 0 then
        say("No subtitles for this video")
    else
        if not mp.get_property_number("sid") then
            mp.set_property("sid", "auto")
            mp.set_property_bool("sub-visibility", true)
        else
            mp.command("no-osd cycle sub-visibility")
        end
        say(mp.get_property_bool("sub-visibility") and "Subtitles on" or "Subtitles off")
    end
    render()
end

local function open_menu(name)
    if playlist_open then open_playlist() end
    if not menu then
        mp.add_forced_key_binding("ESC", "menu-close", function() close_menu() end)
    end
    menu = name
    render()
end

function close_menu()
    menu, menu_at = nil, nil
    mp.remove_key_binding("menu-close")
    render()
end

-- Rows are { label, value on the right, action, checked }
local function menu_rows()
    local rows = {}
    local function row(label, value, action, checked) rows[#rows + 1] = { label, value, action, checked } end
    local speed = mp.get_property_number("speed", 1)
    if menu == "main" then
        local function current(kind, property, none)
            local id = mp.get_property_number(property)
            for _, track in ipairs(tracks(kind)) do
                if track.id == id then return track_name(track) end
            end
            return none
        end
        row("Speed", string.format("%gx", speed), function() open_menu("speed") end)
        row("Subtitles", current("sub", "sid", "Off"), function() open_menu("sub") end)
        row("Audio", current("audio", "aid", "Off"), function() open_menu("audio") end)
        if menu_at then
            local function run(command) return function() close_menu() mp.command(command) end end
            row("Playlist", nil, run("script-binding ui/playlist"))
            row("Video information", nil, run("script-binding ui/info"))
            row("Keyboard shortcuts", nil, run("script-binding ui/help"))
            row("More…", nil, run("script-binding select/menu"))
        end
        return rows
    end
    row(({ speed = "‹  Speed", sub = "‹  Subtitles", audio = "‹  Audio" })[menu], nil, function() open_menu("main") end)
    if menu == "speed" then
        for value in o.speeds:gmatch("[%d%.]+") do
            local v = tonumber(value)
            row(value .. "x", nil, function() mp.set_property_number("speed", v) close_menu() end, math.abs(speed - v) < 0.01)
        end
    else
        local property = menu == "sub" and "sid" or "aid"
        local id = mp.get_property_number(property)
        -- hidden subtitles count as off
        if menu == "sub" and not mp.get_property_bool("sub-visibility") then id = nil end
        if menu == "sub" then
            row("Off", nil, function() mp.set_property("sid", "no") close_menu() end, not id)
        end
        for _, track in ipairs(tracks(menu)) do
            row(track_name(track), nil, function()
                mp.set_property_number(property, track.id)
                if property == "sid" then mp.set_property_bool("sub-visibility", true) end
                close_menu()
            end, track.id == id)
        end
    end
    return rows
end

local function draw_menu()
    local rows = menu_rows()
    local rh, wide = math.min((menu_at and 28 or 36) * s, (H - 110 * s) / #rows), (menu_at and 250 or 280) * s
    local x1, y1 = W - 12 * s, H - 74 * s
    local x0, y0 = x1 - wide, y1 - rh * #rows - 16 * s
    if menu_at then
        local tall = y1 - y0
        x0 = math.max(math.min(menu_at.x, W - wide - 8 * s), 8 * s)
        y0 = math.max(math.min(menu_at.y, H - tall - 8 * s), 8 * s)
        x1, y1 = x0 + wide, y0 + tall
    end
    box(x0, y0, x1, y1, "181818", "18", 14 * s)
    zone(x0, y0, x1, y1, function() end)
    for i, r in ipairs(rows) do
        local y = y0 + 8 * s + rh * (i - 1)
        if mouse.x >= x0 and mouse.x <= x1 and mouse.y >= y and mouse.y < y + rh then
            box(x0 + 6 * s, y, x1 - 6 * s, y + rh, WHITE, "DD", 8 * s)
        end
        if r[4] then box(x0 + 14 * s, y + rh / 2 - 4 * s, x0 + 22 * s, y + rh / 2 + 4 * s, ACCENT, "00", 4 * s) end
        text(x0 + 32 * s, y + rh / 2, 4, fit(r[1], 17, 150 * s), 17)
        if r[2] then text(x1 - 16 * s, y + rh / 2, 6, fit(r[2], 16, 90 * s) .. "  ›", 16, false, GREY) end
        zone(x0, y, x1, y + rh, r[3])
    end
end

local function draw_info()
    local rows = {}
    local function row(label, value) if value and value ~= "" then rows[#rows + 1] = { label, value } end end
    local filename = mp.get_property("filename", "")
    row("Published", published(filename))
    local vw, vh = mp.get_property_number("width"), mp.get_property_number("height")
    local fps = mp.get_property_number("container-fps")
    row("Video", vw and string.format("%d × %d%s, %s", vw, vh,
        fps and string.format(", %.0f fps", fps) or "", mp.get_property("video-format", "?")))
    local audio = mp.get_property("audio-codec-name")
    local channels = mp.get_property_number("audio-params/channel-count")
    row("Audio", audio and audio .. (channels and ", " .. channels .. " ch" or ""))
    local bytes = mp.get_property_number("file-size")
    row("Size", bytes and (bytes >= 1e9 and string.format("%.2f GB", bytes / 1e9) or string.format("%.0f MB", bytes / 1e6)))
    local decoder = mp.get_property("hwdec-current", "no")
    row("Decoding", decoder == "no" and "Processor" or "Graphics card (" .. decoder .. ")")
    row("Dropped frames", string.format("%d / %d", mp.get_property_number("frame-drop-count", 0),
        mp.get_property_number("estimated-frame-count", 0)))

    local x0, y0, rh, gap = 20 * s, 72 * s, 24 * s, 14 * s
    local labels, values = 0, 0
    for _, r in ipairs(rows) do
        labels, values = math.max(labels, width(r[1], 17)), math.max(values, width(r[2], 17))
    end
    box(x0, y0, x0 + labels + values + gap * 3, y0 + rh * #rows + 12 * s, "101010", "30", 8 * s)
    for i, r in ipairs(rows) do
        local mid = y0 + 6 * s + rh * (i - 0.5)
        text(x0 + gap, mid, 4, r[1], 17, false, GREY)
        text(x0 + gap * 2 + labels, mid, 4, r[2], 17)
    end
end

-- The keys and their descriptions come from input.conf, so remapping needs no change here
local function read_help()
    local rows, by_text = {}, {}
    local names = { RIGHT = "→", LEFT = "←", UP = "↑", DOWN = "↓", BS = "Backspace", SPACE = "Space", ESC = "Esc",
        HOME = "Home", END = "End", MBTN_LEFT = "Click", MBTN_LEFT_DBL = "Double-click", MBTN_RIGHT = "Right-click",
        WHEEL_UP = "Wheel ↑", WHEEL_DOWN = "Wheel ↓" }
    for line in io.lines(mp.find_config_file("input.conf") or os.devnull) do
        local key, label = line:match("^([^#%s]%S*)%s.-%s#%s*(.+)$")
        if key then
            local row = by_text[label]
            if not row then
                row = { label = label, keys = {} }
                by_text[label], rows[#rows + 1] = row, row
            end
            row.keys[#row.keys + 1] = names[key] or (key:gsub("(%u+)$", function(k) return names[k] or k end))
        end
    end
    return rows
end

local function draw_help()
    local half = math.ceil(#help_rows / 2)
    local rh, gap = math.min(23 * s, (H - 60 * s) / half), 14 * s
    local lines, labels, keys = {}, 0, 0
    for i, r in ipairs(help_rows) do
        lines[i] = #r.keys > 4 and r.keys[1] .. " – " .. r.keys[#r.keys] or table.concat(r.keys, "  ")
        labels, keys = math.max(labels, width(r.label, 16)), math.max(keys, width(lines[i], 16))
    end
    local column = labels + gap + keys
    local wide, tall = column * 2 + gap * 4, rh * half + 20 * s
    local x0, y0 = (W - wide) / 2, (H - tall) / 2
    box(x0, y0, x0 + wide, y0 + tall, "101010", "18", 10 * s)
    for i, r in ipairs(help_rows) do
        local x = x0 + gap + (i > half and column + gap * 2 or 0)
        local y = y0 + 10 * s + rh * ((i - 1) % half + 0.5)
        text(x, y, 4, r.label, 16, false, GREY)
        text(x + labels + gap, y, 4, lines[i], 16)
    end
end

local function toggle_help()
    if playlist_open then open_playlist() end
    help_rows = not help_rows and read_help() or nil
    if help_rows then
        mp.add_forced_key_binding("ESC", "help-close", function() toggle_help() end)
    else
        mp.remove_key_binding("help-close")
    end
    render()
end

local function playlist_geometry()
    local row = o.playlist_row * s
    local wide = math.min(o.playlist_width * s, W)
    return W - wide, row, math.max(math.floor((H - 80 * s) / row), 1)
end

local function play(index)
    mp.commandv("set", "playlist-pos-1", index)
end

-- To the trash rather than gone for good, so a wrong pick can be restored
local function delete(index, path)
    if doomed ~= path then
        doomed = path
        return after("doomed", 3, function() doomed = nil end)
    end
    doomed = nil
    local result = mp.command_native({ name = "subprocess", playback_only = false, capture_stderr = true,
        args = { "gio", "trash", "--", path } })
    if result.status ~= 0 then return say("Could not delete the video") end
    mp.commandv("playlist-remove", index - 1)
    mp.commandv("delete-watch-later-config", path)
    history = read_history()
    history[path] = nil
    write_history()
    if offer then offer.next = next_unwatched() end
    if soon then soon = next_unwatched() end
end

local function draw_playlist()
    for _, want in ipairs(art.queue) do art.cache[want.key] = nil end
    art.queue = {}
    local list = mp.get_property_native("playlist", {})
    local x0, row, rows = playlist_geometry()
    scroll = math.max(math.min(scroll, #list - rows), 0)
    box(x0, 0, W, H, "101010", "18")
    zone(x0, 0, W, H, function() end)
    text(x0 + 20 * s, 34 * s, 4, "Playlist", 22, true)
    text(W - 20 * s, 34 * s, 6, string.format("%d / %d", mp.get_property_number("playlist-pos-1", 0), #list), 16, false, GREY)
    for i = scroll + 1, math.min(scroll + rows, #list) do
        local y = 64 * s + row * (i - scroll - 1)
        local item = list[i]
        local name, channel = parse(item.filename)
        local over = mouse.x >= x0 and mouse.y >= y and mouse.y < y + row
        if i == selected or over then box(x0 + 8 * s, y, W - 8 * s, y + row, WHITE, "DD", 8 * s) end
        local ph = math.floor((row - 16 * s) / 2) * 2
        local pw = math.floor(ph * 16 / 9 / 2) * 2
        local px, py = math.floor(x0 + 22 * s), math.floor(y + (row - ph) / 2 - 2 * s)
        local path = utils.join_path(mp.get_property("working-directory", ""), item.filename)
        local key = table.concat({ path, pw, ph }, "|")
        local done = history[path]
        if item.current and done ~= 1 and position and length and length > 0 then
            done = watched(position, length) and 1 or position / length
        end
        art.rows[#art.rows + 1] = { key = key, x = px, y = py, w = pw, h = ph, dim = done == 1 }
        box(px, py, px + pw, py + ph, BLACK, "40")
        if done then
            local top = py + ph + 2 * s
            box(px, top, px + pw, top + 3 * s, WHITE, "B4")
            box(px, top, px + pw * math.min(done, 1), top + 3 * s, ACCENT)
        end
        if art.cache[key] == nil then
            art.cache[key] = false -- queued or failed
            art.queue[#art.queue + 1] = { key = key, path = path, w = pw, h = ph }
        end
        local left = px + pw + 12 * s
        -- always on watched videos, on the others only under the pointer
        local can_delete = not item.current and (done == 1 or mouse.hover and over)
        local room = W - left - (can_delete and 56 or 16) * s
        local date = published(item.filename:match("[^/]*$"))
        if date then channel = channel and (channel .. "  •  " .. date) or date end
        text(left, y + (channel and row * 0.36 or row / 2), 4, fit(item.title or name, 16, room), 16, item.current, done == 1 and GREY)
        if channel then text(left, y + row * 0.68, 4, fit(channel, 14, room), 14, false, GREY) end
        zone(x0, y, W, y + row, function() play(i) end)
        if can_delete then
            local cx, cy = W - 30 * s, y + row / 2
            if doomed == path then box(cx - 16 * s, cy - 16 * s, cx + 16 * s, cy + 16 * s, DANGER, "00", 16 * s) end
            icon("trash", cx, cy, 20)
            zone(cx - 18 * s, cy - 18 * s, cx + 18 * s, cy + 18 * s, function() delete(i, path) end)
        end
    end
end

-- The left button is only taken over controls, so dragging the window works elsewhere
local function click(e)
    if e.event == "up" then
        if dragging then
            dragging = false
            render()
        end
    elseif e.event == "down" or e.event == "press" then
        for i = #zones, 1, -1 do
            local z = zones[i]
            if mouse.x >= z[1] and mouse.x <= z[3] and mouse.y >= z[2] and mouse.y <= z[4] then
                z[5](mouse.x)
                if dragging then dragging = z[6] and dragging end
                if dragging then drag_to = z[6] end
                if e.event == "press" then dragging = false end
                return render()
            end
        end
        if menu then close_menu() end
    end
end

local function update_grab()
    local over = menu ~= nil or dragging ~= false
    for _, z in ipairs(zones) do
        over = over or mouse.hover and mouse.x >= z[1] and mouse.x <= z[3] and mouse.y >= z[2] and mouse.y <= z[4]
    end
    if over and not grabbed then
        mp.add_forced_key_binding("MBTN_LEFT", "click", click, { complex = true })
        mp.add_forced_key_binding("MBTN_LEFT_DBL", "double-click", function() end)
    elseif grabbed and not over then
        mp.remove_key_binding("click")
        mp.remove_key_binding("double-click")
    end
    grabbed = over
end

function render()
    W, H = mp.get_osd_size()
    if W <= 0 or H <= 0 then return end
    s, a, zones = H / 720, assdraw.ass_new(), {}
    local x0, x1, bar_y, row = 12 * s, W - 12 * s, H - 54 * s, H - 25 * s

    if full then thumbnail_set() end
    if full or peek or skip_label or menu or dragging then
        -- the bar stays put if something else still needs it
        if not (peek or skip_label or menu or dragging) then offset = slid * slid * 120 * s end
        shade(H - 120 * s, H)
        bar(x0, x1, bar_y)
        local buttons = full or menu or dragging
        -- opens over the speaker icon and stays while the pointer is on it or its slider
        local on_row = mouse.hover and math.abs(mouse.y - row) < 20 * s
        volume_hover = on_row and mouse.x > x0 + 37 * s and mouse.x < x0 + (volume_hover and 216 or 71) * s
        local open = buttons and (volume_hover or dragging == "volume")
        local time = clock(mp.get_property_number("time-pos")) .. " / " .. clock(mp.get_property_number("duration"))
        -- on the clock, allowing for speed
        local remaining = mp.get_property_number("playtime-remaining")
        if remaining then time = time .. "  ·  ends " .. os.date("%H:%M", os.time() + math.floor(remaining)) end
        local chapter = mp.get_property_native("chapter-list", {})[mp.get_property_number("chapter", -1) + 1]
        -- without the buttons (skipping), the chapter goes in the same pill
        if not buttons and chapter and chapter.title then
            time = time .. "  ·  " .. fit(chapter.title, 17, x1 - x0 - width(time, 17) - 60 * s)
        end
        -- beside the buttons when they are shown, centred when only the bar is
        local tw = width(time, 17)
        local left = buttons and x0 + (open and 222 or 80) * s or W / 2 - tw / 2 - 12 * s
        box(left, row - 17 * s, left + tw + 24 * s, row + 17 * s, BLACK, "80", 17 * s)
        text(left + 12 * s, row, 4, time, 17)
        if buttons then
            if chapter and chapter.title then
                local from = left + tw + 34 * s
                text(from, row, 4, fit(chapter.title, 17, x1 - 240 * s - from), 17)
            end
            if open then volume_slider(row, x0) end
            -- shown only when not 1x; click to reset
            local speed = mp.get_property_number("speed", 1)
            if math.abs(speed - 1) > 0.001 then
                local label = string.format("%gx", math.floor(speed * 100 + 0.5) / 100)
                local right = x1 - 164 * s
                local from = right - width(label, 16) - 20 * s
                box(from, row - 14 * s, right, row + 14 * s, ACCENT, "00", 14 * s)
                text((from + right) / 2, row, 5, label, 16, true, BLACK)
                zone(from, row - 20 * s, right, row + 20 * s, function() mp.set_property_number("speed", 1) end)
            end
            button(mp.get_property_bool("pause") and "play" or "pause", x0 + 18 * s, row, function()
                mp.command("no-osd cycle pause")
                mp.command("script-binding ui/flash-pause-indicator")
            end)
            button(mp.get_property_bool("mute") and "muted" or "volume", x0 + 54 * s, row, function() mp.command("no-osd cycle mute") end)
            button("fullscreen", x1 - 18 * s, row, function() mp.command("no-osd cycle fullscreen") end)
            button("settings", x1 - 58 * s, row, function() if menu then close_menu() else open_menu("main") end end)
            button("captions", x1 - 98 * s, row, captions)
            autoplay_switch(x1 - 140 * s, row, function()
                toggle_autoplay()
                say("Autoplay is " .. (autoplay and "on" or "off"))
            end)
            if mp.get_property_bool("sub-visibility") and mp.get_property_number("sid") then
                box(x1 - 108 * s, row + 13 * s, x1 - 88 * s, row + 16 * s, ACCENT)
            end
        end
    else
        hide_thumbnail()
    end
    offset = -slid * slid * 90 * s
    if full then
        shade(0, 90 * s, true)
        text(20 * s, 28 * s, 4, fit(title(), 22, W - 40 * s), 22, true)
        local by = author()
        if by then text(20 * s, 48 * s, 4, by, 17, false, GREY) end
    end
    offset = 0
    if volume_open then volume_meter() end
    if offer and not (menu or playlist_open) then
        local label = offer.next and "Watched  ·  Skip  ›" or "Watched"
        local right, y = W - 12 * s, H - 92 * s
        local left = right - width(label, 17) - 32 * s
        box(left, y - 18 * s, right, y + 18 * s, "181818", "18", 18 * s)
        text((left + right) / 2, y, 5, label, 17, true)
        zone(left, y - 18 * s, right, y + 18 * s, function()
            if offer.next then mp.set_property_number("playlist-pos-1", offer.next) end
        end)
    end
    if toast then
        local half, y = width(toast, 20) / 2 + 16 * s, H - 100 * s
        box(W / 2 - half, y - 18 * s, W / 2 + half, y + 18 * s, BLACK, "70", 18 * s)
        text(W / 2, y, 5, toast, 20, true)
    end
    if flash then
        local cx, cy, r = W / 2, H / 2, 34 * s
        box(cx - r, cy - r, cx + r, cy + r, BLACK, "70", r)
        icon(mp.get_property_bool("pause") and "pause" or "play", cx, cy, 32)
    end
    if info_open then draw_info() end
    if menu then draw_menu() end
    art.rows = {}
    if playlist_open then draw_playlist() end
    if soon and not (offer or menu or playlist_open or help_rows) then draw_soon() end
    if help_rows then draw_help() end
    overlay.res_x, overlay.res_y, overlay.data = W, H, a.text
    overlay:update()
    show_art()
    art_work()
    update_grab()
end

local function stop_slide()
    if slide_timer then slide_timer:kill() slide_timer = nil end
    slid = 0
end

-- Bottom controls slide down and the title slides up, then they are gone
local function hide()
    if not full or slide_timer then return end
    local start = mp.get_time()
    slide_timer = mp.add_periodic_timer(1 / 60, function()
        slid = math.min((mp.get_time() - start) / math.max(o.slide_seconds, 0.001), 1)
        if slid >= 1 then
            stop_slide()
            full = false
        end
        render()
    end)
end

local function show()
    stop_slide()
    full = true
    after("full", o.ui_seconds, function()
        -- stay while the pointer rests on a control
        if not (dragging or grabbed) then hide() end
    end)
    render()
end

local function show_bar()
    peek = true
    after("peek", o.ui_seconds, function() peek = false end)
    render()
end

local function show_volume()
    volume_open = true
    after("volume", o.pause_icon_seconds, function() volume_open = false end)
    render()
end

local function show_pause()
    flash = true
    after("flash", o.pause_icon_seconds, function() flash = false end)
    render()
end

local function select_row(delta)
    local _, _, rows = playlist_geometry()
    selected = math.max(math.min(selected + delta, mp.get_property_number("playlist-count", 0)), 1)
    scroll = math.max(math.min(scroll, selected - 1), selected - rows)
    render()
end

local list_keys = {
    UP = function() select_row(-1) end,
    DOWN = function() select_row(1) end,
    ENTER = function() play(selected) open_playlist() end,
    ESC = function() open_playlist() end,
}

-- Touchpads send many small steps (scale < 1), so add them up until a whole row
local wheel_rest = 0
local function wheel(direction)
    return function(e)
        if e.event == "up" then return end
        wheel_rest = wheel_rest + direction * (e.scale or 1) * o.playlist_scroll
        local rows = wheel_rest < 0 and math.ceil(wheel_rest) or math.floor(wheel_rest)
        if rows ~= 0 then
            wheel_rest, scroll = wheel_rest - rows, scroll + rows
            render()
        end
    end
end

-- Brings a folder playlist up to date; playlists you made yourself are left alone
local function refresh_folder()
    local list = mp.get_property_native("playlist", {})
    local exts = {}
    for _, ext in ipairs(mp.get_property_native("video-exts", {})) do exts[ext] = true end
    local function video(path) return exts[(path:match("%.([^./]+)$") or ""):lower()] end
    local source
    for _, item in ipairs(list) do source = source or item["playlist-path"] end
    if not (source and video(source)) then return end -- an m3u sets its own path here
    local dir = utils.split_path(source)
    local files = utils.readdir(dir, "files")
    if not files then return end

    local present, listed = {}, {}
    for _, name in ipairs(files) do
        if video(name) and name:sub(1, 1) ~= "." then present[utils.join_path(dir, name)] = true end
    end
    for i = #list, 1, -1 do
        local path = list[i].filename
        listed[path] = true
        if not present[path] and not list[i].current and utils.split_path(path) == dir then
            mp.commandv("playlist-remove", i - 1)
            table.remove(list, i)
        end
    end
    -- numbers compare by value, as in mpv's own ordering
    local function key(path)
        return (path:lower():gsub("%d+", function(n) return string.format("%020d", tonumber(n)) end))
    end
    for path in pairs(present) do
        if not listed[path] then
            local index = #list + 1
            for i, item in ipairs(list) do
                if key(item.filename) > key(path) then index = i break end
            end
            mp.commandv("loadfile", path, "insert-at", index - 1)
            table.insert(list, index, { filename = path })
        end
    end
end

-- Toggles the panel
function open_playlist()
    playlist_open = not playlist_open
    if playlist_open and menu then close_menu() end
    if playlist_open then
        refresh_folder()
        selected = mp.get_property_number("playlist-pos-1", 1)
        W, H = mp.get_osd_size()
        s = H / 720
        local _, _, rows = playlist_geometry()
        scroll = selected - math.ceil(rows / 2)
    end
    for key, fn in pairs(list_keys) do
        if playlist_open then
            mp.add_forced_key_binding(key, "list-" .. key, fn, { repeatable = true })
        else
            mp.remove_key_binding("list-" .. key)
        end
    end
    for key, direction in pairs({ WHEEL_UP = -1, WHEEL_DOWN = 1 }) do
        if playlist_open then
            mp.add_forced_key_binding(key, "list-" .. key, wheel(direction), { complex = true })
        else
            mp.remove_key_binding("list-" .. key)
        end
    end
    render()
end

mp.observe_property("mouse-pos", "native", function(_, value)
    if not value then return end
    local moved = value.x ~= mouse.x or value.y ~= mouse.y
    mouse = value
    if dragging and drag_to then drag_to(mouse.x) end
    if not mouse.hover and not dragging then
        hide()
        render()
    elseif moved then
        show()
    end
end)

for _, name in ipairs({ "time-pos", "pause", "mute", "volume", "speed", "sid", "aid", "sub-visibility",
    "playlist", "osd-dimensions", "frame-drop-count", "path" }) do
    mp.observe_property(name, "native", function()
        if full or peek or skip_label or offer or volume_open or menu or playlist_open or info_open or help_rows or name == "osd-dimensions" then render() end
    end)
end

mp.add_key_binding(nil, "flash-timeline", show_bar)
mp.add_key_binding(nil, "flash-pause-indicator", show_pause)
mp.add_key_binding(nil, "flash-volume", show_volume)
mp.add_key_binding(nil, "flash-speed", function()
    mp.add_timeout(0.05, function() say(string.format("Speed %gx", mp.get_property_number("speed", 1))) show_bar() render() end)
end)
mp.add_key_binding(nil, "playlist", open_playlist)
mp.add_key_binding(nil, "help", toggle_help)
mp.add_key_binding(nil, "info", function()
    info_open = not info_open
    render()
end)
mp.add_key_binding(nil, "next", function() mp.commandv("playlist-next") end)
mp.add_key_binding(nil, "prev", function() mp.commandv("playlist-prev") end)
-- the same key closes it again
local function toggle_menu(name)
    if menu == name then return close_menu() end
    menu_at = nil
    open_menu(name)
end
mp.add_key_binding(nil, "subtitles", function() toggle_menu("sub") end)
mp.add_key_binding(nil, "audio", function() toggle_menu("audio") end)
mp.add_key_binding(nil, "menu", function()
    if menu then return close_menu() end
    menu_at = { x = mouse.x, y = mouse.y }
    open_menu("main")
end)

-- A watched video starts paused: play it, skip it or pick another one
mp.register_event("start-file", function()
    if timers.offer then timers.offer:kill() end
    -- the pause was for the last video, not for this one
    if offer and offer.held then mp.set_property_bool("pause", false) end
    offer = nil
end)
mp.register_event("file-loaded", function()
    history = read_history()
    if history[full_path(mp.get_property("path", ""))] ~= 1 then return end
    offer = { held = true, next = next_unwatched() }
    mp.set_property_bool("pause", true)
    render()
end)
-- the button leaves a while after play is pressed
mp.observe_property("pause", "bool", function(_, paused)
    if paused or not offer or not offer.held or mp.get_property_bool("pause") then return end
    offer.held = false
    after("offer", o.watched_offer_seconds, function() offer = nil end)
end)

local soon_checked
mp.observe_property("playtime-remaining", "number", function(_, left)
    local second = left and math.floor(left)
    if second == soon_checked then return end
    soon_checked = second
    local index
    if left and left <= o.up_next_preview_seconds then
        index = next_unwatched()
    end
    -- every second while it shows, for the countdown
    if index or soon then
        soon = index
        render()
    end
end)
mp.register_event("start-file", function() soon, soon_checked = nil, nil end)

mp.observe_property("eof-reached", "bool", function(_, ended)
    if not ended then return end
    local index = next_unwatched()
    -- not while you are picking from the playlist
    if index and autoplay and not playlist_open then return mp.set_property_number("playlist-pos-1", index) end
    soon = index -- the notice stays on the stopped video, to click
    render()
end)

-- keep-open paused at the end; the video that follows should not start paused
mp.add_hook("on_unload", 60, function()
    if mp.get_property_bool("eof-reached") then mp.set_property_bool("pause", false) end
end)

-- slang prefers English; a French video gets its French subtitles instead
mp.register_event("file-loaded", function()
    local function french(lang) return lang == "fr" or lang == "fre" or lang == "fra" end
    if not french(mp.get_property("current-tracks/audio/lang")) then return end
    for _, track in ipairs(tracks("sub")) do
        if french(track.lang) then return mp.set_property_number("sid", track.id) end
    end
end)

-- yt-dlp marks SponsorBlock segments as chapters; each one is skipped once, so seeking back plays it
local skipped = {}
mp.register_event("start-file", function() skipped = {} end)
mp.observe_property("chapter", "number", function(_, index)
    local chapters = mp.get_property_native("chapter-list", {})
    local chapter = index and chapters[index + 1]
    local kinds = chapter and (chapter.title or ""):match("^%[SponsorBlock%]: (.*)")
    if not kinds or skipped[index] or dragging then return end
    for kind in o.skip_segments:gmatch("[^,]+") do
        if kinds:find(kind, 1, true) then
            skipped[index] = true
            local next_chapter = chapters[index + 2]
            mp.commandv("seek", next_chapter and next_chapter.time or mp.get_property_number("duration", 0), "absolute+exact")
            say("Skipped " .. kind:lower())
            render()
            return
        end
    end
end)

mp.register_script_message("skip", function(size, direction)
    local step = o["skip_" .. size] * tonumber(direction)
    local now = mp.get_time()
    if now - last_skip > o.skip_total_seconds then total = 0 end
    last_skip, total = now, total + step
    skip_label = string.format("%+d", total)
    after("skip", o.skip_total_seconds, function() skip_label = nil end)
    mp.commandv("seek", step)
    render()
end)

mp.register_script_message("volume", function(direction)
    mp.commandv("add", "volume", o.volume_step * tonumber(direction))
end)

mp.register_script_message("speed", function(direction)
    mp.commandv("add", "speed", o.speed_step * tonumber(direction))
end)
