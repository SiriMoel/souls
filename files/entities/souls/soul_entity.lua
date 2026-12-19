dofile_once("mods/souls/files/scripts/souls.lua")

local this = GetUpdatedEntityID()

local x, y, r = EntityGetTransform(this)

local frame = GameGetFrameNum()

local comp_sprite = EntityGetFirstComponentIncludingDisabled(this, "SpriteComponent")
local alpha = 0.7 + 0.2 * math.sin(frame / 20)
ComponentSetValue2(comp_sprite, "alpha", alpha)

local comp_frame_created = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "frame_created")
local frame_created = ComponentGetValue2(comp_frame_created, "value_int")
local frame_now = GameGetFrameNum()

if EntityHasTag(this, "souls_gate_shop_item") then
    ComponentSetValue2(comp_frame_created, "value_int", frame_now)
    return
end

if frame_now > frame_created + 7200 then
    EntityKill(this)
end

local comp_speed = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "speed")
local speed = ComponentGetValue2(comp_speed, "value_float")

local collectors
local targets
local collect_dist = 7

local min_speed = 0.3
local normal_speed = 1.0
local max_speed = 2.5
local speed_inc = 0.02

local stop_dist = 10

local a = -math.pi / 2

if EntityHasTag(this, "souls_boss_soul") then
    max_speed = 1.0
end

--- !!! move !!!

if frame_now <= frame_created + 30 then
    local up = (frame_now - frame_created) / 30
    speed = normal_speed * math.sin(math.pi * up)
    if RaytraceSurfaces(x, y, x + stop_dist * math.cos(a), y + stop_dist * math.sin(a)) then
        speed = speed - 10 * speed_inc
    elseif RaytraceSurfaces(x, y, x + 5 * math.cos(a), y + 5 * math.sin(a)) then
        speed = min_speed
    end
else
    collectors = EntityGetInRadiusWithTag(x, y, 300, "souls_collector_good") or {}
    if #collectors > 0 then
        local target = EntityGetClosestWithTag(x, y, "souls_collector_good") --collectors[1]

        local t_x, t_y = EntityGetTransform(target)

        if RaytraceSurfaces(x, y, t_x, t_y) then
            speed = speed - speed_inc
        else
            speed = speed + 5 * speed_inc
        end

        local dist_x = t_x - x
        local dist_y = t_y - y
        
        local dist_xy = math.sqrt(dist_x*dist_x + dist_y*dist_y)

        a = math.atan2(dist_y, dist_x)
    else
        targets = EntityGetInRadiusWithTag(x, y, 230, "player_unit") or {}
        if #targets > 0 then
            local player = targets[1]

            local inc_n = 3

            local masks = EntityGetAllChildren(player, "souls_mask_entity") or {}
            if #masks > 0 then
                collect_dist = collect_dist + 73
                inc_n = 5
                min_speed = min_speed * 3
                max_speed = max_speed * 2
            end

            local p_x, p_y = EntityGetTransform(player)
            p_y = p_y - 5

            if #masks == 0 and RaytraceSurfaces(x, y, p_x, p_y) then
                speed = speed - speed_inc
            else
                speed = speed + inc_n * speed_inc
            end

            local dist_x = p_x - x
            local dist_y = p_y - y

            local dist_xy = math.sqrt(dist_x*dist_x + dist_y*dist_y)

            a = math.atan2(dist_y, dist_x)
        else
            speed = math.max(speed - 5 * speed_inc, 0)
        end
    end
end

local gnomes = EntityGetInRadiusWithTag(x, y, 130, "souls_gnome") or {}
max_speed = math.max(max_speed - 0.35 * #gnomes, min_speed * 0.5)

speed = math.min(speed, max_speed)
speed = math.max(speed, min_speed)

ComponentSetValue2(comp_speed, "value_float", speed)

local new_x = x + speed * math.cos(a)
local new_y = y + speed * math.sin(a)

EntityApplyTransform(this, new_x, new_y)

--- !!! collect !!!

if collectors ~= nil then
    local t = EntityGetInRadiusWithTag(x, y, collect_dist + 8, "souls_collector_good") or {}
    if #t > 0 then
        local player = EntityGetWithTag("player_unit")[1]
        local comp_soul = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "soul")
        local soul = ComponentGetValue2(comp_soul, "value_string")
        local amt = 1
        SetRandomSeed(x + this + GameGetFrameNum(), y)
        if Random(1, 5) == 3 then
            amt = 2
        end
        if amt == 1 then
            SoulsPrint("You have acquired a " .. SoulNameCheck(soul) .. " soul!", "say_soul")
        else
            SoulsPrint("You have acquired " .. amt .. " " .. SoulNameCheck(soul) .. " souls!", "say_soul")
        end
        EditSoulCounts({[soul] = amt}, player)
        local on_reap_comps = EntityGetComponent(player, "LuaComponent", "souls_execute_on_reap") or {}
        if #on_reap_comps > 0 then
            for i = 1, #on_reap_comps do
                local comp_on_reap = on_reap_comps[i]
                dofile_once(ComponentGetValue2(comp_on_reap, "script_source_file")).on_reap(player, amt)
            end
        end
        EntityKill(this)
    end
end

if targets ~= nil then
    local t = EntityGetInRadiusWithTag(x, y, collect_dist, "player_unit") or {}
    if #t > 0 then
        local player = targets[1]
        local comp_soul = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "soul")
        if comp_soul ~= nil then
            local soul = ComponentGetValue2(comp_soul, "value_string")
            SoulsPrint("You have acquired a " .. SoulNameCheck(soul) .. " soul!", "say_soul")
            EditSoulCounts({[soul] = 1}, player)
            local on_reap_comps = EntityGetComponent(player, "LuaComponent", "souls_execute_on_reap") or {}
            if #on_reap_comps > 0 then
                for i = 1, #on_reap_comps do
                    local comp_on_reap = on_reap_comps[i]
                    dofile_once(ComponentGetValue2(comp_on_reap, "script_source_file")).on_reap(player, 1)
                end
            end
            EntityKill(this)
        end
    end
end