-- Character Sprite Loader & Animated Renderer for Romi (Base + Princess Forms) & Teeniepings
local UI = require("src.ui")

local M = {}

local cache = {}

local function getSprite(path)
    if not path then return nil end
    if cache[path] ~= nil then
        return cache[path] or nil
    end
    if love.filesystem.getInfo(path) then
        local ok, img = pcall(love.graphics.newImage, path)
        if ok and img then
            img:setFilter("linear", "linear")
            cache[path] = img
            return img
        end
    end
    cache[path] = false
    return nil
end

function M.preloadAll(Chars)
    getSprite(Chars.ROMI_BASE.sprite)
    for _, tp in ipairs(Chars.TEENIEPINGS) do
        getSprite(tp.sprite)
        if tp.princess then
            getSprite(tp.princess.sprite)
        end
    end
end

-- Draw Teenieping sprite centered at (cx, cy) fitting within targetSize px
function M.drawTeenieping(tp, cx, cy, targetSize, t, locked)
    local lg = love.graphics
    targetSize = targetSize or 140
    t = t or 0
    local bob = math.sin(t * 3.4) * 5
    local sway = math.sin(t * 2.1) * 0.04
    local img = getSprite(tp.sprite)

    lg.push()
    lg.translate(cx, cy + bob)

    if not locked then
        -- Soft pastel fairy glow behind Teenieping
        lg.setColor(tp.main[1], tp.main[2], tp.main[3], 0.18 + math.sin(t * 4) * 0.05)
        lg.circle("fill", 0, 4, targetSize * 0.44)
    end

    if img then
        local iw, ih = img:getDimensions()
        local scale = targetSize / math.max(iw, ih)
        lg.rotate(sway)
        if locked then
            -- Mystery silhouette for uncaught Teenieping
            lg.setColor(0.22, 0.16, 0.28, 0.72)
            lg.draw(img, 0, 0, 0, scale, scale, iw / 2, ih / 2)
            lg.setFont(UI.fonts.xl)
            lg.setColor(1, 1, 1, 0.95)
            lg.printf("?", -30, -24, 60, "center")
        else
            lg.setColor(1, 1, 1, 1)
            lg.draw(img, 0, 0, 0, scale, scale, iw / 2, ih / 2)
        end
    else
        lg.setColor(locked and { 0.3, 0.25, 0.35 } or tp.main)
        lg.circle("fill", 0, 0, targetSize * 0.35)
    end

    lg.pop()
end

-- Draw Romi (Base or Transformed Princess!) centered at (cx, cy) fitting within targetHeight px
function M.drawRomi(form, cx, cy, targetHeight, t)
    local lg = love.graphics
    targetHeight = targetHeight or 270
    t = t or 0
    local isPrincess = (form.id ~= "base")
    local bob = math.sin(t * 2.4) * 4.5
    local breathe = 1 + math.sin(t * 3.0) * 0.012
    local img = getSprite(form.sprite)

    lg.push()
    lg.translate(cx, cy + bob)

    -- Magical Princess Aura when transformed!
    if isPrincess then
        local aura = form.auraColor or { 1, 0.55, 0.80 }
        lg.setColor(aura[1], aura[2], aura[3], 0.18 + math.sin(t * 4) * 0.06)
        lg.circle("fill", 0, 0, targetHeight * 0.46)
        lg.setColor(1, 1, 1, 0.24)
        lg.circle("fill", 0, 0, targetHeight * 0.34)
        -- Orbiting mini sparkles
        for i = 1, 4 do
            local a = t * 1.5 + i * math.pi * 0.5
            local sx = math.cos(a) * targetHeight * 0.42
            local sy = math.sin(a) * targetHeight * 0.30
            UI.drawStar(sx, sy, 8, 3.5, { 1, 0.94, 0.52, 0.9 }, a)
        end
    else
        lg.setColor(1.0, 0.78, 0.88, 0.18)
        lg.circle("fill", 0, 10, targetHeight * 0.38)
    end

    if img then
        local iw, ih = img:getDimensions()
        local scale = (targetHeight / ih) * breathe
        lg.setColor(1, 1, 1, 1)
        lg.draw(img, 0, 0, 0, scale, scale, iw / 2, ih / 2)
    else
        lg.setColor(form.dressMain)
        lg.circle("fill", 0, 0, targetHeight * 0.3)
    end

    lg.pop()
end

return M
