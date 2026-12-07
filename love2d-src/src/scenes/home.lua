-- Home Scene: Romi + Partner Teenieping Showcase, Transformation & 3-Stage Curriculum
local UI = require("src.ui")
local State = require("src.state")
local Chars = require("src.data.characters")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local buttons = {}

local function buildButtons()
    buttons = {
        dungeon   = { x = 350, y = 266, w = 210, h = 54, r = 18 },
        transform = { x = 572, y = 266, w = 200, h = 54, r = 18 },
        catchNow  = { x = 784, y = 266, w = 184, h = 54, r = 18 },

        -- Stage 1
        s1_puzzle = { x = 46,  y = 556, w = 132, h = 62, r = 16 },
        s1_trace  = { x = 188, y = 556, w = 132, h = 62, r = 16 },

        -- Stage 2
        s2_puzzle = { x = 364, y = 556, w = 132, h = 62, r = 16 },
        s2_trace  = { x = 506, y = 556, w = 132, h = 62, r = 16 },
        s2_lab    = { x = 364, y = 628, w = 274, h = 48, r = 14 },

        -- Stage 3
        s3_puzzle = { x = 682, y = 556, w = 132, h = 62, r = 16 },
        s3_trace  = { x = 824, y = 556, w = 132, h = 62, r = 16 }
    }
end

function M.enter()
    buildButtons()
end

function M.update(dt) end

function M.draw(t)
    local lg = love.graphics
    local form = State.getCurrentRomiForm()
    local partner = State.getPartner()
    local nextLocked = State.getNextLocked()

    -- Hero Showcase Card
    UI.drawCard(32, 92, 960, 250, 28, UI.COLORS.white, UI.COLORS.pinkBorder, 3)

    -- Left: Romi (Base or Princess!) + Partner Teenieping
    DrawChars.drawRomi(form, 148, 214, 220, t)
    DrawChars.drawTeenieping(partner, 266, 246, 114, t, false)

    -- Right: Hero Info & Active Princess Skill
    lg.setFont(UI.fonts.xs)
    local badgeColor = State.data.transformed and form.dressMain or UI.COLORS.pink
    UI.drawCard(350, 112, 240, 30, 15, { badgeColor[1], badgeColor[2], badgeColor[3], 0.16 })
    lg.setColor(badgeColor)
    lg.printf(State.data.transformed and ("★ 변신 중: " .. form.title) or "♥ 파트너: " .. partner.name, 350, 118, 240, "center")

    lg.setFont(UI.fonts.xl)
    lg.setColor(UI.COLORS.ink)
    lg.print(form.princessName .. " & " .. partner.name, 350, 148)

    lg.setFont(UI.fonts.sm)
    lg.setColor(UI.COLORS.inkSoft)
    lg.printf("[" .. form.skillName .. "] " .. form.skillDesc, 350, 198, 610, "left")

    -- Action buttons inside Hero
    UI.drawButton(buttons.dungeon, "🏰 마법 던전 모험!", UI.COLORS.lavender, UI.COLORS.white, UI.fonts.sm)
    local transLabel = State.data.transformed and "✨ 변신 바꾸기" or "✨ 프린세스 변신!"
    UI.drawButton(buttons.transform, transLabel, UI.COLORS.pink, UI.COLORS.white, UI.fonts.sm)

    if nextLocked and State.data.catchGauge >= 3 then
        UI.drawButton(buttons.catchNow, "🎁 지금 캐치!", UI.COLORS.yellow, UI.COLORS.ink, UI.fonts.sm)
    else
        -- Show compact gauge bar where catchNow sits
        UI.drawCard(788, 266, 180, 54, 16, UI.COLORS.yellowSoft, UI.COLORS.yellow, 2)
        lg.setFont(UI.fonts.xs)
        lg.setColor(0.55, 0.34, 0.0)
        if nextLocked then
            lg.printf("캐치 게이지 " .. State.data.catchGauge .. "/3", 788, 274, 180, "center")
            lg.setColor(1, 1, 1)
            lg.rectangle("fill", 804, 298, 148, 12, 6, 6)
            lg.setColor(UI.COLORS.pink)
            lg.rectangle("fill", 804, 298, 148 * (State.data.catchGauge / 3), 12, 6, 6)
        else
            lg.printf("★ 모든 티니핑\n캐치 완료!", 788, 276, 180, "center")
        end
    end

    -- 3 Stage Cards
    local stages = {
        {
            x = 32, num = "1단계 · 기초", title = "자음 · 모음",
            desc = "ㄱ~ㅎ, ㅏ~ㅣ 모양을 익히고 손가락으로 따라 써요.",
            border = UI.COLORS.pinkBorder, tint = { 1.0, 0.96, 0.98 },
            tp = Chars.getById("hachu")
        },
        {
            x = 350, num = "2단계 · 조합", title = "글자 조합 마법",
            desc = "자음과 모음 카드를 합쳐 '가, 나, 로, 미'를 만들어요.",
            border = { 0.72, 0.88, 1.0 }, tint = { 0.95, 0.98, 1.0 },
            tp = Chars.getById("aja")
        },
        {
            x = 668, num = "3단계 · 낱말", title = "낱말 읽기 & 쓰기",
            desc = "힌트를 보고 '로미, 하츄핑, 사과' 낱말을 완성해요.",
            border = { 0.82, 0.76, 1.0 }, tint = { 0.97, 0.95, 1.0 },
            tp = Chars.getById("lala")
        }
    }

    for _, st in ipairs(stages) do
        UI.drawCard(st.x, 366, 304, 336, 26, st.tint, st.border, 3)
        lg.setFont(UI.fonts.xs)
        lg.setColor(UI.COLORS.pinkDark)
        lg.print(st.num, st.x + 20, 384)
        lg.setFont(UI.fonts.lg)
        lg.setColor(UI.COLORS.ink)
        lg.print(st.title, st.x + 20, 410)
        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.inkSoft)
        lg.printf(st.desc, st.x + 20, 452, 180, "left")

        DrawChars.drawTeenieping(st.tp, st.x + 244, 446, 98, t, false)
    end

    UI.drawButton(buttons.s1_puzzle, "🧩 소리 퍼즐", UI.COLORS.pink, UI.COLORS.white, UI.fonts.sm)
    UI.drawButton(buttons.s1_trace,  "✏️ 따라 쓰기", UI.COLORS.sky,  UI.COLORS.white, UI.fonts.sm)

    UI.drawButton(buttons.s2_puzzle, "✨ 조합 퍼즐", UI.COLORS.pink, UI.COLORS.white, UI.fonts.sm)
    UI.drawButton(buttons.s2_trace,  "✏️ 따라 쓰기", UI.COLORS.sky,  UI.COLORS.white, UI.fonts.sm)
    UI.drawButton(buttons.s2_lab,    "🧪 자유 글자 마법실", UI.COLORS.yellow, UI.COLORS.ink, UI.fonts.sm)

    UI.drawButton(buttons.s3_puzzle, "🍓 낱말 퍼즐", UI.COLORS.lavender, UI.COLORS.white, UI.fonts.sm)
    UI.drawButton(buttons.s3_trace,  "🌈 낱말 쓰기", UI.COLORS.mint,     UI.COLORS.white, UI.fonts.sm)
end

function M.pointerpressed(x, y, switchScene)
    if UI.hit(x, y, buttons.dungeon) then
        Audio.play("sparkle")
        switchScene("dungeon")
    elseif UI.hit(x, y, buttons.transform) then
        Audio.play("sparkle")
        if State.data.transformed then
            switchScene("dex")
        else
            switchScene("transform", { partnerId = State.data.partnerId })
        end
    elseif UI.hit(x, y, buttons.catchNow) and State.getNextLocked() and State.data.catchGauge >= 3 then
        Audio.play("charge")
        switchScene("catch")
    elseif UI.hit(x, y, buttons.s1_puzzle) then
        Audio.play("pop")
        switchScene("puzzle", { stage = 1 })
    elseif UI.hit(x, y, buttons.s1_trace) then
        Audio.play("pop")
        switchScene("trace", { stage = 1 })
    elseif UI.hit(x, y, buttons.s2_puzzle) then
        Audio.play("pop")
        switchScene("puzzle", { stage = 2 })
    elseif UI.hit(x, y, buttons.s2_trace) then
        Audio.play("pop")
        switchScene("trace", { stage = 2 })
    elseif UI.hit(x, y, buttons.s2_lab) then
        Audio.play("sparkle")
        switchScene("puzzle", { stage = "lab" })
    elseif UI.hit(x, y, buttons.s3_puzzle) then
        Audio.play("pop")
        switchScene("puzzle", { stage = 3 })
    elseif UI.hit(x, y, buttons.s3_trace) then
        Audio.play("pop")
        switchScene("trace", { stage = 3 })
    elseif x >= 60 and x <= 210 and y >= 110 and y <= 320 then
        -- Tapping Romi plays Romi greeting or Princess catchphrase!
        Audio.play("sparkle")
        Effects.burst(x, y, 24, "heart")
        if State.data.transformed then
            Audio.playVoice("tr_" .. State.getCurrentRomiForm().id)
        else
            Audio.playVoice("romi_hello")
        end
    elseif x > 210 and x <= 340 and y >= 150 and y <= 320 then
        -- Tapping Partner Teenieping plays their unique character voice!
        Audio.play("sparkle")
        Effects.burst(x, y, 24, "star")
        Audio.playVoice("tp_" .. State.getPartner().id)
    end
end

return M
