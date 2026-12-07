-- Audio Manager: Procedural SFX + Gemini TTS Korean Character Voice Clips (.ogg)
local State = require("src.state")

local M = {}

local sources = {}
local voiceCache = {}
local activeVoice = nil
local SAMPLE_RATE = 44100

local function buildSequence(notes, waveType, volume)
    local totalDur = 0
    for _, n in ipairs(notes) do
        local endT = (n.t or 0) + (n.d or 0.14)
        if endT > totalDur then totalDur = endT end
    end
    local totalSamples = math.max(1, math.floor((totalDur + 0.05) * SAMPLE_RATE))
    local sd = love.sound.newSoundData(totalSamples, SAMPLE_RATE, 16, 1)

    for i = 0, totalSamples - 1 do
        local t = i / SAMPLE_RATE
        local sample = 0
        for _, n in ipairs(notes) do
            local st = n.t or 0
            local dur = n.d or 0.14
            if t >= st and t <= st + dur then
                local lt = t - st
                local env = math.min(1, lt / 0.015) * math.exp(-lt * (n.decay or 6.5))
                local freq = n.f
                if n.fEnd then
                    freq = n.f + (n.fEnd - n.f) * (lt / dur)
                end
                local phase = 2 * math.pi * freq * lt
                local v = (waveType == "triangle") and ((2 / math.pi) * math.asin(math.sin(phase))) or math.sin(phase)
                sample = sample + v * env * (n.v or 1)
            end
        end
        sample = math.max(-0.95, math.min(0.95, sample * (volume or 0.25)))
        sd:setSample(i, sample)
    end

    return love.audio.newSource(sd, "static")
end

function M.init()
    local ok = pcall(function()
        sources.pop = buildSequence({
            { t = 0.00, d = 0.08, f = 520, fEnd = 780, decay = 12 }
        }, "sine", 0.24)

        sources.sparkle = buildSequence({
            { t = 0.00, d = 0.12, f = 880, decay = 10 },
            { t = 0.05, d = 0.14, f = 1174.66, decay = 10 },
            { t = 0.10, d = 0.18, f = 1567.98, decay = 8 }
        }, "triangle", 0.18)

        sources.success = buildSequence({
            { t = 0.00, d = 0.16, f = 523.25, decay = 7 },
            { t = 0.09, d = 0.16, f = 659.25, decay = 7 },
            { t = 0.18, d = 0.16, f = 783.99, decay = 7 },
            { t = 0.27, d = 0.34, f = 1046.50, decay = 4.5 }
        }, "triangle", 0.20)

        sources.soft = buildSequence({
            { t = 0.00, d = 0.14, f = 350, decay = 9 },
            { t = 0.10, d = 0.18, f = 290, decay = 8 }
        }, "sine", 0.18)

        sources.charge = buildSequence({
            { t = 0.00, d = 0.20, f = 440, fEnd = 880, decay = 5 },
            { t = 0.08, d = 0.20, f = 660, fEnd = 1320, decay = 5 }
        }, "triangle", 0.20)

        sources.transform = buildSequence({
            { t = 0.00, d = 0.15, f = 523.25, decay = 6 },
            { t = 0.10, d = 0.15, f = 587.33, decay = 6 },
            { t = 0.20, d = 0.15, f = 659.25, decay = 6 },
            { t = 0.30, d = 0.15, f = 783.99, decay = 6 },
            { t = 0.40, d = 0.15, f = 880.00, decay = 6 },
            { t = 0.50, d = 0.22, f = 1046.50, decay = 5 },
            { t = 0.62, d = 0.20, f = 1318.51, decay = 4.5 },
            { t = 0.74, d = 0.45, f = 1567.98, decay = 3.2 }
        }, "triangle", 0.18)
    end)
    if not ok then
        sources = {}
    end
end

function M.play(name)
    if not State.data.soundOn then return end
    local src = sources[name]
    if not src then return end
    local clone = src:clone()
    clone:play()
end

function M.stopVoice()
    if activeVoice then
        pcall(function() activeVoice:stop() end)
        activeVoice = nil
    end
end

function M.playVoice(key)
    if not State.data.soundOn or not key then return false end
    local path = "assets/voices/" .. key .. ".ogg"
    local src = voiceCache[key]
    if src == nil then
        if love.filesystem.getInfo(path) then
            local ok, loaded = pcall(love.audio.newSource, path, "static")
            if ok and loaded then
                voiceCache[key] = loaded
                src = loaded
            else
                voiceCache[key] = false
                src = false
            end
        else
            voiceCache[key] = false
            src = false
        end
    end
    if not src then return false end

    M.stopVoice()
    local clone = src:clone()
    clone:setVolume(1.0)
    clone:play()
    activeVoice = clone
    return true
end

return M
