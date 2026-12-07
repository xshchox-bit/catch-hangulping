-- Teenieping Collection Book & Romi Princess Dress-Up Room
local UI = require("src.ui")
local State = require("src.state")
local Chars = require("src.data.characters")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local selectedId = "hachu"
local cardRects = {}
local backBtn      = { x = 32,  y = 92,  w = 136, h = 48, r = 16 }
local transformBtn = { x = 664, y = 594, w = 310, h = 58, r = 18 }
local baseBtn      = { x = 664, y = 662, w = 310, h = 46, r = 14 }

function M.enter()
    selectedId = State.data.partnerId or "hachu"
    cardRects = {}
    for i = 1, #Chars.TEENIEPINGS do
        local col = (i - 1) % 3
        local row = math.floor((i - 1) / 3)
        cardRects[i] = {
            x = 32 + col * 198,
            y = 158 + row * 276,
            w = 184,
            h = 258,
            r = 22
        }
    end
end

function M.update(dt) end

function M.draw(t)
    local lg = love.graphics

    UI.drawButton(backBtn, "← 홈으로", UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)

    lg.setFont(UI.fonts.lg)
    lg.setColor(UI.COLORS.pinkDark)
    lg.print("💖 티니핑 도감 & 프린세스 변신실 (" .. #State.data.unlocked .. "/" .. #Chars.TEENIEPINGS .. ")", 186, 100)

    -- Left: 6 Teenieping Cards (3x2 grid)
    for i, tp in ipairs(Chars.TEENIEPINGS) do
        local rect = cardRects[i]
        local unlocked = State.hasUnlocked(tp.id)
        local isSel = (selectedId == tp.id)
        local border = isSel and tp.main or (unlocked and UI.COLORS.pinkBorder or { 0.86, 0.82, 0.90 })
        UI.drawCard(rect.x, rect.y, rect.w, rect.h, rect.r, UI.COLORS.white, border, isSel and 4 or 2)

        DrawChars.drawTeenieping(tp, rect.x + rect.w / 2, rect.y + 104, 140, t, not unlocked)

        lg.setFont(UI.fonts.md)
        lg.setColor(unlocked and UI.COLORS.ink or UI.COLORS.inkSoft)
        lg.printf(unlocked and tp.name or "???", rect.x + 8, rect.y + 186, rect.w - 16, "center")

        lg.setFont(UI.fonts.xs)
        lg.setColor(unlocked and tp.main or UI.COLORS.inkSoft)
        lg.printf(unlocked and tp.princess.princessName or "별 3개로 캐치!", rect.x + 8, rect.y + 218, rect.w - 16, "center")
    end

    -- Right: Selected Princess Preview Panel
    local selTp = Chars.getById(selectedId)
    local unlocked = State.hasUnlocked(selTp.id)

    UI.drawCard(644, 158, 350, 566, 26, UI.COLORS.white, unlocked and selTp.princess.dressMain or UI.COLORS.pinkBorder, 3)

    if unlocked then
        local pr = selTp.princess
        lg.setFont(UI.fonts.lg)
        lg.setColor(pr.dressMain)
        lg.printf(pr.princessName, 660, 174, 318, "center")

        DrawChars.drawRomi(pr, 819, 344, 245, t)

        UI.drawCard(664, 480, 310, 98, 16, { pr.dressMain[1], pr.dressMain[2], pr.dressMain[3], 0.10 })
        lg.setFont(UI.fonts.sm)
        lg.setColor(pr.dressMain)
        lg.printf("★ " .. pr.skillName, 676, 490, 286, "center")
        lg.setFont(UI.fonts.xs)
        lg.setColor(UI.COLORS.ink)
        lg.printf(pr.skillDesc, 676, 520, 286, "center")

        UI.drawButton(transformBtn, "✨ 프린세스 변신하기!", pr.dressMain, UI.COLORS.white, UI.fonts.md)
        UI.drawButton(baseBtn, "원래 로미 모습으로 돌아가기", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.xs)
    else
        lg.setFont(UI.fonts.lg)
        lg.setColor(UI.COLORS.inkSoft)
        lg.printf("아직 만나지 못한 티니핑", 660, 200, 318, "center")
        DrawChars.drawTeenieping(selTp, 819, 360, 190, t, true)
        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.inkSoft)
        lg.printf("한글 퍼즐이나 따라 쓰기로\n별 3개를 모으면 캐치해서\n새로운 프린세스 변신을\n열 수 있어요!", 670, 490, 298, "center")
    end
end

function M.pointerpressed(x, y, switchScene)
    if UI.hit(x, y, backBtn) then
        Audio.play("pop")
        switchScene("home")
        return
    end

    for i, tp in ipairs(Chars.TEENIEPINGS) do
        if UI.hit(x, y, cardRects[i]) then
            selectedId = tp.id
            if State.hasUnlocked(tp.id) then
                Audio.play("pop")
                Audio.playVoice("tp_" .. tp.id)
            else
                Audio.play("soft")
            end
            return
        end
    end

    local selTp = Chars.getById(selectedId)
    if State.hasUnlocked(selTp.id) then
        if UI.hit(x, y, transformBtn) then
            Audio.play("sparkle")
            switchScene("transform", { partnerId = selTp.id })
        elseif UI.hit(x, y, baseBtn) then
            Audio.play("pop")
            State.setTransformed(State.data.partnerId, false)
            Effects.burst(819, 344, 24, "heart")
        end
    end
end

return M
