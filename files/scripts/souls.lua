dofile_once("mods/souls/files/scripts/utils.lua")
dofile_once("mods/souls/files/scripts/soul_types.lua")
dofile_once("mods/souls/files/scripts/reapers.lua")

function SoulsInit(player)
    local soul_types = GetSoulTypes()
    for i, v in ipairs(soul_types) do
        EntityAddComponent2(player, "VariableStorageComponent", {
            _tags="souls_count,soulcount_" .. v,
            name=v,
            value_int=0,
        })
    end
    EntityAddComponent2(player, "VariableStorageComponent", {
        _tags="souls_used_total",
        name="souls_used_total",
        value_int=0,
    })
end

function SoulsPrint(text, setting)
    local settings = {
        ["say_soul"] = GlobalsGetValue("souls.say_soul", "true"),
        ["say_used"] = GlobalsGetValue("souls.say_used", "true"),
        --["say_consumed_soul"] = GlobalsGetValue("souls.say_consumed_soul", "true"),
        ["say_not_enough"] = GlobalsGetValue("souls.say_not_enough", "true"),
    }
    if setting ~= nil and settings[setting] ~= "true" then return end
    GamePrint(text)
end

function SoulsPrintImportant(title, description, decoration)
    local decorations = {
        ["souls"] = "mods/souls/files/ui_gfx/decoration_souls.png",
        ["boss"] = "mods/souls/files/ui_gfx/decoration_boss.png",
        ["void"] = "mods/souls/files/ui_gfx/decoration_void.png",
        ["divine"] = "mods/souls/files/ui_gfx/decoration_divine.png",
    }
    local dec = decoration ~= nil and decorations[decoration]
    GamePrintImportant(title, description, dec or decorations["souls"])
end

function SoulCounts(player)
    player = player or EntityGetWithTag("player_unit")[1]
    local counts = {
        total = 0,
        total_boss = 0,
    }
    local divine = EntityHasTag(player, "souls_divine")
    local soul_types = GetSoulTypes()
    for i, soul in ipairs(soul_types) do
        local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. soul)
        if comp ~= nil then
            local amt = ComponentGetValue2(comp, "value_int")
            if divine and soul ~= "boss" then amt = 99 end
            counts[soul] = amt
            if soul ~= "boss" then
                counts["total"] = counts["total"] + amt
            end
            counts["total_boss"] = counts["total_boss"] + amt
        end
    end
    return counts
end

function SoulCount(soul, player)
    player = player or EntityGetWithTag("player_unit")[1]
    if soul == "total" or soul == "total_boss" then
        local counts = SoulCounts(player)
        return counts[soul]
    else
        local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. soul)
        if comp ~= nil then
            local divine = EntityHasTag(player, "souls_divine")
            local amt = ComponentGetValue2(comp, "value_int")
            if divine and soul ~= "boss" then amt = 99 end
            return amt
        end
    end
    return 0
end

function EditSoulCounts(counts, player)
    player = player or EntityGetWithTag("player_unit")[1]
    local comps = EntityGetComponentIncludingDisabled(player, "VariableStorageComponent", "souls_shifted") or {}
    if #comps > 0 then
        for i = 1, #comps do
            local comp = comps[i]
            local shifted = ComponentGetValue2(comp, "name")
            local to = ComponentGetValue2(comp, "value_string")
            if counts[tostring(shifted)] ~= nil then
                local amt = counts[tostring(shifted)]
                counts[to] = (counts[to] or 0) + amt
                counts[tostring(shifted)] = nil
            end
        end
    end
    for soul, amt in pairs(counts) do
        local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. tostring(soul))
        if comp ~= nil then
            local soul_count = ComponentGetValue2(comp, "value_int")
            soul_count = soul_count + amt
            ComponentSetValue2(comp, "value_int", soul_count)
        end
    end
end

function WandSoulType(wand)
    local soul_types, all_soul_types = GetSoulTypes()
    local comp = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "souls_wand_soul_type")
    comp = comp or EntityAddComponent2(wand, "VariableStorageComponent", {
        _tags="souls_wand_soul_type",
        name="souls_wand_soul_type",
        value_int=0
    })
    local val = ComponentGetValue2(comp, "value_int")
    return (val ~= 0 and (soul_types[val] or all_soul_types[val])) or "any"
end

function SpellUseSouls(caster, n) -- "spell" is used very loosely (im lazy so half the mod uses this function)
    if not EntityHasTag(caster, "player_unit") then
        --print("Souls: SpellUseSouls() THAT IS NOT THE PLAYER!!!")
        return false
    end
    local success = false
    local soul_used
    local comp = EntityGetFirstComponentIncludingDisabled(caster, "Inventory2Component")
    local divine = EntityHasTag(caster, "souls_divine")
	if comp ~= nil then
		local wand = ComponentGetValue2(comp, "mActiveItem")
        local soul = WandSoulType(wand)
        if soul == "any" then
            local counts = SoulCounts(caster)
            --GamePrint("total: " .. counts["total"])
            if counts["total"] >= n then
                local used_n = 0
                local used = {}
                while used_n < n do
                    for k,v in pairs(counts) do
                        if tostring(k) ~= "total" and tostring(k) ~= "total_boss" and tostring(k) ~= "boss" then
                            if v > 0 then
                                used[k] = (used[k] or 0) - 1
                                used_n = used_n + 1
                                counts[tostring(k)] = counts[tostring(k)] - 1
                                if n == 1 then
                                    soul_used = tostring(k)
                                    break
                                end
                            end
                        end
                    end
                end
                if not divine then
                    EditSoulCounts(used, caster)
                end
                success = true
            else
                success = false
            end
        else
            local count = SoulCount(soul, caster)
            if count >= n then
                if n == 1 then
                    soul_used = tostring(soul)
                end
                local used = {}
                used[soul] = -n
                if not divine then
                    EditSoulCounts(used, caster)
                end
                success = true
            else
                success = false
            end
        end
	end
    if success then
        local comp_used = EntityGetFirstComponentIncludingDisabled(caster, "VariableStorageComponent", "souls_used_total")
        if comp_used ~= nil then
            local amt_used = ComponentGetValue2(comp_used, "value_int")
            amt_used = amt_used + n
            ComponentSetValue2(comp_used, "value_int", amt_used)
        end
    end
    if divine then success = true end
    return success, soul_used
end

function ItemUseSouls(caster, item, n)
    if not EntityHasTag(caster, "player_unit") then return false end
    local success = false
    local soul_used
    local divine = EntityHasTag(caster, "souls_divine")
	if true then
        local soul = WandSoulType(item)
        if soul == "any" then
            local counts = SoulCounts(caster)
            if counts["total"] >= n then
                local used_n = 0
                local used = {}
                while used_n < n do
                    for k,v in pairs(counts) do
                        if tostring(k) ~= "total" and tostring(k) ~= "total_boss" and tostring(k) ~= "boss" then
                            if v > 0 then
                                used[k] = (used[k] or 0) - 1
                                used_n = used_n + 1
                                counts[tostring(k)] = counts[tostring(k)] - 1
                                if n == 1 then
                                    soul_used = tostring(k)
                                    break
                                end
                            end
                        end
                    end
                end
                if not divine then
                    EditSoulCounts(used, caster)
                end
                success = true
            else
                success = false
            end
        else
            local count = SoulCount(soul, caster)
            if count >= n then
                if n == 1 then
                    soul_used = tostring(soul)
                end
                local used = {}
                used[soul] = -n
                if not divine then
                    EditSoulCounts(used, caster)
                end
                success = true
            else
                success = false
            end
        end
	end
    if success then
        local comp_used = EntityGetFirstComponentIncludingDisabled(caster, "VariableStorageComponent", "souls_used_total")
        if comp_used ~= nil then
            local amt_used = ComponentGetValue2(comp_used, "value_int")
            amt_used = amt_used + n
            ComponentSetValue2(comp_used, "value_int", amt_used)
        end
    end
    if divine then success = true end
    return success, soul_used
end

function SpellUseSpecificSouls(caster, spell_souls)
    local success = true
    local divine = EntityHasTag(caster, "souls_divine")
    local total = 0
    local to_use = {}
    for soul, amt in pairs(spell_souls) do
        local count = SoulCount(soul, caster)
        if count >= amt then
            total = total + amt
            to_use[tostring(soul)] = -amt
        else
            success = false
            break
        end
    end
    if divine then success = true end
    if success then
        if not divine then EditSoulCounts(to_use, caster) end
        local comp_used = EntityGetFirstComponentIncludingDisabled(caster, "VariableStorageComponent", "souls_used_total")
        if comp_used ~= nil then
            local amt_used = ComponentGetValue2(comp_used, "value_int")
            amt_used = amt_used + total
            ComponentSetValue2(comp_used, "value_int", amt_used)
        end
    end
    return success
end

function GetEntitySoulType(entity)
    local soul = "friendly"
    local herd
    local comp_force = EntityGetFirstComponentIncludingDisabled(entity, "VariableStorageComponent", "souls_force_soul_type")
    if comp_force ~= nil then
        local soul_ = ComponentGetValue2(comp_force, "value_string")
        if soul_ == "random" then
            local soul_types = GetSoulTypes()
            soul = soul_types[Random(1, #soul_types - 2)]
        else
            soul = soul_
        end
    else
        local comp = EntityGetFirstComponentIncludingDisabled(entity, "GenomeDataComponent")
        if comp ~= nil then
            local herd_id_number = ComponentGetValue2(comp, "herd_id")
            local herd_id = HerdIdToString(herd_id_number)
            herd = herd_id
            local soul_ = souls_genomes[herd_id] or herd_id
            if soul_names[soul_] ~= nil then
                soul = soul_
            end 
        end
        if EntityHasTag(entity, "souls_boss") then
            soul = "boss"
        end
    end
    local player = EntityGetWithTag("player_unit") or {}
    if #player > 0 then
        player = player[1]
        local comps = EntityGetComponentIncludingDisabled(player, "VariableStorageComponent", "souls_shifted") or {}
        if #comps > 0 then
            for i = 1, #comps do
                local comp = comps[i]
                local shifted = ComponentGetValue2(comp, "name")
                local to = ComponentGetValue2(comp, "value_string")
                if shifted == soul then
                    soul = to
                end
            end
        end
    end
    return soul, herd
end

function AcquireManySouls(player)
    local souls = {}
    for _, soul in ipairs(soul_types) do
        souls[soul] = 30
    end
    EditSoulCounts(souls, player)
end

function SoulsDeath(this, entity_thats_responsible)
    local x, y = EntityGetTransform(this)
    SetRandomSeed(x, y + this)
    local soul_count = 0
    local souls = {}
    local reapers = EntityGetAllChildren(this, "souls_reaper") or {}
    if #reapers > 0 then
        for _, reaper in ipairs(reapers) do
            local rcomp = EntityGetFirstComponentIncludingDisabled(reaper, "VariableStorageComponent", "souls_reaper")
            if rcomp ~= nil then
                local soul = "friendly"
                local c_soul = ComponentGetValue2(rcomp, "name")
                local c_amt = ComponentGetValue2(rcomp, "value_int")

                if souls_reapers[c_soul] ~= nil then
                    soul_count, souls = souls_reapers[c_soul](this, reapers, c_soul, c_amt, soul_count, souls)
                elseif soul_names[c_soul] ~= nil then
                    soul = c_soul
                    souls[soul] = (souls[soul] or 0) + c_amt
                end
            end
        end
    end
    if soul_count == 0 then
        if Random(1, 4) == 1 then
            soul_count = soul_count + 1
        end
    end
    if EntityHasTag(entity_thats_responsible, "souls_reap_for_player") then
        local player = EntityGetWithTag("player_unit") or {}
        if #player > 0 then
            player = player[1]
            local comp_reap_better = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "souls_reap_better")
            if comp_reap_better ~= nil then
                soul_count = soul_count + ComponentGetValue2(comp_reap_better, "value_int")
            end
            local effect_absinthe = EntityGetAllChildren(player, "souls_effect_extra_soul") or {}
            if #effect_absinthe > 0 then
                soul_count = soul_count + 1
            end
        end
    end
    if soul_count > 0 then
        local soul_type, herd_id = GetEntitySoulType(this)
        if herd_id ~= "robot" or soul_type == "boss" then
            souls[soul_type] = (souls[soul_type] or 0) + soul_count
        end
    end
    if next(souls) ~= nil then
        --[[if GameHasFlagRun("souls_cursed") then
            for soul, amt in pairs(souls) do
                souls[soul] = amt * 2
            end
        end]]
        if not EntityHasTag(this, "souls_soulless") then
            DontFearTheReaper(souls, this)
        end
    end
end

function SpawnSoulEntity(soul, x, y)
    local path = "mods/souls/files/entities/souls/" .. soul .. ".xml"
    local using_base = false
    if ModTextFileGetContent(path) == nil then
        path = "mods/souls/files/entities/souls/base_soul_entity.xml"
        using_base = true
    end
    local entity_soul = EntityLoad(path, x, y)
    if using_base then
        local comp_sprite = EntityGetFirstComponentIncludingDisabled(entity_soul, "SpriteComponent")
        ComponentSetValue2(comp_sprite, "rect_animation", soul .. "_a")
        EntityRefreshSprite(entity_soul, comp_sprite)
        local comp_soul = EntityGetFirstComponentIncludingDisabled(entity_soul, "VariableStorageComponent", "soul")
        ComponentSetValue2(comp_soul, "value_string", soul)
        local comp_part = EntityGetFirstComponentIncludingDisabled(entity_soul, "ParticleEmitterComponent")
        ComponentSetValue2(comp_part, "emitted_material_name", soul_sparks[soul])
    end
    return entity_soul
end

function DontFearTheReaper(souls, entity)
    local player = EntityGetWithTag("player_unit")[1]

    local comps = EntityGetComponentIncludingDisabled(player, "VariableStorageComponent", "souls_shifted") or {}
    local shifted_souls = {}
    if #comps > 0 then
        for i = 1, #comps do
            local comp = comps[i]
            local shifted = ComponentGetValue2(comp, "name")
            local to = ComponentGetValue2(comp, "value_string")
            table.insert(shifted_souls, {shifted, to})
        end
    end
    for _, v in ipairs(shifted_souls) do
        if souls[v[1]] ~= nil then
            souls[v[2]] = (souls[v[2]] or 0) + souls[v[1]]
            souls[v[1]] = nil
        end
    end

    if GlobalsGetValue("souls.collect_soul_from_entity", "true") == "true" then
        local x, y = EntityGetTransform(entity)
        
        for soul, amt in pairs(souls) do
            local dist = 2 * (amt - 1)
            for i = 1, amt do
                local soul_x = x + Random(-dist, dist)
                local soul_y = y + Random(-dist, 0)
                SpawnSoulEntity(soul, soul_x, soul_y)
            end
        end
    else
        local total = 0
        if GlobalsGetValue("souls.say_soul", "true") == "true" then
            local str = "You have acquired "
            local first = true
            for soul, amt in pairs(souls) do
                if first then
                    str = str .. amt .. " " .. GameTextGetTranslatedOrNot(soul_names[soul]) .. " soul" .. ((amt > 1 and "s") or "")
                    first = false
                else
                    str = str .. ", " .. amt .. " " .. GameTextGetTranslatedOrNot(soul_names[soul]) .. " soul" .. ((amt > 1 and "s") or "")
                end
                total = total + amt
            end
            str = str .. "!"
            GamePrint(str)
        else
            for soul, amt in pairs(souls) do
                total = total + amt
            end
        end
        EditSoulCounts(souls, player)
        local on_reap_comps = EntityGetComponent(player, "LuaComponent", "souls_execute_on_reap") or {}
        if #on_reap_comps > 0 then
            for i = 1, #on_reap_comps do
                local comp_on_reap = on_reap_comps[i]
                dofile_once(ComponentGetValue2(comp_on_reap, "script_source_file")).on_reap(player, total)
            end
        end
    end
end

function LoseSouls(player, n, not_boss)
    not_boss = not_boss or false
    local counts = SoulCounts(player)
    if (not_boss and counts["total"] >= n) or (not not_boss and counts["total_boss"] >= n) then
        local used_n = 0
        local used = {}
        while used_n < n do
            for k,v in pairs(counts) do
                if tostring(k) ~= "total" and tostring(k) ~= "total_boss" and ((not_boss and tostring(k) ~= "boss") or not not_boss) then
                    if v > 0 then
                        used[k] = (used[k] or 0) - 1
                        used_n = used_n + 1
                        counts[tostring(k)] = counts[tostring(k)] - 1
                    end
                end
            end
        end
        EditSoulCounts(used, player)
    end
end

function SoulNameCheck(string)
    local str = string
    local player = EntityGetWithTag("player_unit")[1]
    local comps = EntityGetComponentIncludingDisabled(player, "VariableStorageComponent", "souls_shifted") or {}
    if #comps > 0 then
        for i = 1, #comps do
            local comp = comps[i]
            local shifted = ComponentGetValue2(comp, "name")
            local to = ComponentGetValue2(comp, "value_string")
            if shifted == string then
                str = to
            end
        end
    end
    return GameTextGetTranslatedOrNot(soul_names[str]) or string
end

--- !!! old souls functions below !!!
-- i wonder if the mod would explode if i just deleted everything below

-- Adds souls, provide type and amount
function AddSouls(type, amount)
    local player = GetPlayer()
    local x, y = EntityGetTransform(player)
    local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. type)
    if comp == nil then return end
    local amt = ComponentGetValue2(comp, "value_int")
    if amt == -1 then return end
    ComponentSetValue2(comp, "value_int", amt + amount)
end

-- Removes a single soul
function RemoveSoul(type)
    local player = GetPlayer()
    local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. type) or 0
    --local comp2 = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "souls_used") or 0
    local amt = ComponentGetValue2(comp, "value_int")
    --local amt2 = ComponentGetValue2(comp2, "value_int")
    if amt == -1 then return end
    ComponentSetValue2(comp, "value_int", amt - 1)
    --ComponentSetValue2(comp2, "value_int", amt2 + 1)
end

-- Gets the amount of souls of a specific type, or "all" for all souls
---@return number
---@return boolean
function GetSoulsCount(type)
    local player = GetPlayer()
    local count = 0
    local inf = false
    if type == "all" or type == "0" then
        for i,v in ipairs(soul_types) do
            local amount = ComponentGetValue2(EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. v) or 0, "value_int") or 0
            if amount == -1 then
                amount = 99
                inf = true
            end
            count = count + amount
        end
    else
        count = ComponentGetValue2(EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. type) or 0, "value_int")
    end
    if count == -1 then return 99, true end
    return count, inf
end

--[[function GetSoulsConsumed()
    local player = GetPlayer()
    local comp = EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "souls_used") or 0
    local amt = ComponentGetValue2(comp, "value_int")
    return amt
end]]

function GetSoulsCountTrue(type) -- probably unecessary
    local player = GetPlayer()
    local count = 0
    local inf = false
    if type == "all" then
        for i,v in ipairs(soul_types) do
            local amount = ComponentGetValue2(EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. v) or 0, "value_int") or 0
            if amount == -1 then
                count = -1
                inf = true
                break
            end
            count = count + amount
        end
    else
        count = ComponentGetValue2(EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. type) or 0, "value_int")
    end
    return count, inf
end

function SetSoulsCount(type, count)
    local player = GetPlayer()
    ComponentSetValue2(EntityGetFirstComponentIncludingDisabled(player, "VariableStorageComponent", "soulcount_" .. type) or 0, "value_int", count)
end

-- Gets a random soul
function GetRandomSoul(includeboss)
    local whichtype = ""
    local whichtypes = {}
    for i,soul in ipairs(soul_types) do
        if GetSoulsCount(soul) > 0 then
            if not includeboss then
                if soul ~= "boss" then
                    table.insert(whichtypes, soul)
                end
            else
                table.insert(whichtypes, soul)
            end
        end
    end
    if #whichtypes > 0 then
        whichtype = whichtypes[math.random(1, #whichtypes)]
    end
    return whichtype
end

-- GetRandomSoul() but for wands, used incase the wand is meant to only consume a specific soul type
function GetRandomSoulForWand(wand)
    local which_soul = "0"
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type")
    if comp_whichsoul == nil then
        comp_whichsoul = EntityAddComponent2(wand, "VariableStorageComponent", {
            _tags="which_soul_type",
            name="which_soul_type",
            value_string="0",
        })
    end
    local comp_whichsoulnumber = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type_number")
    if comp_whichsoulnumber == nil then
        comp_whichsoulnumber = EntityAddComponent2(wand, "VariableStorageComponent", {
            _tags="which_soul_type_number",
            name="which_soul_type_number",
            value_int=1,
        })
    end
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type") or 0
    local whichsoul = ComponentGetValue2(comp_whichsoul, "value_string")
    which_soul = whichsoul
    if which_soul == "0" then
        if (GetSoulsCount("all") - GetSoulsCount("boss")) > 0 then
            which_soul = GetRandomSoul(false)
        else
            return "0"
        end
    end
    if GetSoulsCount(which_soul) > 0 then
        return which_soul
    else
        return "0"
    end
end

-- Does the provided wand use a specific soul type or can it use any soul?
function DoesWandUseSpecificSoul(wand)
    local which_soul = "0"
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type") or 0
    local whichsoul = ComponentGetValue2(comp_whichsoul, "value_string")
    which_soul = whichsoul
    if which_soul == "0" then
        return false
    else
        return true
    end
end

-- What soul type does the wand use? Returns "0" if the wand does not consume a specific soul type
function GetWandSoulType(wand)
    local which_soul = "0"
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type")
    if comp_whichsoul ~= nil then
        which_soul = ComponentGetValue2(comp_whichsoul, "value_string")
    end
    return which_soul
end

-- Gets a random soul type
function GetRandomSoulType(includeboss)
    local type = soul_types[math.random(1, #soul_types)]
    if includeboss then
        return type
    else
        if type == "boss" then
            type = "orcs"
        end
        return type
    end
end

-- Adds random souls
function AddRandomSouls(amount, includevoid)
    for i=1,amount do
        local type = ""
        if includevoid then
            type = soul_types[math.random(1,soultypes)]
        else
            type = soul_types[math.random(1,soultypes)]
            if type == "souls_void" then
                type = "orcs"
            end
        end
        AddSouls(type, 1)
    end
end

-- Removes random souls, does not include boss souls
function RemoveRandomSouls(amount)
    for i=1,amount do
        local soul = GetRandomSoul(false)
        while soul == "boss" do
            soul = GetRandomSoul(false)
        end
        RemoveSoul(soul)
    end
end

function ConvertHerdIdToSoul(herd_id)
    herd_id = souls_genomes[herd_id] or herd_id
    return herd_id
end

-- Tales' reap.lua but a function
function ReapSoul(entity, amount, random)
    local x, y = EntityGetTransform(entity)
    if #EntityGetInRadiusWithTag(x, y, 500, "player_unit") < 1 then return end
    local comp_genome = EntityGetFirstComponentIncludingDisabled(entity, "GenomeDataComponent")
    local herd_id_number = 0
    local herd_id = ""
    local herd_id_old = ""
    if comp_genome ~= nil then
        herd_id_number = ComponentGetValue2(comp_genome, "herd_id")
        herd_id = HerdIdToString(herd_id_number)
        herd_id_old = herd_id
    end
    local player = GetPlayer()
    local ok = false
    local boss = false
    herd_id = ConvertHerdIdToSoul(herd_id)
    local boss_names = {
        "$animal_maggot_tiny",
        "$animal_fish_giga",
        "$animal_boss_alchemist",
        "$animal_boss_centipede",
        "$animal_boss_ghost",
        "$animal_boss_limbs",
        "$animal_boss_meat",
        "$animal_boss_pit",
        "$animal_boss_robot",
        "$animal_islandspirit",
        "$animal_boss_wizard",
        "$animal_boss_dragon",
        "$animal_souls_boss_soul",
        "$enemy_apotheosis_boss_musical_ghost",
        "$enemy_apotheosis_boss_toxic_worm",
        "$creep_apotheosis_boss_fire_lukki_name",
        "$creep_apotheosis_boss_flesh_monster_name",
    }
    for i,v in ipairs(boss_names) do
        if EntityGetName(entity) == v then
            ok = true
            boss = true
        end
    end
    if EntityHasTag(entity, "boss") then
        boss = true
    end
    if table.contains(soul_types, herd_id) then
        ok = true
    end
    if table.contains(boss_names, EntityGetName(entity)) then
        ok = true
    end
    if ok then
        local frame = GameGetFrameNum()
        math.randomseed(x + frame, y + frame)
        if random == true then
            herd_id = GetRandomSoulType(false)
            if herd_id == "souls_void" then
                if math.random(1,10) == 2 then
                    herd_id = "souls_void"
                else
                    herd_id = herd_id_old
                end
            end
        end
        if boss == true then
            herd_id = "boss"
        end
        local canreap = true
        for i,v in ipairs(GameGetAllInventoryItems(player) or {}) do
            if EntityHasTag(v, "souls_deny_reap") then
                canreap = false
                break
            end
        end
        if not canreap then return end
        if EntityHasTag(player, "souls_reap_better") then
            if math.random(1, 4) == 2 then
                amount = amount * 2
                GamePrint("Reaped efficiently!")
            end
        end
        if tobool(GlobalsGetValue("souls.collect_soul_from_entity", "true")) then
            for i=1,amount do
                local entity_soul = EntityLoad("mods/souls/files/entities/souls/_soul.xml", x + math.random(-2, 2), y + math.random(-2, 2))
                local comp_sprite = EntityGetFirstComponentIncludingDisabled(entity_soul, "SpriteComponent")
                local comp_soul = EntityGetFirstComponentIncludingDisabled(entity_soul, "VariableStorageComponent", "soul")
                if comp_sprite ~= nil then
                    ComponentSetValue2(comp_sprite, "image_file", "mods/souls/files/entities/souls/sprites/soul_" .. herd_id .. ".xml")
                    EntityRefreshSprite(entity_soul, comp_sprite)
                end
                if comp_soul ~= nil then
                    ComponentSetValue2(comp_soul, "value_string", herd_id)
                end
            end
        else
            if tobool(GlobalsGetValue("souls.say_soul", "true")) == true then
                if amount == 1 then
                    GamePrint("You have acquired a " .. SoulNameCheck(herd_id) .. " soul!")
                else
                    GamePrint("You have acquired " .. amount .. " " .. SoulNameCheck(herd_id) .. " souls!")
                end
            end
            AddSouls(herd_id, amount)
            if EntityHasTag(player, "souls_anima_conduit") then
                local comp_damagemodel = EntityGetFirstComponentIncludingDisabled(player, "DamageModelComponent")
                if comp_damagemodel ~= nil then
                    local hp = ComponentGetValue2(comp_damagemodel, "hp")
                    local max_hp = ComponentGetValue2(comp_damagemodel, "max_hp")
                    -- heals 0.1% rounding up, stronger at lower max hp, weaker at higher max hp as you get more reaping spells
                    hp = hp + math.ceil((max_hp * 0.001))
                    if hp > max_hp then
                        hp = max_hp
                    end
                    ComponentSetValue2(comp_damagemodel, "hp", hp)
                end
            end
            if EntityHasTag(player, "souls_reap_bullet") then
                local comp_controls = EntityGetFirstComponentIncludingDisabled(player, "ControlsComponent")
                if comp_controls ~= nil then
                    local tx, ty = ComponentGetValue2(comp_controls, "mMousePosition")
                    local px, py = EntityGetTransform(player)
                    local vel_x = math.cos(0 - math.atan2(ty - py, tx - px)) * 1000.0
                    local vel_y = 0 - math.sin(0 - math.atan2(ty - py, tx - px)) * 1000.0
                    shoot_projectile(player, "data/entities/projectiles/deck/bullet_heavy.xml", px, py, vel_x, vel_y)
                end
            end
        end
    end
end

function GetRandomSoul2(x, y, frame)
    math.randomseed(x + frame, y + frame)
    local whichtype = "0"
    local whichtypes = {}
    for i=1,#soul_types do
        if GetSoulsCount(soul_types[i]) > 0 then
            table.insert(whichtypes, soul_types[i])
        end
    end
    if #whichtypes > 0 then
        whichtype = whichtypes[math.random(1, #whichtypes)]
    end
    return whichtype
end

function GetRandomSoulForWand2(wand, x, y, frame)
    math.randomseed(x + frame, y + frame)
    local which_soul = "0"
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type")
    if comp_whichsoul == nil then
        comp_whichsoul = EntityAddComponent2(wand, "VariableStorageComponent", {
            _tags="which_soul_type",
            name="which_soul_type",
            value_string="0",
        })
    end
    local comp_whichsoulnumber = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type_number")
    if comp_whichsoulnumber == nil then
        comp_whichsoulnumber = EntityAddComponent2(wand, "VariableStorageComponent", {
            _tags="which_soul_type_number",
            name="which_soul_type_number",
            value_int=1,
        })
    end
    local comp_whichsoul = EntityGetFirstComponentIncludingDisabled(wand, "VariableStorageComponent", "which_soul_type") or 0
    local whichsoul = ComponentGetValue2(comp_whichsoul, "value_string")
    which_soul = whichsoul
    if which_soul == "0" then
        if GetSoulsCount("all") > 0 then
            which_soul = GetRandomSoul2(x, y, frame)
        else
            return "0"
        end
    end
    if GetSoulsCount(which_soul) > 0 then
        return which_soul
    else
        return "0"
    end
end

function GenerateSoulShopItem(x, y, biomeid_) -- i think this is adapted from a nolla func
    dofile("data/scripts/gun/gun_actions.lua")
    local biomes = {
		[1] = 0,
		[2] = 0,
		[3] = 0,
		[4] = 1,
		[5] = 1,
		[6] = 1,
		[7] = 2,
		[8] = 2,
		[9] = 2,
		[10] = 2,
		[11] = 2,
		[12] = 2,
		[13] = 3,
		[14] = 3,
		[15] = 3,
		[16] = 3,
		[17] = 4,
		[18] = 4,
		[19] = 4,
		[20] = 4,
		[21] = 5,
		[22] = 5,
		[23] = 5,
		[24] = 5,
		[25] = 6,
		[26] = 6,
		[27] = 6,
		[28] = 6,
		[29] = 6,
		[30] = 6,
		[31] = 6,
		[32] = 6,
		[33] = 6,
	}
    local biomepixel = math.floor(y / 512)
	local biomeid = biomes[biomepixel] or 0
	if (biomepixel > 35) then
		biomeid = 7
	end
	if (biomes[biomepixel] == nil) and (biomeid_ == nil) then
		print("Unable to find biomeid for chunk at depth " .. tostring(biomepixel))
	end
	if (biomeid_ ~= nil) then
		biomeid = biomeid_
	end
	if( is_stealable == nil ) then
		is_stealable = false
	end
	local item = ""
	local cardcost = 0
	local level = biomeid
    local name = ""
	biomeid = biomeid * biomeid
	item = GetRandomAction( x, y, level, 0 )
	cardcost = 0
	for i,thisitem in ipairs( actions ) do
		if string.lower(thisitem.id) == string.lower(item) then
			price = math.ceil(math.max(thisitem.price / 20, 10))
            name = thisitem.name
		end
	end
    cardcost = price
	if biomeid >= 10 then
		price = price * 5.0
		cardcost = cardcost * 5.0
	end
	local card = CreateItemActionEntity(item, x, y)
    local comp_item = EntityGetFirstComponentIncludingDisabled(card, "ItemComponent")
    if comp_item == nil then print("Souls - couldn't find ItemComponent") return end
    ComponentSetValue2(comp_item, "is_pickable", false)
    local offsetx = 6
	local text = tostring(cardcost)
	local textwidth = 0
	for i=1,#text do
		local l = string.sub( text, i, i )
		if ( l ~= "1" ) then
			textwidth = textwidth + 6
		else
			textwidth = textwidth + 3
		end
	end
	offsetx = textwidth * 0.5 - 0.5
    EntityAddComponent2(card, "VariableStorageComponent", {
        _tags="soulcost,soulshopitem",
        name="soulcost",
        value_int=cardcost,
    })
    EntityAddComponent2(card, "InteractableComponent", {
        _tags="soulshopitem,enabled_in_world",
        radius=10,
        ui_text="PURCHASE: " .. GameTextGetTranslatedOrNot(name) .. " [" .. tostring(cardcost) .. " souls]",
        name="",
    })
    EntityAddComponent2(card, "LuaComponent", {
        _tags="soulshopitem,enabled_in_world",
        script_interacting="mods/souls/files/scripts/soulshopitem_interact.lua",
    })
    EntityAddComponent2(card, "SpriteComponent", { 
		_tags="shop_cost,enabled_in_world,soulshopitem",
		image_file="data/fonts/font_pixel_white.xml",
		is_text_sprite=true,
		offset_x=offsetx,
		offset_y=25, 
		update_transform=true,
		update_transform_rotation=false,
		text=tostring(cardcost),
		z_index=-1,
	})
    --[[EntityAddComponent(card, "SpriteComponent", { 
		_tags="enabled_in_world,soulshopitem",
		image_file="mods/souls/files/entities/souls/sprites/card_soul.xml",
		offset_x="0",
		offset_y="0",
		update_transform="1" ,
		update_transform_rotation="0",
		z_index="-1",
	})]]
    EntityAddComponent2(card, "SpriteComponent", { 
		_tags = "enabled_in_world,soulshopitem",
		image_file = "mods/souls/files/soul_sprites/shop_item.xml",
		offset_x = 0,
		offset_y = 0,
		update_transform = true,
		update_transform_rotation = false,
		z_index = -1.7,
	})
	return card
end