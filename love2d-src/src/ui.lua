-- UI Helpers, Fonts, Pastel Palette & Hit-Testing

local M = {}

M.W = 1024
M.H = 768

M.COLORS = {
    bgCream    = { 1.00, 0.96, 0.98 },
    white      = { 1.00, 1.00, 1.00 },
    ink        = { 0.24, 0.16, 0.29 },
    inkSoft    = { 0.44, 0.36, 0.50 },
    pink       = { 1.00, 0.36, 0.62 },
    pinkDark   = { 0.90, 0.22, 0.50 },
    pinkSoft   = { 1.00, 0.90, 0.95 },
    pinkBorder = { 1.00, 0.76, 0.87 },
    sky        = { 0.30, 0.70, 1.00 },
    skyDark    = { 0.16, 0.55, 0.90 },
    skySoft    = { 0.90, 0.96, 1.00 },
    mint       = { 0.24, 0.82, 0.61 },
    mintSoft   = { 0.89, 0.99, 0.95 },
    yellow     = { 1.00, 0.72, 0.19 },
    yellowSoft = { 1.00, 0.96, 0.84 },
    lavender   = { 0.61, 0.48, 1.00 },
    lavSoft    = { 0.94, 0.92, 1.00 }
}

M.fonts = {}

function M.initFonts()
    local fontPath = "assets/fonts/NanumSquareRoundB.ttf"
    local hasFont = love.filesystem.getInfo(fontPath) ~= nil
    local function make(size)
        if hasFont then
            return love.graphics.newFont(fontPath, size)
        end
        return love.graphics.newFont(size)
    end

    M.fonts.xs    = make(14)
    M.fonts.sm    = make(18)
    M.fonts.md    = make(22)
    M.fonts.lg    = make(28)
    M.fonts.xl    = make(38)
    M.fonts.tile  = make(48)
    M.fonts.huge  = make(72)
    M.fonts.trace1 = make(250)
    M.fonts.trace2 = make(155)
    M.fonts.trace3 = make(112)
end

function M.hit(x, y, rect)
    return rect and x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

function M.drawBackground(t, auraColor)
    local lg = love.graphics
    lg.clear(M.COLORS.bgCream)

    -- Soft pastel floating blobs
    local c = auraColor or M.COLORS.pink
    lg.setColor(c[1], c[2], c[3], 0.14)
    lg.circle("fill", 130 + math.sin(t * 0.6) * 20, 140 + math.cos(t * 0.5) * 14, 170)

    lg.setColor(0.65, 0.88, 1.0, 0.22)
    lg.circle("fill", 900 + math.cos(t * 0.5) * 22, 180 + math.sin(t * 0.7) * 16, 190)

    lg.setColor(1.0, 0.92, 0.64, 0.20)
    lg.circle("fill", 520 + math.sin(t * 0.4) * 30, 710, 220)
end

function M.drawCard(x, y, w, h, radius, fillColor, borderColor, borderWidth)
    local lg = love.graphics
    radius = radius or 24
    -- Soft drop shadow
    lg.setColor(0.35, 0.20, 0.45, 0.08)
    lg.rectangle("fill", x, y + 6, w, h, radius, radius)

    lg.setColor(fillColor or M.COLORS.white)
    lg.rectangle("fill", x, y, w, h, radius, radius)

    if borderColor then
        lg.setLineWidth(borderWidth or 3)
        lg.setColor(borderColor)
        lg.rectangle("line", x, y, w, h, radius, radius)
        lg.setLineWidth(1)
    end
end

function M.drawButton(rect, label, bgColor, textColor, font, borderColor)
    local lg = love.graphics
    local r = rect.r or 18
    -- 3D candy shadow
    lg.setColor(bgColor[1] * 0.72, bgColor[2] * 0.72, bgColor[3] * 0.72, 0.95)
    lg.rectangle("fill", rect.x, rect.y + 5, rect.w, rect.h, r, r)

    lg.setColor(bgColor)
    lg.rectangle("fill", rect.x, rect.y, rect.w, rect.h, r, r)

    if borderColor then
        lg.setLineWidth(2.5)
        lg.setColor(borderColor)
        lg.rectangle("line", rect.x, rect.y, rect.w, rect.h, r, r)
        lg.setLineWidth(1)
    end

    -- Subtle top gloss
    lg.setColor(1, 1, 1, 0.22)
    lg.rectangle("fill", rect.x + 8, rect.y + 5, rect.w - 16, rect.h * 0.32, r * 0.6, r * 0.6)

    lg.setFont(font or M.fonts.md)
    lg.setColor(textColor or M.COLORS.white)
    local fh = (font or M.fonts.md):getHeight()
    lg.printf(label, rect.x + 6, rect.y + (rect.h - fh) / 2, rect.w - 12, "center")
end

function M.drawHeart(cx, cy, size, color)
    local lg = love.graphics
    lg.push()
    lg.translate(cx, cy)
    lg.setColor(color)
    local s = size
    lg.circle("fill", -s * 0.34, -s * 0.18, s * 0.38)
    lg.circle("fill",  s * 0.34, -s * 0.18, s * 0.38)
    lg.polygon("fill", -s * 0.68, -s * 0.04, s * 0.68, -s * 0.04, 0, s * 0.76)
    lg.pop()
end

function M.drawStar(cx, cy, rOuter, rInner, color, rot)
    local lg = love.graphics
    local pts = {}
    rot = rot or -math.pi / 2
    for i = 0, 9 do
        local r = (i % 2 == 0) and rOuter or rInner
        local a = rot + i * math.pi / 5
        table.insert(pts, cx + math.cos(a) * r)
        table.insert(pts, cy + math.sin(a) * r)
    end
    lg.setColor(color)
    lg.polygon("fill", pts)
end

return M
