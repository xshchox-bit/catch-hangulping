-- 캐치! 한글핑 (Catch! Hangulping) — LÖVE2D Entry Point
-- Virtual 1024x768 responsive scaling for iPad (4:3) & Desktop

local UI        = require("src.ui")
local State     = require("src.state")
local Audio     = require("src.audio")
local Effects   = require("src.effects")
local Chars     = require("src.data.characters")
local DrawChars = require("src.graphics.draw_chars")

local Scenes = {
    home      = require("src.scenes.home"),
    dungeon   = require("src.scenes.dungeon"),
    puzzle    = require("src.scenes.puzzle"),
    trace     = require("src.scenes.trace"),
    transform = require("src.scenes.transform"),
    catch     = require("src.scenes.catch"),
    dex       = require("src.scenes.dex")
}

local currentSceneName = "home"
local currentScene = Scenes.home
local globalTime = 0

-- Viewport transform for letterboxed 1024x768 scaling
local vpScale, vpOffX, vpOffY = 1, 0, 0
local activeTouchId = nil

-- Global Top Bar Buttons
local topBtns = {
    brand = { x = 32,  y = 14, w = 260, h = 56, r = 18 },
    dex   = { x = 678, y = 18, w = 152, h = 46, r = 16 },
    sound = { x = 842, y = 18, w = 150, h = 46, r = 16 }
}

local function updateViewport()
    local ww, wh = love.graphics.getDimensions()
    vpScale = math.min(ww / UI.W, wh / UI.H)
    vpOffX = (ww - UI.W * vpScale) / 2
    vpOffY = (wh - UI.H * vpScale) / 2
end

local function screenToVirtual(sx, sy)
    return (sx - vpOffX) / vpScale, (sy - vpOffY) / vpScale
end

local function switchScene(name, params)
    if Scenes[name] then
        currentSceneName = name
        currentScene = Scenes[name]
        if currentScene.enter then
            currentScene.enter(params)
        end
    end
end

function love.load()
    love.math.setRandomSeed(os.time())
    UI.initFonts()
    State.load()
    Audio.init()
    DrawChars.preloadAll(Chars)
    updateViewport()
    switchScene("home")
end

function love.resize()
    updateViewport()
end

function love.update(dt)
    dt = math.min(dt, 0.05)
    globalTime = globalTime + dt
    Effects.update(dt)
    if currentScene.update then
        currentScene.update(dt, switchScene)
    end
end

local function drawTopBar()
    local lg = love.graphics
    local form = State.getCurrentRomiForm()

    UI.drawCard(20, 10, 984, 66, 22, { 1, 1, 1, 0.94 }, UI.COLORS.pinkBorder, 2.5)

    -- Brand icon + Title
    UI.drawHeart(58, 43, 18, form.dressMain)
    lg.setFont(UI.fonts.lg)
    lg.setColor(UI.COLORS.ink)
    lg.print("캐치! 한글핑", 86, 22)
    lg.setFont(UI.fonts.xs)
    lg.setColor(form.dressMain)
    lg.print("로미 × 티니핑 한글 놀이", 88, 52)

    -- Star Counter Pill
    UI.drawCard(538, 18, 128, 46, 16, UI.COLORS.yellowSoft, UI.COLORS.yellow, 2)
    lg.setFont(UI.fonts.sm)
    lg.setColor(0.55, 0.34, 0)
    lg.printf("⭐ " .. State.data.stars, 538, 30, 128, "center")

    -- Collection Pill
    UI.drawButton(topBtns.dex, "💖 도감 " .. #State.data.unlocked .. "/" .. #Chars.TEENIEPINGS, UI.COLORS.pink, UI.COLORS.white, UI.fonts.xs)

    -- Sound Toggle Pill
    UI.drawButton(
        topBtns.sound,
        State.data.soundOn and "🔊 소리 켜짐" or "🔇 소리 꺼짐",
        State.data.soundOn and UI.COLORS.white or { 0.94, 0.92, 0.96 },
        UI.COLORS.ink,
        UI.fonts.xs,
        UI.COLORS.pinkBorder
    )
end

function love.draw()
    local lg = love.graphics
    local form = State.getCurrentRomiForm()

    lg.clear(UI.COLORS.bgCream)
    lg.push()
    lg.translate(vpOffX, vpOffY)
    lg.scale(vpScale, vpScale)

    UI.drawBackground(globalTime, form.auraColor)

    if currentScene.draw then
        currentScene.draw(globalTime)
    end

    drawTopBar()
    Effects.draw()

    lg.pop()
end

local function handlePointerPressed(vx, vy)
    if UI.hit(vx, vy, topBtns.brand) then
        Audio.play("pop")
        switchScene("home")
        return
    elseif UI.hit(vx, vy, topBtns.dex) then
        Audio.play("pop")
        switchScene("dex")
        return
    elseif UI.hit(vx, vy, topBtns.sound) then
        State.data.soundOn = not State.data.soundOn
        State.save()
        if State.data.soundOn then Audio.play("pop") end
        return
    end

    if currentScene.pointerpressed then
        currentScene.pointerpressed(vx, vy, switchScene)
    end
end

local function handlePointerMoved(vx, vy)
    if currentScene.pointermoved then
        currentScene.pointermoved(vx, vy)
    end
end

local function handlePointerReleased(vx, vy)
    if currentScene.pointerreleased then
        currentScene.pointerreleased(vx, vy)
    end
end

-- Unified Mouse & iPad Touch Input (avoiding double-firing on touch devices)
function love.mousepressed(x, y, button, istouch)
    if istouch or button ~= 1 then return end
    local vx, vy = screenToVirtual(x, y)
    handlePointerPressed(vx, vy)
end

function love.mousemoved(x, y, dx, dy, istouch)
    if istouch then return end
    local vx, vy = screenToVirtual(x, y)
    handlePointerMoved(vx, vy)
end

function love.mousereleased(x, y, button, istouch)
    if istouch or button ~= 1 then return end
    local vx, vy = screenToVirtual(x, y)
    handlePointerReleased(vx, vy)
end

function love.touchpressed(id, x, y)
    if activeTouchId ~= nil then return end
    activeTouchId = id
    local vx, vy = screenToVirtual(x, y)
    handlePointerPressed(vx, vy)
end

function love.touchmoved(id, x, y)
    if id ~= activeTouchId then return end
    local vx, vy = screenToVirtual(x, y)
    handlePointerMoved(vx, vy)
end

function love.touchreleased(id, x, y)
    if id ~= activeTouchId then return end
    activeTouchId = nil
    local vx, vy = screenToVirtual(x, y)
    handlePointerReleased(vx, vy)
end

function love.keypressed(key)
    if key == "escape" then
        if currentSceneName ~= "home" then
            switchScene("home")
        end
    elseif currentScene.keypressed then
        currentScene.keypressed(key, switchScene)
    end
end
