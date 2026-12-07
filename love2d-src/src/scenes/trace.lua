-- Interactive Hangul Tracing Scene (LÖVE2D Canvas + Touch/Mouse + Rainbow Pen + Forgiving Coverage Check)
local UI = require("src.ui")
local State = require("src.state")
local Hangul = require("src.data.hangul")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local stage = 1
local items = {}
local curIdx = 1
local msgText = ""

local CANVAS_X = 112
local CANVAS_Y = 266
local CANVAS_SIZE = 420

local strokeCanvas = nil
local maskCanvas = nil
local isDrawing = false
local lastX, lastY = nil, nil
local drawnDots = 0
local rainbowHue = 0
local hintTimer = 0
local solvedTimer = 0
local pendingCatch = false

local COLORS = {
    { id = "pink",    col = { 1.00, 0.31, 0.58 } },
    { id = "sky",     col = { 0.22, 0.64, 1.00 } },
    { id = "lav",     col = { 0.60, 0.42, 1.00 } },
    { id = "mint",    col = { 0.17, 0.77, 0.54 } },
    { id = "orange",  col = { 1.00, 0.62, 0.11 } },
    { id = "rainbow", col = "rainbow" }
}
local selectedColor = 1

local backBtn  = { x = 32,  y = 92, w = 128, h = 46, r = 15 }
local tabs = {
    { id = 1, label = "1단계 자음·모음", rect = { x = 180, y = 92, w = 186, h = 46, r = 14 } },
    { id = 2, label = "2단계 글자",      rect = { x = 376, y = 92, w = 166, h = 46, r = 14 } },
    { id = 3, label = "3단계 낱말",      rect = { x = 552, y = 92, w = 166, h = 46, r = 14 } }
}

local prevBtn  = { x = 44,  y = 436, w = 54,  h = 80, r = 16 }
local nextBtn  = { x = 546, y = 436, w = 54,  h = 80, r = 16 }
local checkBtn = { x = 640, y = 434, w = 310, h = 62, r = 18 }
local hintBtn  = { x = 640, y = 510, w = 310, h = 54, r = 16 }
local clearBtn = { x = 640, y = 576, w = 310, h = 54, r = 16 }
local nextChBtn = { x = 640, y = 642, w = 310, h = 50, r = 16 }
local colorRects = {}

local function hsvToRgb(h, s, v)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    if h < 60 then r, g, b = c, x, 0
    elseif h < 120 then r, g, b = x, c, 0
    elseif h < 180 then r, g, b = 0, c, x
    elseif h < 240 then r, g, b = 0, x, c
    elseif h < 300 then r, g, b = x, 0, c
    else r, g, b = c, 0, x end
    return { r + m, g + m, b + m }
end

local function getGlyphFont(text)
    local n = #Hangul.splitChars(text)
    if n <= 1 then return UI.fonts.trace1
    elseif n == 2 then return UI.fonts.trace2
    else return UI.fonts.trace3 end
end

local function loadChar(idx)
    curIdx = idx
    if curIdx < 1 then curIdx = #items end
    if curIdx > #items then curIdx = 1 end
    local ch = items[curIdx]
    drawnDots = 0
    hintTimer = 0
    solvedTimer = 0
    pendingCatch = false

    love.graphics.setCanvas(strokeCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setCanvas(maskCanvas)
    love.graphics.clear(0, 0, 0, 0)
    local font = getGlyphFont(ch)
    love.graphics.setFont(font)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf(ch, 0, (CANVAS_SIZE - font:getHeight()) / 2, CANVAS_SIZE, "center")
    love.graphics.setCanvas()

    local name = Hangul.JAMO_NAMES[ch] or ch
    msgText = "‘" .. ch .. "’ (" .. name .. ") 글자를 손가락으로 예쁘게 따라 써 보자!"
end

local function loadStage(st)
    stage = st
    items = {}
    if stage == 1 then
        items = Hangul.STAGE1_CHARS
    elseif stage == 2 then
        for _, m in ipairs(Hangul.STAGE2_MISSIONS) do table.insert(items, m.target) end
    else
        for _, w in ipairs(Hangul.STAGE3_WORDS) do table.insert(items, w.word) end
    end
    loadChar(1)
end

function M.enter(params)
    if not strokeCanvas then
        strokeCanvas = love.graphics.newCanvas(CANVAS_SIZE, CANVAS_SIZE)
        maskCanvas = love.graphics.newCanvas(CANVAS_SIZE, CANVAS_SIZE)
    end
    colorRects = {}
    for i = 1, #COLORS do
        colorRects[i] = { x = 644 + (i - 1) * 51, y = 354, w = 42, h = 42, r = 21 }
    end

    -- Princess Sunshine skill auto-equips the Rainbow Sunshine Pen!
    local form = State.getCurrentRomiForm()
    if form.skillId == "rainbow_pen" then
        selectedColor = 6
    end

    loadStage((params and params.stage) or 1)
end

function M.update(dt, switchScene)
    if hintTimer > 0 then
        hintTimer = math.max(0, hintTimer - dt)
    end
    if solvedTimer > 0 then
        solvedTimer = solvedTimer - dt
        if solvedTimer <= 0 then
            if pendingCatch then
                switchScene("catch")
            else
                loadChar(curIdx + 1)
            end
        end
    end
end

local function drawDot(lx, ly)
    local c = COLORS[selectedColor].col
    if c == "rainbow" then
        rainbowHue = (rainbowHue + 6) % 360
        c = hsvToRgb(rainbowHue, 0.88, 0.96)
    end
    love.graphics.setCanvas(strokeCanvas)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    if lastX and lastY then
        love.graphics.setLineWidth(26)
        love.graphics.line(lastX, lastY, lx, ly)
        love.graphics.setLineWidth(1)
    end
    love.graphics.circle("fill", lx, ly, 13)
    love.graphics.setCanvas()

    if math.random() < 0.45 then
        Effects.spawnSparkle(CANVAS_X + lx, CANVAS_Y + ly, c)
    end
    lastX, lastY = lx, ly
    drawnDots = drawnDots + 1
end

local function evaluateCoverage()
    local maskImg = maskCanvas:newImageData()
    local userImg = strokeCanvas:newImageData()
    local targetPx, coveredPx = 0, 0
    for y = 0, CANVAS_SIZE - 1, 5 do
        for x = 0, CANVAS_SIZE - 1, 5 do
            local _, _, _, ma = maskImg:getPixel(x, y)
            if ma > 0.3 then
                targetPx = targetPx + 1
                local _, _, _, ua = userImg:getPixel(x, y)
                if ua > 0.15 then coveredPx = coveredPx + 1 end
            end
        end
    end
    maskImg:release()
    userImg:release()
    if targetPx == 0 then return 0 end
    return coveredPx / targetPx
end

function M.draw(t)
    local lg = love.graphics
    local form = State.getCurrentRomiForm()
    local partner = State.getPartner()
    local ch = items[curIdx] or "가"

    UI.drawButton(backBtn, "← 홈으로", UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)
    for _, tb in ipairs(tabs) do
        local active = (tb.id == stage)
        UI.drawButton(tb.rect, tb.label, active and UI.COLORS.sky or UI.COLORS.white, active and UI.COLORS.white or UI.COLORS.inkSoft, UI.fonts.xs, active and nil or UI.COLORS.pinkBorder)
    end

    UI.drawCard(32, 152, 960, 566, 28, UI.COLORS.white, UI.COLORS.pinkBorder, 3)

    -- Coach Bar
    UI.drawCard(52, 164, 920, 86, 20, UI.COLORS.skySoft, { 0.72, 0.88, 1.0 }, 2)
    DrawChars.drawRomi(form, 104, 206, 88, t)
    DrawChars.drawTeenieping(partner, 160, 218, 56, t, false)
    lg.setFont(UI.fonts.xs)
    lg.setColor(form.dressMain)
    lg.print(form.princessName .. " · " .. curIdx .. " / " .. #items .. (State.data.tracedDone[ch] and "  ★ 완료!" or ""), 200, 176)
    lg.setFont(UI.fonts.md)
    lg.setColor(UI.COLORS.ink)
    lg.printf(msgText, 200, 202, 750, "left")

    -- Prev / Next arrows around canvas
    UI.drawButton(prevBtn, "◀", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.lg)
    UI.drawButton(nextBtn, "▶", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.lg)

    -- Tracing Canvas Frame
    UI.drawCard(CANVAS_X - 8, CANVAS_Y - 8, CANVAS_SIZE + 16, CANVAS_SIZE + 16, 28, UI.COLORS.white, UI.COLORS.pinkBorder, 4)

    -- Subtle cross guide lines
    lg.setColor(1.0, 0.86, 0.92, 0.9)
    lg.setLineWidth(2)
    lg.line(CANVAS_X + CANVAS_SIZE / 2, CANVAS_Y + 12, CANVAS_X + CANVAS_SIZE / 2, CANVAS_Y + CANVAS_SIZE - 12)
    lg.line(CANVAS_X + 12, CANVAS_Y + CANVAS_SIZE / 2, CANVAS_X + CANVAS_SIZE - 12, CANVAS_Y + CANVAS_SIZE / 2)
    lg.setLineWidth(1)

    -- Ghost Guide Character (glows brightly when Sparkle Hint is active!)
    local font = getGlyphFont(ch)
    lg.setFont(font)
    if hintTimer > 0 then
        local pulse = 0.55 + math.sin(t * 14) * 0.25
        lg.setColor(1.0, 0.74, 0.20, pulse)
    else
        lg.setColor(1.0, 0.66, 0.82, 0.34)
    end
    lg.printf(ch, CANVAS_X, CANVAS_Y + (CANVAS_SIZE - font:getHeight()) / 2, CANVAS_SIZE, "center")

    -- Drawn Strokes Layer
    lg.setColor(1, 1, 1, 1)
    lg.draw(strokeCanvas, CANVAS_X, CANVAS_Y)

    -- Right Sidebar: Color Palette + Action Buttons
    UI.drawCard(630, 266, 330, 148, 22, { 0.98, 0.96, 0.99 }, UI.COLORS.pinkBorder, 2)
    lg.setFont(UI.fonts.sm)
    lg.setColor(UI.COLORS.ink)
    lg.print("🎨 마법 펜 색깔", 648, 282)
    lg.setFont(UI.fonts.xs)
    lg.setColor(UI.COLORS.inkSoft)
    lg.print("손가락이나 애플펜슬로 쓱쓱 그려요!", 648, 312)

    for i, cr in ipairs(colorRects) do
        local c = COLORS[i].col
        if c == "rainbow" then
            local rc = hsvToRgb((t * 120) % 360, 0.85, 0.98)
            lg.setColor(rc)
        else
            lg.setColor(c)
        end
        lg.circle("fill", cr.x + 21, cr.y + 21, 19)
        if i == selectedColor then
            lg.setLineWidth(4)
            lg.setColor(UI.COLORS.ink)
            lg.circle("line", cr.x + 21, cr.y + 21, 22)
            lg.setLineWidth(1)
        end
    end

    UI.drawButton(checkBtn,  "✨ 다 썼어요! (별 받기)", UI.COLORS.pink, UI.COLORS.white, UI.fonts.md)
    UI.drawButton(hintBtn,   "🌟 반짝이 힌트 보기",     UI.COLORS.yellow, UI.COLORS.ink, UI.fonts.sm)
    UI.drawButton(clearBtn,  "🧹 지우고 다시 쓰기",     UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)
    UI.drawButton(nextChBtn, "➡️ 다음 글자로 넘어가기", UI.COLORS.mint, UI.COLORS.white, UI.fonts.sm)
end

function M.pointerpressed(x, y, switchScene)
    if UI.hit(x, y, backBtn) then
        Audio.play("pop")
        switchScene("home")
        return
    end
    for _, tb in ipairs(tabs) do
        if UI.hit(x, y, tb.rect) then
            Audio.play("pop")
            loadStage(tb.id)
            return
        end
    end

    if UI.hit(x, y, prevBtn) then Audio.play("pop"); loadChar(curIdx - 1); return end
    if UI.hit(x, y, nextBtn) or UI.hit(x, y, nextChBtn) then Audio.play("pop"); loadChar(curIdx + 1); return end

    for i, cr in ipairs(colorRects) do
        if UI.hit(x, y, cr) then
            selectedColor = i
            Audio.play("pop")
            return
        end
    end

    if UI.hit(x, y, clearBtn) then
        Audio.play("pop")
        love.graphics.setCanvas(strokeCanvas)
        love.graphics.clear(0, 0, 0, 0)
        love.graphics.setCanvas()
        drawnDots = 0
        return
    end

    if UI.hit(x, y, hintBtn) then
        Audio.play("sparkle")
        local form = State.getCurrentRomiForm()
        hintTimer = (form.skillId == "trace_bloom") and 3.5 or 2.0
        Effects.burst(CANVAS_X + CANVAS_SIZE / 2, CANVAS_Y + CANVAS_SIZE / 2, 24, "star")
        return
    end

    if UI.hit(x, y, checkBtn) and solvedTimer <= 0 then
        local cov = evaluateCoverage()
        if drawnDots < 6 or cov < 0.22 then
            Audio.play("soft")
            Audio.playVoice("romi_trace_more")
            msgText = "연한 분홍 글자 위를 조금만 더 따라 써 볼까?"
            return
        end
        local ch = items[curIdx]
        State.markTraced(ch)
        local bonus, trigCatch = State.awardStar()
        pendingCatch = trigCatch
        Audio.play("success")
        Audio.playVoice("romi_good")
        Effects.burst(CANVAS_X + CANVAS_SIZE / 2, CANVAS_Y + CANVAS_SIZE / 2, 65, "confetti")
        msgText = "우와! ‘" .. ch .. "’ 정말 예쁘게 썼어! 별 +" .. bonus .. " ⭐"
        solvedTimer = 1.6
        return
    end

    -- Start drawing inside canvas
    if x >= CANVAS_X and x <= CANVAS_X + CANVAS_SIZE and y >= CANVAS_Y and y <= CANVAS_Y + CANVAS_SIZE then
        isDrawing = true
        lastX, lastY = nil, nil
        drawDot(x - CANVAS_X, y - CANVAS_Y)
    end
end

function M.pointermoved(x, y)
    if not isDrawing then return end
    if x >= CANVAS_X and x <= CANVAS_X + CANVAS_SIZE and y >= CANVAS_Y and y <= CANVAS_Y + CANVAS_SIZE then
        drawDot(x - CANVAS_X, y - CANVAS_Y)
    end
end

function M.pointerreleased()
    isDrawing = false
    lastX, lastY = nil, nil
end

return M
