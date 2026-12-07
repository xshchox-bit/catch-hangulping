-- Magical Particle Effects (Confetti, Hearts, Sparkles, Transformation Circles)
local UI = require("src.ui")

local M = {}

local particles = {}

local PALETTE = {
    { 1.00, 0.36, 0.62 },
    { 1.00, 0.74, 0.22 },
    { 0.32, 0.72, 1.00 },
    { 0.25, 0.84, 0.62 },
    { 0.66, 0.50, 1.00 },
    { 1.00, 0.90, 0.42 }
}

function M.clear()
    particles = {}
end

function M.burst(x, y, count, kind)
    count = count or 36
    kind = kind or "confetti"
    for i = 1, count do
        local angle = love.math.random() * math.pi * 2
        local speed = 90 + love.math.random() * 280
        local col = PALETTE[love.math.random(1, #PALETTE)]
        table.insert(particles, {
            x = x,
            y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed - (kind == "confetti" and 140 or 40),
            gravity = kind == "confetti" and 360 or 40,
            size = 6 + love.math.random() * 8,
            rot = love.math.random() * math.pi * 2,
            vrot = (love.math.random() - 0.5) * 8,
            life = 0.8 + love.math.random() * 0.7,
            maxLife = 1.4,
            color = col,
            kind = kind
        })
    end
end

function M.spawnSparkle(x, y, color)
    table.insert(particles, {
        x = x + (love.math.random() - 0.5) * 14,
        y = y + (love.math.random() - 0.5) * 14,
        vx = (love.math.random() - 0.5) * 35,
        vy = -25 - love.math.random() * 35,
        gravity = 0,
        size = 5 + love.math.random() * 5,
        rot = 0,
        vrot = 3,
        life = 0.45 + love.math.random() * 0.25,
        maxLife = 0.7,
        color = color or { 1.0, 0.88, 0.35 },
        kind = "star"
    })
end

function M.update(dt)
    for i = #particles, 1, -1 do
        local p = particles[i]
        p.life = p.life - dt
        if p.life <= 0 then
            table.remove(particles, i)
        else
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.vy = p.vy + p.gravity * dt
            p.rot = p.rot + p.vrot * dt
        end
    end
end

function M.draw()
    local lg = love.graphics
    for _, p in ipairs(particles) do
        local a = math.max(0, math.min(1, p.life / (p.maxLife * 0.5)))
        local col = { p.color[1], p.color[2], p.color[3], a }
        if p.kind == "heart" then
            UI.drawHeart(p.x, p.y, p.size, col)
        elseif p.kind == "star" then
            UI.drawStar(p.x, p.y, p.size, p.size * 0.45, col, p.rot)
        else
            lg.push()
            lg.translate(p.x, p.y)
            lg.rotate(p.rot)
            lg.setColor(col)
            lg.rectangle("fill", -p.size * 0.6, -p.size * 0.35, p.size * 1.2, p.size * 0.7, 2, 2)
            lg.pop()
        end
    end
end

function M.drawMagicCircle(cx, cy, radius, t, color)
    local lg = love.graphics
    local c = color or { 1.0, 0.5, 0.78 }
    lg.push()
    lg.translate(cx, cy)

    -- Outer glowing ring
    lg.setColor(c[1], c[2], c[3], 0.16)
    lg.circle("fill", 0, 0, radius)

    lg.rotate(t * 0.8)
    lg.setLineWidth(4)
    lg.setColor(c[1], c[2], c[3], 0.75)
    lg.circle("line", 0, 0, radius)
    lg.circle("line", 0, 0, radius * 0.82)

    -- 8 orbiting stars around circle
    for i = 1, 8 do
        local a = (i / 8) * math.pi * 2
        UI.drawStar(math.cos(a) * radius * 0.91, math.sin(a) * radius * 0.91, 10, 4.5, { 1, 0.94, 0.55, 0.95 }, a)
    end

    -- Counter-rotating inner star polygon
    lg.rotate(-t * 1.6)
    lg.setLineWidth(2.5)
    lg.setColor(1, 1, 1, 0.85)
    for i = 0, 5 do
        local a1 = i * math.pi / 3
        local a2 = (i + 2) * math.pi / 3
        lg.line(
            math.cos(a1) * radius * 0.78, math.sin(a1) * radius * 0.78,
            math.cos(a2) * radius * 0.78, math.sin(a2) * radius * 0.78
        )
    end

    lg.setLineWidth(1)
    lg.pop()
end

return M
