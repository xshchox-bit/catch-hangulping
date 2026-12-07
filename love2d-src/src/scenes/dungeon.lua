-- NetHack-style Teenieping Hangul Magic Dungeon Adventure!
-- Explore rooms/corridors, collect Consonant & Vowel runes, purify mischievous Teeniepings with Hangul Combination Magic!

local UI        = require("src.ui")
local State     = require("src.state")
local Chars     = require("src.data.characters")
local Hangul    = require("src.data.hangul")
local DrawChars = require("src.graphics.draw_chars")
local Audio     = require("src.audio")
local Effects   = require("src.effects")

local M = {}

local GRID_W = 13
local GRID_H = 8
local TILE   = 60
local MAP_X  = 34
local MAP_Y  = 152

local floorNum = 1
local map = {}
local player = { x = 2, y = 2 }
local runes = {}      -- { x, y, ch, kind="cho"|"jung", collected=false }
local enemies = {}    -- { x, y, tp, mission, purified=false }
local stairs = { x = 11, y = 6, open = false }
local pouchCho = {}   -- collected consonant runes
local pouchJung = {}  -- collected vowel runes
local logMsg = ""

-- Active Magic Spell Battle modal
local battle = nil    -- { enemy, selCho, selJung, hintActive }
local backBtn = { x = 32, y = 92, w = 128, h = 46, r = 15 }
local dpad = {
    up    = { x = 884, y = 516, w = 54, h = 54, r = 14 },
    down  = { x = 884, y = 626, w = 54, h = 54, r = 14 },
    left  = { x = 826, y = 571, w = 54, h = 54, r = 14 },
    right = { x = 942, y = 571, w = 54, h = 54, r = 14 }
}
local transformQuickBtn = { x = 824, y = 448, w = 172, h = 48, r = 15 }

-- Battle modal buttons
local bChoRects = {}
local bJungRects = {}
local bCastBtn = { x = 382, y = 588, w = 260, h = 58, r = 18 }
local bHintBtn = { x = 660, y = 588, w = 170, h = 58, r = 18 }
local bCloseBtn = { x = 194, y = 588, w = 170, h = 58, r = 18 }

local function hasValue(tbl, val)
    for _, v in ipairs(tbl) do if v == val then return true end end
    return false
end

local function isWalkable(gx, gy)
    if gx < 1 or gx > GRID_W or gy < 1 or gy > GRID_H then return false end
    return map[gy][gx] == 0
end

local function generateFloor(num)
    floorNum = num
    battle = nil
    pouchCho = {}
    pouchJung = {}
    runes = {}
    enemies = {}

    -- Procedural NetHack-like 2-room + corridor dungeon layout (1 = hedge/wall, 0 = floor)
    map = {}
    for y = 1, GRID_H do
        map[y] = {}
        for x = 1, GRID_W do
            if x == 1 or x == GRID_W or y == 1 or y == GRID_H then
                map[y][x] = 1
            else
                map[y][x] = 0
            end
        end
    end

    -- Internal dungeon walls creating rooms & corridors
    local wallCol = 7
    for y = 2, GRID_H - 1 do
        if y ~= 4 and y ~= 5 then
            map[y][wallCol] = 1
        end
    end
    map[3][4] = 1
    map[6][4] = 1
    map[3][10] = 1
    map[6][10] = 1

    player.x, player.y = 2, 4
    stairs.x, stairs.y, stairs.open = 12, 4, false

    -- Spawn 2 mischievous Teeniepings per floor, each with a Hangul combination mission!
    local missions = Hangul.shuffle(Hangul.STAGE2_MISSIONS)
    local tpPool = Hangul.shuffle(Chars.TEENIEPINGS)
    local enemySpots = { { x = 9, y = 2 }, { x = 11, y = 6 } }
    local neededCho, neededJung = {}, {}

    for i = 1, 2 do
        local m = missions[i]
        table.insert(enemies, {
            x = enemySpots[i].x,
            y = enemySpots[i].y,
            tp = tpPool[i],
            mission = m,
            purified = false
        })
        if not hasValue(neededCho, m.cho) then table.insert(neededCho, m.cho) end
        if not hasValue(neededJung, m.jung) then table.insert(neededJung, m.jung) end
    end

    -- Add 1 extra consonant & 1 extra vowel rune for fun exploration
    for _, c in ipairs(Hangul.shuffle(Hangul.BASIC_CONSONANTS)) do
        if not hasValue(neededCho, c) then table.insert(neededCho, c); break end
    end
    for _, v in ipairs(Hangul.shuffle(Hangul.BASIC_VOWELS)) do
        if not hasValue(neededJung, v) then table.insert(neededJung, v); break end
    end

    -- Place runes on open floor tiles in the starting & side rooms
    local runeSpots = Hangul.shuffle({
        { x = 3, y = 2 }, { x = 5, y = 2 }, { x = 3, y = 6 },
        { x = 5, y = 7 }, { x = 6, y = 3 }, { x = 8, y = 6 }, { x = 10, y = 4 }
    })
    local idx = 1
    for _, c in ipairs(neededCho) do
        local sp = runeSpots[idx]; idx = idx + 1
        if sp then table.insert(runes, { x = sp.x, y = sp.y, ch = c, kind = "cho", collected = false }) end
    end
    for _, v in ipairs(neededJung) do
        local sp = runeSpots[idx]; idx = idx + 1
        if sp then table.insert(runes, { x = sp.x, y = sp.y, ch = v, kind = "jung", collected = false }) end
    end

    logMsg = floorNum .. "층 탐험 시작! 바닥의 자음·모음 보석을 주워 티니핑에게 다가가요!"
end

function M.enter()
    generateFloor(1)
end

function M.update(dt) end

local function openBattle(enemy)
    -- Ensure mission's required jamo are available if player rushed ahead, or gently remind!
    local choList = {}
    for _, c in ipairs(pouchCho) do table.insert(choList, c) end
    local jungList = {}
    for _, v in ipairs(pouchJung) do table.insert(jungList, v) end

    if not hasValue(choList, enemy.mission.cho) or not hasValue(jungList, enemy.mission.jung) then
        Audio.play("soft")
        logMsg = "앗! '" .. enemy.mission.target .. "' 마법을 쓰려면 바닥의 자음('" .. enemy.mission.cho .. "')·모음('" .. enemy.mission.jung .. "') 보석을 먼저 주워 와요!"
        return
    end

    Audio.play("charge")
    Audio.playVoice("tp_" .. enemy.tp.id)
    battle = {
        enemy = enemy,
        choList = choList,
        jungList = jungList,
        selCho = "",
        selJung = "",
        hintActive = false
    }

    bChoRects = {}
    for i, c in ipairs(choList) do
        bChoRects[i] = { x = 220 + (i - 1) * 90, y = 430, w = 78, h = 78, r = 18, ch = c }
    end
    bJungRects = {}
    for i, v in ipairs(jungList) do
        bJungRects[i] = { x = 560 + (i - 1) * 90, y = 430, w = 78, h = 78, r = 18, ch = v }
    end
end

local function tryMove(dx, dy, switchScene)
    if battle then return end
    local nx, ny = player.x + dx, player.y + dy
    if not isWalkable(nx, ny) then
        Audio.play("soft")
        return
    end

    -- Check enemy bump -> trigger Hangul Magic Spell Battle!
    for _, en in ipairs(enemies) do
        if not en.purified and en.x == nx and en.y == ny then
            openBattle(en)
            return
        end
    end

    player.x, player.y = nx, ny
    Audio.play("pop")

    -- Check rune pickup
    for _, r in ipairs(runes) do
        if not r.collected and r.x == nx and r.y == ny then
            r.collected = true
            if r.kind == "cho" then table.insert(pouchCho, r.ch)
            else table.insert(pouchJung, r.ch) end
            Audio.play("sparkle")
            Effects.burst(MAP_X + (nx - 0.5) * TILE, MAP_Y + (ny - 0.5) * TILE, 22, "star")
            logMsg = "✨ '" .. r.ch .. "' 마법 보석을 주웠어요!"
        end
    end

    -- Check stairs to next floor!
    if stairs.open and nx == stairs.x and ny == stairs.y then
        Audio.play("success")
        Effects.burst(MAP_X + (nx - 0.5) * TILE, MAP_Y + (ny - 0.5) * TILE, 50, "confetti")
        generateFloor(floorNum + 1)
    end
end

function M.draw(t)
    local lg = love.graphics
    local form = State.getCurrentRomiForm()

    UI.drawButton(backBtn, "← 홈으로", UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)

    lg.setFont(UI.fonts.lg)
    lg.setColor(UI.COLORS.pinkDark)
    lg.print("🏰 하모니 마법 던전 " .. floorNum .. "층 (넷핵 스타일 한글 탐험)", 176, 98)

    -- Left: NetHack-style Tilemap Board
    UI.drawCard(MAP_X - 8, MAP_Y - 8, GRID_W * TILE + 16, GRID_H * TILE + 16, 22, UI.COLORS.white, UI.COLORS.pinkBorder, 3)

    for y = 1, GRID_H do
        for x = 1, GRID_W do
            local tx = MAP_X + (x - 1) * TILE
            local ty = MAP_Y + (y - 1) * TILE
            if map[y][x] == 1 then
                -- Cute pastel castle/hedge wall
                lg.setColor(0.84, 0.72, 0.94)
                lg.rectangle("fill", tx + 2, ty + 2, TILE - 4, TILE - 4, 12, 12)
                lg.setColor(0.92, 0.85, 0.98)
                lg.rectangle("fill", tx + 6, ty + 6, TILE - 12, TILE - 18, 8, 8)
            else
                -- Soft checkerboard dungeon tile
                local alt = ((x + y) % 2 == 0)
                lg.setColor(alt and { 0.99, 0.96, 0.98 } or { 0.96, 0.94, 0.99 })
                lg.rectangle("fill", tx + 1, ty + 1, TILE - 2, TILE - 2, 8, 8)
            end
        end
    end

    -- Stairs tile
    local sx = MAP_X + (stairs.x - 1) * TILE
    local sy = MAP_Y + (stairs.y - 1) * TILE
    lg.setColor(stairs.open and UI.COLORS.yellow or { 0.85, 0.82, 0.88 })
    lg.rectangle("fill", sx + 6, sy + 6, TILE - 12, TILE - 12, 12, 12)
    lg.setFont(UI.fonts.xs)
    lg.setColor(UI.COLORS.ink)
    lg.printf(stairs.open and "✨\n다음층" or "🔒\n계단", sx, sy + 12, TILE, "center")

    -- Dropped Consonant & Vowel Magic Runes
    for _, r in ipairs(runes) do
        if not r.collected then
            local rx = MAP_X + (r.x - 0.5) * TILE
            local ry = MAP_Y + (r.y - 0.5) * TILE + math.sin(t * 4 + r.x) * 3
            local col = (r.kind == "cho") and UI.COLORS.pink or UI.COLORS.sky
            lg.setColor(col)
            lg.circle("fill", rx, ry, 21)
            lg.setColor(1, 1, 1)
            lg.setLineWidth(2.5)
            lg.circle("line", rx, ry, 21)
            lg.setLineWidth(1)
            lg.setFont(UI.fonts.md)
            lg.printf(r.ch, rx - 20, ry - 14, 40, "center")
        end
    end

    -- Wild Mischievous Teeniepings on map
    for _, en in ipairs(enemies) do
        if not en.purified then
            local ex = MAP_X + (en.x - 0.5) * TILE
            local ey = MAP_Y + (en.y - 0.5) * TILE
            DrawChars.drawTeenieping(en.tp, ex, ey - 4, 54, t, false)
            -- Floating target syllable bubble above Teenieping!
            lg.setColor(UI.COLORS.yellow)
            lg.circle("fill", ex + 18, ey - 22, 14)
            lg.setFont(UI.fonts.xs)
            lg.setColor(UI.COLORS.ink)
            lg.printf(en.mission.target, ex + 4, ey - 31, 28, "center")
        end
    end

    -- Player (Romi in Base or Princess Form!)
    local px = MAP_X + (player.x - 0.5) * TILE
    local py = MAP_Y + (player.y - 0.5) * TILE
    DrawChars.drawRomi(form, px, py - 6, 62, t)

    -- Right Sidebar: Magic Pouch + Transform + Touch D-Pad
    UI.drawCard(822, 146, 178, 288, 22, UI.COLORS.white, UI.COLORS.pinkBorder, 3)
    lg.setFont(UI.fonts.sm)
    lg.setColor(UI.COLORS.pinkDark)
    lg.printf("🎒 마법 주머니", 828, 158, 166, "center")

    lg.setFont(UI.fonts.xs)
    lg.setColor(UI.COLORS.pinkDark)
    lg.print("💗 자음:", 836, 194)
    lg.setFont(UI.fonts.md)
    lg.printf(#pouchCho > 0 and table.concat(pouchCho, " ") or "(없음)", 836, 216, 150, "left")

    lg.setFont(UI.fonts.xs)
    lg.setColor(UI.COLORS.skyDark)
    lg.print("💙 모음:", 836, 278)
    lg.setFont(UI.fonts.md)
    lg.printf(#pouchJung > 0 and table.concat(pouchJung, " ") or "(없음)", 836, 300, 150, "left")

    lg.setFont(UI.fonts.xs)
    lg.setColor(UI.COLORS.inkSoft)
    lg.printf("타일을 톡 누르거나\n방향키로 이동해요!", 832, 370, 158, "center")

    UI.drawButton(transformQuickBtn, "✨ 프린세스 변신", form.dressMain, UI.COLORS.white, UI.fonts.xs)

    UI.drawButton(dpad.up,    "▲", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.md)
    UI.drawButton(dpad.down,  "▼", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.md)
    UI.drawButton(dpad.left,  "◀", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.md)
    UI.drawButton(dpad.right, "▶", UI.COLORS.pinkSoft, UI.COLORS.pinkDark, UI.fonts.md)

    -- Bottom Log Bar
    UI.drawCard(26, 650, 780, 62, 18, UI.COLORS.white, UI.COLORS.pinkBorder, 2)
    lg.setFont(UI.fonts.sm)
    lg.setColor(UI.COLORS.ink)
    lg.printf(logMsg, 44, 668, 744, "left")

    -- HANGUL MAGIC SPELL BATTLE MODAL
    if battle then
        lg.setColor(0.18, 0.10, 0.25, 0.62)
        lg.rectangle("fill", 0, 0, UI.W, UI.H)

        UI.drawCard(152, 128, 720, 540, 30, UI.COLORS.white, UI.COLORS.pink, 4)

        DrawChars.drawRomi(form, 250, 260, 175, t)
        DrawChars.drawTeenieping(battle.enemy.tp, 764, 264, 145, t, false)

        lg.setFont(UI.fonts.lg)
        lg.setColor(UI.COLORS.pinkDark)
        lg.printf("✨ 한글 조합 마법 대결! ✨", 172, 146, 680, "center")

        lg.setFont(UI.fonts.md)
        lg.setColor(UI.COLORS.ink)
        lg.printf("‘" .. battle.enemy.mission.target .. "’ (" .. battle.enemy.mission.hint .. ") 마법을 조합해 " .. battle.enemy.tp.name .. "을 정화해요!", 182, 186, 660, "center")

        local combined = (battle.selCho ~= "" and battle.selJung ~= "") and Hangul.compose(battle.selCho, battle.selJung) or "?"
        UI.drawCard(356, 242, 86, 86, 20, UI.COLORS.pinkSoft, UI.COLORS.pink, 3)
        lg.setFont(UI.fonts.xl); lg.setColor(UI.COLORS.pinkDark); lg.printf(battle.selCho ~= "" and battle.selCho or "?", 356, 260, 86, "center")
        lg.setFont(UI.fonts.lg); lg.setColor(UI.COLORS.inkSoft); lg.print("+", 452, 268)
        UI.drawCard(478, 242, 86, 86, 20, UI.COLORS.skySoft, UI.COLORS.sky, 3)
        lg.setFont(UI.fonts.xl); lg.setColor(UI.COLORS.skyDark); lg.printf(battle.selJung ~= "" and battle.selJung or "?", 478, 260, 86, "center")
        lg.setFont(UI.fonts.lg); lg.setColor(UI.COLORS.inkSoft); lg.print("=", 574, 268)
        UI.drawCard(600, 232, 104, 104, 24, UI.COLORS.yellowSoft, UI.COLORS.yellow, 4)
        lg.setFont(UI.fonts.tile); lg.setColor(UI.COLORS.pinkDark); lg.printf(combined, 600, 254, 104, "center")

        lg.setFont(UI.fonts.sm)
        lg.setColor(UI.COLORS.pinkDark); lg.print("💗 자음 보석", 220, 396)
        lg.setColor(UI.COLORS.skyDark);  lg.print("💙 모음 보석", 560, 396)

        for _, r in ipairs(bChoRects) do
            local glow = battle.hintActive and r.ch == battle.enemy.mission.cho
            local sel = (battle.selCho == r.ch)
            UI.drawButton(r, r.ch, sel and UI.COLORS.pink or (glow and UI.COLORS.yellow or UI.COLORS.white), sel and UI.COLORS.white or UI.COLORS.ink, UI.fonts.xl, UI.COLORS.pink)
        end
        for _, r in ipairs(bJungRects) do
            local glow = battle.hintActive and r.ch == battle.enemy.mission.jung
            local sel = (battle.selJung == r.ch)
            UI.drawButton(r, r.ch, sel and UI.COLORS.sky or (glow and UI.COLORS.yellow or UI.COLORS.white), sel and UI.COLORS.white or UI.COLORS.ink, UI.fonts.xl, UI.COLORS.sky)
        end

        UI.drawButton(bCloseBtn, "도망가기", UI.COLORS.white, UI.COLORS.ink, UI.fonts.sm, UI.COLORS.pinkBorder)
        UI.drawButton(bCastBtn,  "✨ 마법 빔 발사!", UI.COLORS.pink, UI.COLORS.white, UI.fonts.md)
        UI.drawButton(bHintBtn,  "💖 프린세스 힌트", UI.COLORS.yellow, UI.COLORS.ink, UI.fonts.sm)
    end
end

function M.pointerpressed(x, y, switchScene)
    if battle then
        if UI.hit(x, y, bCloseBtn) then
            Audio.play("pop")
            battle = nil
            return
        end
        if UI.hit(x, y, bHintBtn) then
            Audio.play("sparkle")
            Audio.playVoice("romi_magic")
            battle.hintActive = true
            return
        end
        for _, r in ipairs(bChoRects) do
            if UI.hit(x, y, r) then Audio.play("pop"); battle.selCho = r.ch; return end
        end
        for _, r in ipairs(bJungRects) do
            if UI.hit(x, y, r) then Audio.play("pop"); battle.selJung = r.ch; return end
        end
        if UI.hit(x, y, bCastBtn) then
            if battle.selCho ~= "" and battle.selJung ~= "" then
                local res = Hangul.compose(battle.selCho, battle.selJung)
                if res == battle.enemy.mission.target then
                    battle.enemy.purified = true
                    Audio.play("success")
                    Audio.playVoice("romi_good")
                    Effects.burst(512, 320, 70, "confetti")
                    local bonus, trigCatch = State.awardStar()
                    logMsg = "🎉 '" .. res .. "' 마법 성공! " .. battle.enemy.tp.name .. " 정화 완료! (별 +" .. bonus .. ")"
                    battle = nil

                    -- Check if all enemies on floor are purified -> open stairs!
                    local allClear = true
                    for _, en in ipairs(enemies) do if not en.purified then allClear = false end end
                    if allClear then
                        stairs.open = true
                        logMsg = "✨ 모든 티니핑을 정화했어요! 오른쪽 황금 계단으로 다음 층에 가요!"
                    end
                    if trigCatch then
                        switchScene("catch")
                    end
                else
                    Audio.play("soft")
                    Audio.playVoice("romi_try")
                    logMsg = "'" .. res .. "' 마법은 빗나갔어! '" .. battle.enemy.mission.target .. "'를 만들어 볼까?"
                end
            end
        end
        return
    end

    if UI.hit(x, y, backBtn) then Audio.play("pop"); switchScene("home"); return end
    if UI.hit(x, y, transformQuickBtn) then Audio.play("sparkle"); switchScene("transform", { partnerId = State.data.partnerId }); return end
    if UI.hit(x, y, dpad.up) then tryMove(0, -1, switchScene); return end
    if UI.hit(x, y, dpad.down) then tryMove(0, 1, switchScene); return end
    if UI.hit(x, y, dpad.left) then tryMove(-1, 0, switchScene); return end
    if UI.hit(x, y, dpad.right) then tryMove(1, 0, switchScene); return end

    -- Tap directly on dungeon tile to step toward it (super intuitive on iPad!)
    if x >= MAP_X and x <= MAP_X + GRID_W * TILE and y >= MAP_Y and y <= MAP_Y + GRID_H * TILE then
        local tx = math.floor((x - MAP_X) / TILE) + 1
        local ty = math.floor((y - MAP_Y) / TILE) + 1
        local dx, dy = tx - player.x, ty - player.y
        if math.abs(dx) + math.abs(dy) > 0 then
            if math.abs(dx) >= math.abs(dy) then
                tryMove(dx > 0 and 1 or -1, 0, switchScene)
            else
                tryMove(0, dy > 0 and 1 or -1, switchScene)
            end
        end
    end
end

function M.keypressed(key, switchScene)
    if key == "up" or key == "w" then tryMove(0, -1, switchScene)
    elseif key == "down" or key == "s" then tryMove(0, 1, switchScene)
    elseif key == "left" or key == "a" then tryMove(-1, 0, switchScene)
    elseif key == "right" or key == "d" then tryMove(1, 0, switchScene)
    end
end

return M
