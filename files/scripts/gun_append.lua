dofile_once("mods/souls/files/scripts/souls.lua")

souls_caster = nil
souls_wand = nil
souls_wand_type = nil
souls_divine = false
souls_is_tome = false

souls_counts = nil
souls_used = {total = 0}
souls_missing = {total = 0}

function SoulsBeginShot()
    souls_caster = GetUpdatedEntityID()
    if not EntityHasTag(souls_caster, "player_unit") then return end

    souls_counts = SoulCounts(souls_caster)
    souls_used = {total = 0}
    souls_missing = {total = 0}
    
    local comp = EntityGetFirstComponentIncludingDisabled(souls_caster, "Inventory2Component")
    if comp ~= nil then
        local wand = ComponentGetValue2(comp, "mActiveItem")
        souls_wand = wand
        souls_wand_type = WandSoulType(wand)
        souls_is_tome = EntityHasTag(wand, "soul_tome")
    end

    souls_divine = EntityHasTag(souls_caster, "souls_divine")
end

function SoulsEndShot()
    if souls_missing["total"] > 0 then
        local text = (souls_missing["total"] ~= 1 and "You are " .. souls_missing["total"] .. " souls short for this") or "You are " .. souls_missing["total"] .. " soul short for this"
        SoulsPrint(text, "say_not_enough")
    end
    if souls_used["total"] > 0 then
        local comp_used = EntityGetFirstComponentIncludingDisabled(souls_caster, "VariableStorageComponent", "souls_used_total")
        if comp_used ~= nil then
            local amt_used = ComponentGetValue2(comp_used, "value_int")
            amt_used = amt_used + souls_used["total"]
            ComponentSetValue2(comp_used, "value_int", amt_used)
        end
        if not souls_divine then
            local text = (souls_used["total"] ~= 1 and souls_used["total"] .. " souls were consumed") or souls_used["total"] .. " soul was consumed"
            SoulsPrint(text, "say_used")
            souls_used["total"] = nil
            EditSoulCounts(souls_used, souls_caster)
        end
    end
end

function ActionUseSouls(to_use)
    local function check_enough(st, amt)
        if souls_divine then amt = 0 end
        souls_used[st] = souls_used[st] or 0
        if souls_counts[st] + souls_used[st] >= amt then
            souls_used[st] = souls_used[st] - amt
            souls_used["total"] = souls_used["total"] + amt
            return true
        else
            local amt_missing = math.abs(souls_counts[st] + souls_used[st] - amt)
            souls_missing[st] = (souls_missing[st] or 0) + amt_missing
            souls_missing["total"] = souls_missing["total"] + amt_missing
            return false
        end
    end
    if type(to_use) == "table" then
        local ok = true
        for k, v in pairs(to_use) do
            local st = tostring(k)
            local checked = check_enough(st, v)
            if checked == false then ok = false end
        end
        return ok
    else
        if souls_wand_type == "any" then
            if souls_counts["total"] >= to_use then
                local used_type = nil
                local check = 0
                while check < to_use do
                    for k, v in pairs(souls_counts) do
                        local c_st = tostring(k)
                        if c_st ~= "total" and c_st ~= "total_boss" and c_st ~= "boss" then
                            local checked = check_enough(c_st, 1)
                            if checked then
                                check = check + 1
                                if to_use == 1 then
                                    used_type = c_st
                                end
                                break
                            end
                        end
                    end
                end
                return true, used_type
            else
                return false
            end
        else
            return check_enough(souls_wand_type, to_use), souls_wand_type
        end
    end
end

local draw_shot_old = draw_shot
function draw_shot(...)
    SoulsBeginShot()

    draw_shot_old(...)

    SoulsEndShot()
end