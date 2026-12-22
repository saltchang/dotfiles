-- Processes started once per Hyprland session (the old `exec-once`).
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

local vars = require("config.vars")

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/kdeconnectd")
    hl.exec_cmd("kdeconnect-indicator")
    hl.exec_cmd("wayle panel start")
    hl.exec_cmd("ly")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("thunar --daemon")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("clipse -listen")

    -- elephant: backend service for the walker launcher (apps + calc + menus providers).
    -- Run via its systemd unit (Restart=on-failure); graphical-session.target never activates here, so start it explicitly.
    -- Import the input method variables first: apps launched from walker inherit elephant's environment,
    -- and XWayland/Wine apps (LINE) cannot reach fcitx5 without XMODIFIERS.
    hl.exec_cmd(
        "systemctl --user import-environment XMODIFIERS QT_IM_MODULE SDL_IM_MODULE; systemctl --user start elephant"
    )

    -- walker service: keeps GTK warm so opening the menu is instant instead of ~1s cold start
    hl.exec_cmd("walker --gapplication-service")

    hl.exec_cmd(vars.musicPlayer, { workspace = "special:fun silent" })
    hl.exec_cmd("env GDK_SCALE=2 ~/.local/dotfiles/bin/steam-ime", { workspace = "special:fun silent" })
    hl.exec_cmd(vars.browser, { workspace = "2 silent" })
    hl.exec_cmd(vars.terminal, { workspace = "4 silent" })
    hl.exec_cmd("~/.local/bin/openwhispr", { workspace = "1 silent" })

    -- fix monitor loading bugs
    hl.exec_cmd("sleep 2 && hyprctl reload")

    -- for streaming
    hl.exec_cmd(
        "sleep 5 && ~/.config/hypr/scripts/sunshine-display-setup.sh && systemctl --user start app-dev.lizardbyte.app.Sunshine.service"
    )

    -- for sharing screenshots to waydroid
    hl.exec_cmd("~/.config/hypr/scripts/waydroid-http-share.sh")

    -- wallpaper slideshow
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper_slideshow.sh")
end)
