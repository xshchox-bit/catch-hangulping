-- Persistent Game State (Romi's Princess Form, Caught Teeniepings, Stars)
local Chars = require("src.data.characters")

local M = {}

local SAVE_FILE = "save_hangulping.txt"

M.data = {
    stars = 0,
    catchGauge = 0,        -- 0..3 -> triggers Teenieping Catch!
    unlocked = { "hachu" },
    partnerId = "hachu",
    transformed = false,   -- false = base Romi, true = Princess form of partnerId!
    tracedDone = {},
    soundOn = true
}

function M.hasUnlocked(id)
    for _, v in ipairs(M.data.unlocked) do
        if v == id then return true end
    end
    return false
end

function M.unlockTeenieping(id)
    if not M.hasUnlocked(id) then
        table.insert(M.data.unlocked, id)
        M.save()
        return true
    end
    return false
end

function M.getNextLocked()
    for _, tp in ipairs(Chars.TEENIEPINGS) do
        if not M.hasUnlocked(tp.id) then
            return tp
        end
    end
    return nil
end

function M.getPartner()
    return Chars.getById(M.data.partnerId)
end

function M.getCurrentRomiForm()
    if M.data.transformed then
        local tp = M.getPartner()
        if tp and tp.princess then
            return tp.princess
        end
    end
    return Chars.ROMI_BASE
end

function M.setTransformed(partnerId, isTransformed)
    if partnerId and M.hasUnlocked(partnerId) then
        M.data.partnerId = partnerId
    end
    M.data.transformed = isTransformed and true or false
    M.save()
end

function M.markTraced(ch)
    M.data.tracedDone[ch] = true
    M.save()
end

function M.awardStar()
    local form = M.getCurrentRomiForm()
    local bonus = (form.skillId == "double_star") and 2 or 1
    M.data.stars = M.data.stars + bonus
    local triggeredCatch = false
    if M.getNextLocked() ~= nil then
        M.data.catchGauge = M.data.catchGauge + bonus
        if M.data.catchGauge >= 3 then
            M.data.catchGauge = 3
            triggeredCatch = true
        end
    end
    M.save()
    return bonus, triggeredCatch
end

function M.consumeCatchGauge()
    M.data.catchGauge = 0
    M.save()
end

function M.save()
    local lines = {}
    table.insert(lines, "stars=" .. tostring(M.data.stars))
    table.insert(lines, "catchGauge=" .. tostring(M.data.catchGauge))
    table.insert(lines, "partnerId=" .. tostring(M.data.partnerId))
    table.insert(lines, "transformed=" .. (M.data.transformed and "1" or "0"))
    table.insert(lines, "soundOn=" .. (M.data.soundOn and "1" or "0"))
    table.insert(lines, "unlocked=" .. table.concat(M.data.unlocked, ","))
    local tracedKeys = {}
    for k, v in pairs(M.data.tracedDone) do
        if v then table.insert(tracedKeys, k) end
    end
    table.insert(lines, "tracedDone=" .. table.concat(tracedKeys, ","))
    pcall(love.filesystem.write, SAVE_FILE, table.concat(lines, "\n"))
end

function M.load()
    if not love.filesystem.getInfo(SAVE_FILE) then return end
    local ok, content = pcall(love.filesystem.read, SAVE_FILE)
    if not ok or not content then return end
    for line in content:gmatch("[^\r\n]+") do
        local k, v = line:match("^([^=]+)=(.*)$")
        if k == "stars" then M.data.stars = tonumber(v) or 0
        elseif k == "catchGauge" then M.data.catchGauge = tonumber(v) or 0
        elseif k == "partnerId" and v ~= "" then M.data.partnerId = v
        elseif k == "transformed" then M.data.transformed = (v == "1")
        elseif k == "soundOn" then M.data.soundOn = (v ~= "0")
        elseif k == "unlocked" and v ~= "" then
            M.data.unlocked = {}
            for item in v:gmatch("[^,]+") do table.insert(M.data.unlocked, item) end
        elseif k == "tracedDone" and v ~= "" then
            M.data.tracedDone = {}
            for item in v:gmatch("[^,]+") do M.data.tracedDone[item] = true end
        end
    end
    if #M.data.unlocked == 0 then
        M.data.unlocked = { "hachu" }
    end
end

return M
