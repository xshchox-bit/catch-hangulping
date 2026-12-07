-- Wild Teenieping Catch Mini-Event -> Unlocks Teenieping + Instant Princess Transform!
local UI = require("src.ui")
local State = require("src.state")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local targetTp = nil
local taps = 0
local caught = false

local compactRect = { x = 422, y = 490, w = 180, h = 180, r = 90 }
local transformNowBtn = { x = 222, y = 626, w = 340, h = 66, r = 20 }
local homeBtn         = { x = 582, y = 626, w = 220, h = 66, r = 20 }

function M.enter()
    targetTp = State.getNextLocked()
    taps = 0
    caught = false
    if targetTp then
        State.consumeCatchGauge()
        Audio.play("sparkle")
        Audio.playVoice("romi_catch_appear")
    end
end

function M.update(dt) end

function M.draw(t)
    local lg = love.graphics
    if not targetTp then
        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.ink)
        lg.printf("모든 티니핑을 이미 캐치했어요!", 80, 320, 864, "center")
        UI.drawButton(homeBtn, "홈으로 돌아가기", UI.COLORS.pink, UI.COLORS.white, UI.fonts.md)
        return
    end

    if not caught then
        Effects.drawMagicCircle(512, 310, 150 + taps * 24, t * (1 + taps), targetTp.main)
        DrawChars.drawTeenieping(targetTp, 512, 310, 195, t, true)

        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf("✨ 야생 티니핑이 나타났어! ✨", 60, 102, 904, "center")

        lg.setFont(UI.fonts.md)
        lg.setColor(UI.COLORS.ink)
        lg.printf("하트 팩트를 " .. (3 - taps) .. "번 톡톡 눌러 캐치해 보자!", 60, 156, 904, "center")

        -- Tappable Heart Compact
        local pulse = 1 + math.sin(t * 7) * 0.06
        lg.push()
        lg.translate(512, 580)
        lg.scale(pulse, pulse)
        lg.setColor(UI.COLORS.pink[1], UI.COLORS.pink[2], UI.COLORS.pink[3], 0.25)
        lg.circle("fill", 0, 0, 92)
        lg.setColor(UI.COLORS.pink)
        lg.circle("fill", 0, 0, 72)
        lg.setColor(1, 1, 1)
        lg.setLineWidth(5)
        lg.circle("line", 0, 0, 72)
        lg.setLineWidth(1)
        UI.drawHeart(0, -4, 34, { 1, 1, 1 })
        lg.pop()
    else
        Effects.drawMagicCircle(512, 320, 190, t, targetTp.main)
        DrawChars.drawTeenieping(targetTp, 512, 320, 230, t, false)

        lg.setFont(UI.fonts.xl)
        lg.setColor(targetTp.main)
        lg.printf("🎉 " .. targetTp.name .. " 캐치 성공! 🎉", 60, 102, 904, "center")

        UI.drawCard(182, 480, 660, 118, 22, UI.COLORS.white, targetTp.main, 3)
        lg.setFont(UI.fonts.md)
        lg.setColor(UI.COLORS.ink)
        lg.printf(targetTp.tag .. " — \"" .. targetTp.line .. "\"", 202, 498, 620, "center")
        lg.setFont(UI.fonts.sm)
        lg.setColor(targetTp.princess.dressMain)
        lg.printf("★ 새로운 변신 해금: " .. targetTp.princess.princessName .. " (" .. targetTp.princess.skillName .. ")", 202, 550, 620, "center")

        UI.drawButton(transformNowBtn, "✨ 지금 " .. targetTp.princess.princessName .. " 변신!", targetTp.princess.dressMain, UI.COLORS.white, UI.fonts.sm)
        UI.drawButton(homeBtn, "홈으로 가기", UI.COLORS.sky, UI.COLORS.white, UI.fonts.sm)
    end
end

function M.pointerpressed(x, y, switchScene)
    if not targetTp then
        switchScene("home")
        return
    end

    if not caught then
        if UI.hit(x, y, compactRect) or (x >= 250 and x <= 774 and y >= 200 and y <= 690) then
            taps = taps + 1
            Audio.play("charge")
            Effects.burst(512, 320, 28, "heart")
            if taps >= 3 then
                caught = true
                State.unlockTeenieping(targetTp.id)
                Audio.play("success")
                Audio.playVoice("tp_" .. targetTp.id)
                Effects.burst(512, 320, 80, "confetti")
            end
        end
    else
        if UI.hit(x, y, transformNowBtn) then
            Audio.play("sparkle")
            switchScene("transform", { partnerId = targetTp.id })
        elseif UI.hit(x, y, homeBtn) then
            Audio.play("pop")
            switchScene("home")
        end
    end
end

return M
