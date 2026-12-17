-- Window rules.
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
--
-- Order matters: rules are processed top to bottom and the LAST match wins.
-- The order here is the same as in the pre-Lua hyprland.conf.

local vars = require("config.vars")

-- Keep the cursor inside Total War: THREE KINGDOMS while it is focused.
hl.window_rule({
    name = "confine-pointer-three-kingdoms",
    match = { class = "^(ThreeKingdoms)$" },
    confine_pointer = true,
})

-- Keep the cursor inside ROMANCE OF THE THREE KINGDOMS XIV (Proton, app 872410),
-- but only while it is fullscreen: the bundled tools (S14FaceTool etc.) share the
-- same class, and a confined windowed game can't be moved or resized.
hl.window_rule({
    name = "confine-pointer-rtk14",
    match = { class = "^(steam_app_872410)$", fullscreen = true },
    confine_pointer = true,
})

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Spotify & Steam always open in special workspace (use regex anchors for exact match)
hl.window_rule({
    name = "music-player-to-fun",
    match = { class = "^(" .. vars.musicPlayerClass .. ")$" },
    workspace = "special:fun silent",
})
hl.window_rule({
    name = "steam-to-fun",
    match = { class = "^(steam)$" },
    workspace = "special:fun silent",
})

-- Wine shows the tray icons of Windows apps in its own small window because
-- Hyprland has no XEmbed tray. Move that window to a special workspace that is never opened.
hl.window_rule({
    name = "hide-wine-tray",
    match = { class = "^(explorer\\.exe)$", title = "^$", xwayland = true },
    workspace = "special:wine-tray silent",
})

-- Steam Big Picture goes to the streaming workspace instead. This has to come
-- after steam-to-fun: Big Picture matches both rules and the last match wins.
hl.window_rule({
    name = "steam-big-picture-to-streaming-workspace",
    match = { class = "^(steam)$", title = "^(Steam Big Picture Mode)$" },
    workspace = vars.streamingWorkspace,
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- No border when only one window in workspace
hl.window_rule({
    name = "no-gaps-wtv1",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding = 0,
})
hl.window_rule({
    name = "no-gaps-f1",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding = 0,
})

-- --- Waydroid & Line ---
hl.window_rule({
    name = "waydroid",
    match = { class = "^(Waydroid.*|waydroid.*)$" },
    float = true,
    size = { 600, 1200 },
    center = true,
})
hl.window_rule({
    name = "waydroid-line-to-chat",
    match = { class = "^(waydroid.jp.naver.line.android)$" },
    workspace = "special:chat silent",
})

-- clipboard
hl.window_rule({
    name = "clipse",
    match = { class = "clipse" },
    float = true,
    size = { 900, 650 },
    center = true,
})

-- screenshot editor
hl.window_rule({
    name = "satty",
    match = { class = "^(com.gabm.satty)$" },
    float = true,
    center = true,
})

-- translation window (Dialect); width stays above the 680px compact-layout breakpoint
hl.window_rule({
    name = "dialect",
    match = { class = "^(app.drey.Dialect)$" },
    float = true,
    size = { 700, 350 },
    center = true,
})

-- fcitx5 candidate popup for XWayland apps (Steam etc.) maps as a managed float.
-- Each time fcitx moves/resizes it, Hyprland re-homes it to the monitor's regular
-- workspace, so an app in a special workspace (Steam lives in special:fun) covers it
-- after the first key. Pinned windows stay drawn on top. A window rule `pin = true`
-- did not apply to it, hence the hook; every re-map is a new window, so pin on open.
hl.on("window.open", function(w)
    if w.xwayland and w.class:find("^fcitx") and not w.pinned then
        hl.dispatch(hl.dsp.window.pin({ window = "address:" .. w.address }))
    end
end)
