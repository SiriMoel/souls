dofile_once("mods/souls/files/scripts/souls.lua")

local this = GetUpdatedEntityID()
local x, y = EntityGetTransform(this)

if EntityHasTag(this, "souls_gate_shop_item") then return end

local targets2 = EntityGetInRadiusWithTag(x, y, 9, "souls_collector_good")
if #targets2 > 0 then
    local target = targets2[1]
    local comp_soul = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "soul")
    if comp_soul ~= nil then
        local player = EntityGetWithTag("player_unit")[1]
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

local targets = EntityGetInRadiusWithTag(x, y, 7, "player_unit")
if #targets > 0 then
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