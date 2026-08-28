-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
 hl.on("hyprland.start", function () 
    --hl.exec_cmd("waybar")
    --hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("awww-daemon")
    --hl.exec_cmd("swayosd-server")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("quickshell")
    --hl.exec_cmd("mpvpaper -o 'loop=inf' eDP-1 ~/.images/lenovowallpaper.mp4")
    hl.exec_cmd("awww img ~/.images/lenovowallpaper.png")
    hl.dispatch(hl.dsp.focus({ workspace = "1" }))
    hl.dsp.exec_cmd("fcitx5 -d --replace") -- Keyboard language
 end)