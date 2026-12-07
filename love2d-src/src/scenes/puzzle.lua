-- Hangul Letter Combination Puzzle Scene (Stage 1, 2, 3 + Free Magic Lab + Princess Magic Skill!)
local UI = require("src.ui")
local State = require("src.state")
local Hangul = require("src.data.hangul")
local DrawChars = require("src.graphics.draw_chars")
local Audio = require("src.audio")
local Effects = require("src.effects")

local M = {}

local stage = 2
local question = nil
local msgText = ""
local solvedTimer = 0
local pendingCatch = false
local hintActive = false
local hiddenTiles = {}

-- Stage 2 / Lab state
local selCho = ""
local selJung = ""
local selJong = ""
-- Stage 3 state
local wordBuilt = {}

local backBtn  = { x = 32,  y = 92, w = 128, h = 46, r = 15 }
local magicBtn = { x = 758, y = 166, w = 216, h = 54, r = 18 }
local tabs = {
    { id = 1,     label = "1단계 자음·모음", rect = { x = 180, y = 92, w = 176, h = 46, r = 14 } },
    { id = 2,     label = "2단계 글자 조합", rect = { x = 366, y = 92, w = 176, h = 46, r = 14 } },
    { id = 3,     label = "3단계 낱말",      rect = { x = 552, y = 92, w = 146, h = 46, r = 14 } },
    { id = "lab", label = "🧪 자유 마법실",  rect = { x = 708, y = 92, w = 166, h = 46, r = 14 } }
}

local tileRects = {}
local slotRects = {}

local function setupQuestion()
    solvedTimer = 0
    pendingCatch = false
    hintActive = false
    hiddenTiles = {}
    selCho = ""
    selJung = ""
    selJong = ""
    wordBuilt = {}
    tileRects = {}
    slotRects = {}

    if stage == 1 then
        local target = Hangul.pickRandom(Hangul.STAGE1_CHARS)
        local isV = Hangul.isVowel(target)
        local pool = isV and Hangul.BASIC_VOWELS or Hangul.BASIC_CONSONANTS
        local others = {}
        for _, c in ipairs(pool) do if c ~= target then table.insert(others, c) end end
        others = Hangul.shuffle(others)
        local choices = { target }
        for i = 1, 5 do table.insert(choices, others[i]) end
        choices = Hangul.shuffle(choices)
        question = { type = "s1", target = target, isVowel = isV, choices = choices }
        msgText = "‘" .. (Hangul.JAMO_NAMES[target] or target) .. "’ 글자 카드를 찾아 눌러 보자!"

        for i, ch in ipairs(choices) do
            tileRects[i] = { x = 122 + (i - 1) * 134, y = 510, w = 114, h = 114, r = 24, ch = ch }
        end

    elseif stage == 2 then
        local mission = Hangul.pickRandom(Hangul.STAGE2_MISSIONS)
        local cOthers, vOthers = {}, {}
        for _, c in ipairs(Hangul.BASIC_CONSONANTS) do if c ~= mission.cho then table.insert(cOthers, c) end end
        for _, v in ipairs(Hangul.BASIC_VOWELS) do if v ~= mission.jung then table.insert(vOthers, v) end end
        cOthers = Hangul.shuffle(cOthers)
        vOthers = Hangul.shuffle(vOthers)

        local cChoices = { mission.cho }
        local vChoices = { mission.jung }
        for i = 1, 4 do
            table.insert(cChoices, cOthers[i])
            table.insert(vChoices, vOthers[i])
        end
        cChoices = Hangul.shuffle(cChoices)
        vChoices = Hangul.shuffle(vChoices)
        question = { type = "s2", mission = mission, cChoices = cChoices, vChoices = vChoices }
        msgText = "자음과 모음을 합쳐서 " .. mission.hint .. " 글자를 만들어 줘!"

        slotRects.cho  = { x = 252, y = 304, w = 104, h = 104, r = 24 }
        slotRects.jung = { x = 412, y = 304, w = 104, h = 104, r = 24 }
        slotRects.res  = { x = 594, y = 290, w = 132, h = 132, r = 30 }

        for i, ch in ipairs(cChoices) do
            table.insert(tileRects, { kind = "cho", ch = ch, x = 58 + (i - 1) * 86, y = 528, w = 74, h = 84, r = 18 })
        end
        for i, ch in ipairs(vChoices) do
            table.insert(tileRects, { kind = "jung", ch = ch, x = 540 + (i - 1) * 86, y = 528, w = 74, h = 84, r = 18 })
        end

    elseif stage == 3 then
        local item = Hangul.pickRandom(Hangul.STAGE3_WORDS)
        local chars = Hangul.splitChars(item.word)
        local extras = { "가","나","다","라","마","바","사","아","자","하","핑","별","꽃","달" }
        local filtered = {}
        for _, e in ipairs(extras) do
            local dup = false
            for _, c in ipairs(chars) do if c == e then dup = true end end
            if not dup then table.insert(filtered, e) end
        end
        filtered = Hangul.shuffle(filtered)
        local tiles = {}
        for _, c in ipairs(chars) do table.insert(tiles, { ch = c, used = false }) end
        for i = 1, 3 do table.insert(tiles, { ch = filtered[i], used = false }) end
        tiles = Hangul.shuffle(tiles)
        question = { type = "s3", item = item, chars = chars, tiles = tiles }
        msgText = "힌트: " .. item.hint .. " — 글자를 차례대로 눌러 완성해요!"
        if item.voiceKey then Audio.playVoice(item.voiceKey) end

        local startX = 512 - (#chars * 110) / 2
        for i = 1, #chars do
            slotRects[i] = { x = startX + (i - 1) * 116, y = 320, w = 100, h = 100, r = 24 }
        end

        local tStartX = 512 - (#tiles * 108) / 2
        for i, tObj in ipairs(tiles) do
            tileRects[i] = { kind = "syl", tile = tObj, ch = tObj.ch, x = tStartX + (i - 1) * 112, y = 522, w = 96, h = 96, r = 22 }
        end

    elseif stage == "lab" then
        selCho = "ㅎ"
        selJung = "ㅏ"
        selJong = ""
        question = { type = "lab" }
        msgText = "자음, 모음, 받침을 마음대로 조합해서 한글 마법을 실험해 봐!"

        for i, ch in ipairs(Hangul.BASIC_CONSONANTS) do
            local col = (i - 1) % 7
            local row = math.floor((i - 1) / 7)
            table.insert(tileRects, { kind = "lcho", ch = ch, x = 52 + col * 62, y = 472 + row * 62, w = 54, h = 54, r = 14 })
        end
        for i, ch in ipairs(Hangul.BASIC_VOWELS) do
            local col = (i - 1) % 5
            local row = math.floor((i - 1) / 5)
            table.insert(tileRects, { kind = "ljung", ch = ch, x = 522 + col * 62, y = 472 + row * 62, w = 54, h = 54, r = 14 })
        end
        for i, ch in ipairs(Hangul.LAB_JONGS) do
            table.insert(tileRects, { kind = "ljong", ch = ch, x = 232 + (i - 1) * 72, y = 626, w = 62, h = 54, r = 14 })
        end
    end
end

function M.enter(params)
    stage = (params and params.stage) or 2
    setupQuestion()
end

function M.update(dt, switchScene)
    if solvedTimer > 0 then
        solvedTimer = solvedTimer - dt
        if solvedTimer <= 0 then
            if pendingCatch then
                switchScene("catch")
            else
                setupQuestion()
            end
        end
    end
end

local function onCorrect(cx, cy, label)
    Audio.play("success")
    Audio.playVoice("romi_good")
    Effects.burst(cx, cy, 55, "confetti")
    Effects.burst(cx, cy, 20, "heart")
    local bonus, trigCatch = State.awardStar()
    pendingCatch = trigCatch
    msgText = "우와! ‘" .. label .. "’ 정답이야! 별 +" .. bonus .. " ⭐"
    solvedTimer = 1.65
end

function M.draw(t)
    local lg = love.graphics
    local form = State.getCurrentRomiForm()
    local partner = State.getPartner()

    UI.drawButton(backBtn, "← 홈으로", UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)

    for _, tb in ipairs(tabs) do
        local active = (tostring(tb.id) == tostring(stage))
        UI.drawButton(
            tb.rect, tb.label,
            active and UI.COLORS.pink or UI.COLORS.white,
            active and UI.COLORS.white or UI.COLORS.inkSoft,
            UI.fonts.xs,
            active and nil or UI.COLORS.pinkBorder
        )
    end

    -- Main Panel
    UI.drawCard(32, 152, 960, 566, 28, UI.COLORS.white, UI.COLORS.pinkBorder, 3)

    -- Coach Bar (Romi + Partner + Princess Magic Skill Button!)
    UI.drawCard(52, 166, 690, 92, 20, UI.COLORS.pinkSoft, UI.COLORS.pinkBorder, 2)
    DrawChars.drawRomi(form, 108, 210, 96, t)
    DrawChars.drawTeenieping(partner, 168, 224, 62, t, false)

    lg.setFont(UI.fonts.xs)
    lg.setColor(form.dressMain)
    lg.print(form.princessName .. " & " .. partner.name, 212, 178)
    lg.setFont(UI.fonts.md)
    lg.setColor(UI.COLORS.ink)
    lg.printf(msgText, 212, 202, 514, "left")

    -- Princess Skill Button!
    if stage ~= "lab" then
        if State.data.transformed then
            UI.drawButton(magicBtn, "✨ " .. form.skillName, form.dressMain, UI.COLORS.white, UI.fonts.xs)
        else
            UI.drawButton(magicBtn, "✨ 변신하고 마법 쓰기", UI.COLORS.yellow, UI.COLORS.ink, UI.fonts.xs)
        end
    end

    -- Stage-specific content
    if stage == 1 and question then
        UI.drawCard(412, 290, 200, 176, 30, UI.COLORS.yellowSoft, UI.COLORS.yellow, 3)
        lg.setFont(UI.fonts.huge)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf(question.target, 412, 314, 200, "center")
        lg.setFont(UI.fonts.sm)
        lg.setColor(0.55, 0.34, 0)
        lg.printf(Hangul.JAMO_NAMES[question.target] or question.target, 412, 414, 200, "center")

        for i, r in ipairs(tileRects) do
            if not hiddenTiles[i] then
                local glow = hintActive and (r.ch == question.target)
                local bg = glow and UI.COLORS.yellow or (question.isVowel and UI.COLORS.skySoft or UI.COLORS.pinkSoft)
                local brd = glow and UI.COLORS.pink or (question.isVowel and UI.COLORS.sky or UI.COLORS.pink)
                UI.drawButton(r, r.ch, bg, UI.COLORS.ink, UI.fonts.tile, brd)
                if glow then UI.drawHeart(r.x + r.w - 18, r.y + 18, 12, UI.COLORS.pink) end
            end
        end

    elseif stage == 2 and question then
        local m = question.mission
        local combined = (selCho ~= "" and selJung ~= "") and Hangul.compose(selCho, selJung) or "?"
        local ok = (combined == m.target)

        UI.drawCard(280, 266, 464, 34, 14, UI.COLORS.yellowSoft)
        lg.setFont(UI.fonts.sm)
        lg.setColor(0.55, 0.34, 0)
        lg.printf("목표 글자: " .. m.target .. "  (" .. m.hint .. ")", 280, 272, 464, "center")

        UI.drawCard(slotRects.cho.x, slotRects.cho.y + 12, slotRects.cho.w, slotRects.cho.h, 24, UI.COLORS.pinkSoft, UI.COLORS.pink, 3)
        lg.setFont(UI.fonts.tile)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf(selCho ~= "" and selCho or "?", slotRects.cho.x, slotRects.cho.y + 34, slotRects.cho.w, "center")

        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.inkSoft)
        lg.print("+", 374, 344)

        UI.drawCard(slotRects.jung.x, slotRects.jung.y + 12, slotRects.jung.w, slotRects.jung.h, 24, UI.COLORS.skySoft, UI.COLORS.sky, 3)
        lg.setFont(UI.fonts.tile)
        lg.setColor(UI.COLORS.skyDark)
        lg.printf(selJung ~= "" and selJung or "?", slotRects.jung.x, slotRects.jung.y + 34, slotRects.jung.w, "center")

        lg.setFont(UI.fonts.xl)
        lg.setColor(UI.COLORS.inkSoft)
        lg.print("=", 542, 344)

        UI.drawCard(slotRects.res.x, slotRects.res.y + 12, slotRects.res.w, slotRects.res.h, 30, ok and UI.COLORS.pink or UI.COLORS.lavSoft, ok and UI.COLORS.yellow or UI.COLORS.pink, 4)
        lg.setFont(UI.fonts.huge)
        lg.setColor(ok and UI.COLORS.white or UI.COLORS.ink)
        lg.printf(combined, slotRects.res.x, slotRects.res.y + 32, slotRects.res.w, "center")

        -- Trays
        UI.drawCard(48, 482, 452, 152, 22, { 0.99, 0.96, 0.98 }, UI.COLORS.pinkBorder, 2)
        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.pinkDark)
        lg.print("💗 1. 자음 고르기", 66, 492)

        UI.drawCard(524, 482, 452, 152, 22, { 0.95, 0.98, 1.0 }, { 0.72, 0.88, 1.0 }, 2)
        lg.setColor(UI.COLORS.skyDark)
        lg.print("💙 2. 모음 고르기", 542, 492)

        for i, r in ipairs(tileRects) do
            if not hiddenTiles[i] then
                local isTarget = (r.kind == "cho" and r.ch == m.cho) or (r.kind == "jung" and r.ch == m.jung)
                local isSel = (r.kind == "cho" and selCho == r.ch) or (r.kind == "jung" and selJung == r.ch)
                local glow = hintActive and isTarget
                local bg = isSel and UI.COLORS.pink or (glow and UI.COLORS.yellow or UI.COLORS.white)
                local fg = isSel and UI.COLORS.white or UI.COLORS.ink
                local brd = r.kind == "cho" and UI.COLORS.pink or UI.COLORS.sky
                UI.drawButton(r, r.ch, bg, fg, UI.fonts.xl, brd)
                if glow then UI.drawHeart(r.x + r.w - 14, r.y + 14, 9, UI.COLORS.pink) end
            end
        end

    elseif stage == 3 and question then
        UI.drawCard(212, 268, 600, 42, 16, UI.COLORS.yellowSoft)
        lg.setFont(UI.fonts.md)
        lg.setColor(0.55, 0.34, 0)
        lg.printf("[" .. question.item.badge .. "] " .. question.item.hint, 212, 276, 600, "center")

        for i, sr in ipairs(slotRects) do
            local filled = wordBuilt[i] ~= nil
            UI.drawCard(sr.x, sr.y, sr.w, sr.h, 24, filled and UI.COLORS.lavSoft or UI.COLORS.white, UI.COLORS.lavender, 3)
            lg.setFont(UI.fonts.tile)
            lg.setColor(filled and UI.COLORS.ink or UI.COLORS.inkSoft)
            lg.printf(filled and wordBuilt[i].ch or "?", sr.x, sr.y + 20, sr.w, "center")
        end

        local nextNeeded = question.chars[#wordBuilt + 1]
        for i, r in ipairs(tileRects) do
            if not r.tile.used and not hiddenTiles[i] then
                local glow = hintActive and (r.ch == nextNeeded)
                UI.drawButton(r, r.ch, glow and UI.COLORS.yellow or UI.COLORS.white, UI.COLORS.ink, UI.fonts.tile, UI.COLORS.lavender)
                if glow then UI.drawHeart(r.x + r.w - 14, r.y + 14, 10, UI.COLORS.pink) end
            end
        end

    elseif stage == "lab" then
        local combined = Hangul.compose(selCho, selJung, selJong)
        UI.drawCard(212, 286, 94, 94, 22, UI.COLORS.pinkSoft, UI.COLORS.pink, 3)
        lg.setFont(UI.fonts.tile); lg.setColor(UI.COLORS.pinkDark); lg.printf(selCho, 212, 304, 94, "center")

        lg.setFont(UI.fonts.xl); lg.setColor(UI.COLORS.inkSoft); lg.print("+", 320, 314)

        UI.drawCard(354, 286, 94, 94, 22, UI.COLORS.skySoft, UI.COLORS.sky, 3)
        lg.setFont(UI.fonts.tile); lg.setColor(UI.COLORS.skyDark); lg.printf(selJung, 354, 304, 94, "center")

        lg.setFont(UI.fonts.xl); lg.setColor(UI.COLORS.inkSoft); lg.print("+", 462, 314)

        UI.drawCard(496, 286, 94, 94, 22, UI.COLORS.lavSoft, UI.COLORS.lavender, 3)
        lg.setFont(UI.fonts.lg); lg.setColor(UI.COLORS.lavender); lg.printf(selJong ~= "" and selJong or "없음", 496, 316, 94, "center")

        lg.setFont(UI.fonts.xl); lg.setColor(UI.COLORS.inkSoft); lg.print("=", 608, 314)

        UI.drawCard(654, 270, 136, 126, 28, UI.COLORS.pink, UI.COLORS.yellow, 4)
        lg.setFont(UI.fonts.huge); lg.setColor(UI.COLORS.white); lg.printf(combined, 654, 290, 136, "center")

        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.pinkDark); lg.print("💗 자음", 56, 444)
        lg.setColor(UI.COLORS.skyDark);  lg.print("💙 모음", 526, 444)
        lg.setColor(UI.COLORS.lavender); lg.print("💜 받침", 160, 640)

        for _, r in ipairs(tileRects) do
            local isSel = (r.kind == "lcho" and selCho == r.ch)
                       or (r.kind == "ljung" and selJung == r.ch)
                       or (r.kind == "ljong" and selJong == r.ch)
            local lbl = (r.kind == "ljong" and r.ch == "") and "없음" or r.ch
            local bg = isSel and UI.COLORS.pink or UI.COLORS.white
            local fg = isSel and UI.COLORS.white or UI.COLORS.ink
            UI.drawButton(r, lbl, bg, fg, (r.kind == "ljong" and r.ch == "") and UI.fonts.xs or UI.fonts.lg, UI.COLORS.pinkBorder)
        end
    end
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
            stage = tb.id
            setupQuestion()
            return
        end
    end

    if solvedTimer > 0 then return end

    -- Princess Magic Skill Button!
    if stage ~= "lab" and UI.hit(x, y, magicBtn) then
        if not State.data.transformed then
            Audio.play("sparkle")
            switchScene("transform", { partnerId = State.data.partnerId })
            return
        end
        local form = State.getCurrentRomiForm()
        Audio.play("sparkle")
        Audio.playVoice("romi_magic")
        Effects.burst(magicBtn.x + magicBtn.w / 2, magicBtn.y + 28, 30, "star")
        if form.skillId == "remove_wrong" then
            -- Eliminate up to 2 wrong cards!
            local removed = 0
            for i, r in ipairs(tileRects) do
                if not hiddenTiles[i] then
                    local isRight = (stage == 1 and r.ch == question.target)
                        or (stage == 2 and ((r.kind == "cho" and r.ch == question.mission.cho) or (r.kind == "jung" and r.ch == question.mission.jung)))
                        or (stage == 3 and question.item.word:find(r.ch, 1, true) ~= nil)
                    if not isRight then
                        hiddenTiles[i] = true
                        removed = removed + 1
                        if removed >= 2 then break end
                    end
                end
            end
            msgText = "🍀 클로버 행운 마법! 헷갈리는 카드를 뿅 없앴어!"
        else
            hintActive = true
            msgText = "💖 " .. form.skillName .. " 발동! 반짝이는 카드를 눌러 봐!"
        end
        return
    end

    if stage == 1 then
        for i, r in ipairs(tileRects) do
            if not hiddenTiles[i] and UI.hit(x, y, r) then
                if r.ch == question.target then
                    onCorrect(r.x + r.w / 2, r.y + r.h / 2, r.ch)
                else
                    Audio.play("soft")
                    Audio.playVoice("romi_try")
                    msgText = "그건 ‘" .. (Hangul.JAMO_NAMES[r.ch] or r.ch) .. "’야! 다시 찾아 볼까?"
                end
                return
            end
        end

    elseif stage == 2 then
        for i, r in ipairs(tileRects) do
            if not hiddenTiles[i] and UI.hit(x, y, r) then
                Audio.play("pop")
                if r.kind == "cho" then selCho = r.ch else selJung = r.ch end
                if selCho ~= "" and selJung ~= "" then
                    local res = Hangul.compose(selCho, selJung)
                    if res == question.mission.target then
                        onCorrect(slotRects.res.x + 66, slotRects.res.y + 66, res)
                    else
                        Audio.play("soft")
                        msgText = "‘" .. res .. "’가 되었네! ‘" .. question.mission.target .. "’를 만들어 볼까?"
                    end
                end
                return
            end
        end

    elseif stage == 3 then
        -- Tap filled slot to undo
        for i, sr in ipairs(slotRects) do
            if wordBuilt[i] and UI.hit(x, y, sr) then
                wordBuilt[i].used = false
                table.remove(wordBuilt, i)
                Audio.play("pop")
                return
            end
        end
        for i, r in ipairs(tileRects) do
            if not r.tile.used and not hiddenTiles[i] and UI.hit(x, y, r) then
                if #wordBuilt < #question.chars then
                    r.tile.used = true
                    table.insert(wordBuilt, r.tile)
                    Audio.play("pop")
                    if #wordBuilt == #question.chars then
                        local attempt = ""
                        for _, tObj in ipairs(wordBuilt) do attempt = attempt .. tObj.ch end
                        if attempt == question.item.word then
                            onCorrect(512, 360, attempt)
                        else
                            Audio.play("soft")
                            msgText = "‘" .. attempt .. "’가 되었어! 카드를 눌러서 다시 해 보자!"
                            for _, tObj in ipairs(question.tiles) do tObj.used = false end
                            wordBuilt = {}
                        end
                    end
                end
                return
            end
        end

    elseif stage == "lab" then
        for _, r in ipairs(tileRects) do
            if UI.hit(x, y, r) then
                Audio.play("sparkle")
                if r.kind == "lcho" then selCho = r.ch
                elseif r.kind == "ljung" then selJung = r.ch
                elseif r.kind == "ljong" then selJong = r.ch end
                Effects.burst(722, 333, 18, "star")
                return
            end
        end
    end
end

return M
