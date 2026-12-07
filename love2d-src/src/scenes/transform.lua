-- Magical Girl Transformation Sequence: Romi x Partner Teenieping -> Princess Form!
local UI = require("src.ui")
local State = require("src.state")
local Chars = require("src.data.characters")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local partner = nil
local phase = "ready" -- "ready" -> "swirl" -> "reveal"
local timer = 0
local flashAlpha = 0

local compactBtn = { x = 422, y = 480, w = 180, h = 180, r = 90 }
local doneBtn    = { x = 362, y = 638, w = 300, h = 62, r = 20 }

function M.enter(params)
    local pid = (params and params.partnerId) or State.data.partnerId
    partner = Chars.getById(pid)
    phase = "ready"
    timer = 0
    flashAlpha = 0
end

function M.update(dt)
    timer = timer + dt
    if phase == "swirl" then
        if math.random() < 0.65 then
            Effects.spawnSparkle(512 + (math.random() - 0.5) * 260, 380 + (math.random() - 0.5) * 260, partner.main)
        end
        if timer >= 1.85 then
            phase = "reveal"
            timer = 0
            flashAlpha = 1.0
            State.setTransformed(partner.id, true)
            Audio.play("success")
            Audio.playVoice("tr_" .. partner.princess.id)
            Effects.burst(512, 340, 75, "confetti")
            Effects.burst(512, 340, 30, "heart")
        end
    elseif phase == "reveal" then
        flashAlpha = math.max(0, flashAlpha - dt * 1.6)
    end
end

function M.draw(t)
    local lg = love.graphics
    local princess = partner.princess

    -- Magical tinted backdrop
    local c = princess.auraColor or UI.COLORS.pink
    lg.setColor(c[1], c[2], c[3], 0.18)
    lg.rectangle("fill", 0, 0, UI.W, UI.H)

    if phase == "ready" then
        Effects.drawMagicCircle(512, 340, 175, t, partner.main)
        DrawChars.drawRomi(Chars.ROMI_BASE, 320, 320, 260, t)
        DrawChars.drawTeenieping(partner, 704, 330, 165, t, false)

        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.ink)
        lg.printf("로미 × " .. partner.name .. " 변신 준비!", 60, 108, 904, "center")

        -- Glowing Heart Compact Tap Target
        local pulse = 1 + math.sin(t * 6) * 0.05
        lg.push()
        lg.translate(512, 570)
        lg.scale(pulse, pulse)
        lg.setColor(partner.main[1], partner.main[2], partner.main[3], 0.25)
        lg.circle("fill", 0, 0, 96)
        lg.setColor(partner.main)
        lg.circle("fill", 0, 0, 74)
        lg.setColor(1, 1, 1)
        lg.setLineWidth(5)
        lg.circle("line", 0, 0, 74)
        lg.setLineWidth(1)
        UI.drawHeart(0, -4, 34, { 1, 1, 1 })
        lg.pop()

        lg.setFont(UI.fonts.lg)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf("하트 팩트를 톡 눌러 변신해요!", 60, 676, 904, "center")

    elseif phase == "swirl" then
        local prog = math.min(1, timer / 1.85)
        Effects.drawMagicCircle(512, 384, 140 + prog * 170, t * 4.5, princess.dressMain)

        -- Converging orbit of Romi and Partner Teenieping!
        local dist = (1 - prog) * 210
        local ang = prog * math.pi * 4
        DrawChars.drawRomi(Chars.ROMI_BASE, 512 + math.cos(ang) * dist, 384 + math.sin(ang) * dist * 0.5, 240 * (1 - prog * 0.25), t)
        DrawChars.drawTeenieping(partner, 512 - math.cos(ang) * dist, 384 - math.sin(ang) * dist * 0.5, 150 * (1 - prog * 0.2), t, false)

        -- Rising radiant light pillar
        lg.setColor(1, 1, 1, prog * 0.65)
        lg.rectangle("fill", 512 - 120 * prog, 0, 240 * prog, UI.H)

        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf("하트 윙! 프린세스 변신~!!", 60, 112, 904, "center")

    elseif phase == "reveal" then
        Effects.drawMagicCircle(512, 340, 220, t * 0.8, princess.dressMain)
        DrawChars.drawRomi(princess, 468, 345, 330, t)
        DrawChars.drawTeenieping(partner, 668, 405, 145, t, false)

        lg.setFont(UI.fonts.xl)
        lg.setColor(princess.dressMain)
        lg.printf("✨ " .. princess.princessName .. " ✨", 60, 98, 904, "center")

        lg.setFont(UI.fonts.md)
        lg.setColor(UI.COLORS.ink)
        lg.printf("\"" .. princess.catchphrase .. "\"", 80, 148, 864, "center")

        -- Skill Unlock Banner
        UI.drawCard(172, 534, 680, 86, 20, UI.COLORS.white, princess.dressMain, 3)
        lg.setFont(UI.fonts.md)
        lg.setColor(princess.dressMain)
        lg.printf("★ 변신 마법 발동: " .. princess.skillName, 192, 546, 640, "center")
        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.inkSoft)
        lg.printf(princess.skillDesc, 192, 580, 640, "center")

        UI.drawButton(doneBtn, "💖 이 모습으로 한글 놀이 하기!", princess.dressMain, UI.COLORS.white, UI.fonts.md)
    end

    if flashAlpha > 0 then
        lg.setColor(1, 1, 1, flashAlpha)
        lg.rectangle("fill", 0, 0, UI.W, UI.H)
    end
end

function M.pointerpressed(x, y, switchScene)
    if phase == "ready" then
        if UI.hit(x, y, compactBtn) or (x >= 200 and x <= 824 and y >= 150 and y <= 700) then
            phase = "swirl"
            timer = 0
            Audio.play("transform")
            Audio.playVoice("romi_transform_start")
            Effects.burst(512, 384, 45, "star")
        end
    elseif phase == "reveal" then
        if UI.hit(x, y, doneBtn) then
            Audio.play("pop")
            switchScene("home")
        end
    end
end

return M
