-- LÖVE2D 11.x Configuration for "캐치! 한글핑 (Catch! Hangulping)"
-- Optimized for iPad (4:3 landscape) and Desktop screens

function love.conf(t)
    t.identity = "catch_hangulping"
    t.version = "11.4"
    t.console = false

    t.window.title = "캐치! 한글핑 — 로미와 티니핑 한글 놀이"
    t.window.width = 1024
    t.window.height = 768
    t.window.resizable = true
    t.window.minwidth = 640
    t.window.minheight = 480
    t.window.highdpi = true
    t.window.vsync = 1

    t.modules.audio = true
    t.modules.data = true
    t.modules.event = true
    t.modules.font = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.sound = true
    t.modules.system = true
    t.modules.timer = true
    t.modules.touch = true
    t.modules.window = true

    -- Unused modules disabled for faster startup on mobile/iPad
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.thread = false
    t.modules.video = false
end
