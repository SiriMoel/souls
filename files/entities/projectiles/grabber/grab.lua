dofile_once("data/scripts/lib/utilities.lua")

local this = GetUpdatedEntityID()
local x, y = EntityGetTransform(this)

local targets = EntityGetInRadiusWithTag(x, y, 150, "souls_soul") or {}
if #targets > 0 then
    local target = targets[1]
    local t_x, t_y = EntityGetTransform(target)

    local a = math.atan2(t_y - y, t_x - x)

    local vel = 350
    local vel_x = vel * math.cos(a)
    local vel_y = vel * math.sin(a)

    shoot_projectile_from_projectile(this, "mods/souls/files/entities/projectiles/grabber/hand.xml", x, y, vel_x, vel_y)
end