local this = GetUpdatedEntityID()

local x, y, r, scale_x, scale_y = EntityGetTransform(this)

local comp_vel = EntityGetFirstComponentIncludingDisabled(this, "VelocityComponent")
local vel_x, vel_y = GameGetVelocityCompVelocity(this)

local comp_vel_x_prev = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "vel_x_prev")
local vel_x_prev = ComponentGetValue2(comp_vel_x_prev, "value_float")
local comp_vel_y_prev = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "vel_y_prev")
local vel_y_prev = ComponentGetValue2(comp_vel_y_prev, "value_float")

local comp_target = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "target")
local target = ComponentGetValue2(comp_target, "value_int")

if not EntityGetIsAlive(target) or (not EntityHasTag(target, "souls_soul") and not EntityHasTag(target, "player_unit")) then
    target = -1
end

local frame_now = GameGetFrameNum()
SetRandomSeed(x + frame_now + this, y)

if target ~= -1 then
    local target_x, target_y = EntityGetTransform(target)
    target_x = target_x + Random(-3, 3)
    target_y = target_y + Random(-3, 3)

    local dist_x = target_x - x
    local dist_y = target_y - y
    local dist = math.sqrt(dist_x ^ 2 + dist_y ^ 2)
    local a = math.atan2(dist_y, dist_x)

    local jump_power = 400 -- <400 and they miss the souls :/
    if EntityHasTag(target, "player_unit") then
        jump_power = 160
    end

    if dist <= 300 then
        if (math.floor(math.abs(vel_y) * 0.2 + 0.5) == 0) and (math.floor(math.abs(vel_y) * 0.2 + 0.5) ~= 0) then
            GamePlayAnimation(this, "jump_end", 10, "gnome", 9)
        elseif math.abs(vel_x) <= 5 then
            GamePlaySound("data/audio/Desktop/animals.bank", "animals/skullrat/jump", x, y)
            local add_x = math.cos(a) * jump_power
            local add_y = math.min(math.sin(a) * jump_power, 0) - 20
            vel_x = vel_x + add_x
            vel_y = vel_y + add_y
            ComponentSetValue2(comp_vel, "mVelocity", vel_x, vel_y)
            GamePlayAnimation(this, "jump", 10)
        elseif vel_y >= 5 then
            GamePlayAnimation(this, "fall_down", 9)
        elseif vel_y <= -5 then
            GamePlayAnimation(this, "fall_up", 9)
        end
    else
        target = -1
    end
else
    GamePlayAnimation(this, "gnome", 9)
end

if target == -1 or EntityHasTag(target, "player_unit") then
    local targets = EntityGetInRadiusWithTag(x, y, 280, "souls_soul") or {}
    if #targets > 0 then
        for i = 1, #targets do
            local t = targets[i]
            if not EntityHasTag(t, "souls_void_soul") then
                target = t
                break
            end
        end
    else
       GamePlayAnimation(this, "look", 10, "gnome", 9)
    end
end

if target == -1 then
    local gnomes = EntityGetInRadiusWithTag(x, y, 160, "souls_gnome") or {}
    if #gnomes >= 5 then
        local targets = EntityGetInRadiusWithTag(x, y, 220, "player_unit") or {}
        if #targets > 0 then
            local t = targets[1]
            local t_x, t_y = EntityGetTransform(t)
            if not RaytraceSurfaces(x, y - 2, t_x, t_y - 4) then
                target = t
            end
        end
    elseif EntityHasTag(target, "player_unit") then
        target = -1
    end
end

if math.abs(vel_y_prev) >= 35 and math.abs(vel_x_prev) >= 20 then
    local looking = math.atan2(vel_y_prev, vel_x_prev)
    local diff = looking - r
    r = r + diff * 0.02
else
    r = r - r * 0.02
end

if RaytraceSurfaces(x, y, x, y - 3) or RaytraceSurfaces(x - 1, y - 1, x + 1, y - 1) then
    local found_x, found_y = FindFreePositionForBody(x, y, vel_x, vel_y, 4)
    x = found_x
    y = found_y
    --target = -1
end

EntitySetTransform(this, x, y, r, scale_x, scale_y)

ComponentSetValue2(comp_vel_x_prev, "value_float", vel_x)
ComponentSetValue2(comp_vel_y_prev, "value_float", vel_y)

ComponentSetValue2(comp_target, "value_int", target)