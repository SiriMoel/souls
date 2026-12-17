function player_damage(item, player, damage, critical_hit_chance, is_held)
    if damage > 0 then
        local comp_open = EntityGetFirstComponentIncludingDisabled(item, "VariableStorageComponent", "open")
        local comp_cd = EntityGetFirstComponentIncludingDisabled(item, "VariableStorageComponent", "cd")
        local open = ComponentGetValue2(comp_open, "value_bool")
        local cd = ComponentGetValue2(comp_cd, "value_int")
        if cd > 0 then
            local effects = EntityGetAllChildren(player, "souls_dead_ringer_effect") or {}
            if #effects > 0 then
                damage = damage * 0.2
                critical_hit_chance = critical_hit_chance * 0.1
            elseif open then
                damage = damage * 1.3
            end
        end
    end
    return damage, critical_hit_chance
end
function player_damaged(item, player, damage, message, entity_thats_responsible, is_fatal, projectile_thats_responsible, is_held)
    dofile_once("mods/souls/files/scripts/souls.lua")
    if damage > 0 then
        local comp_open = EntityGetFirstComponentIncludingDisabled(item, "VariableStorageComponent", "open")
        local comp_cd = EntityGetFirstComponentIncludingDisabled(item, "VariableStorageComponent", "cd")
        local open = ComponentGetValue2(comp_open, "value_bool")
        local cd = ComponentGetValue2(comp_cd, "value_int")
        if cd <= 0 and open then
            local effects = EntityGetAllChildren(player, "souls_dead_ringer_effect") or {}
            if #effects == 0 then
                if ItemUseSouls(player, item, 3) then
                    ComponentSetValue2(comp_cd, "value_int", 30 * 60)
                    SoulsPrint("3 souls were consumed by the Dead Ringer", "say_used")
                    local x, y = EntityGetTransform(player)
                    local effect = EntityLoad("mods/souls/files/entities/items/dead_ringer/effect.xml", x, y)
                    EntityAddChild(player, effect)
                    GamePlaySound("data/audio/Desktop/projectiles.bank", "projectiles/enlightened_laser/launch_dark", x, y)
                    GamePlaySound("data/audio/Desktop/projectiles.bank", "player_projectiles/destruction/create", x, y)
                    GamePlaySound("data/audio/Desktop/projectiles.bank", "player_projectiles/fizzle/create", x, y)
                    EntityRemoveStainStatusEffect(player, "SLIMY")
                    EntityRemoveStainStatusEffect(player, "RADIOACTIVE")
                    EntityRemoveStainStatusEffect(player, "POISONED")
                    for i = 1, 4 do
                        EntityLoad("mods/souls/files/entities/misc/soul_blood_fx.xml", x, y - 4)
                    end
                end
            end
        end
    end
end
return {player_damage = player_damage, player_damaged = player_damaged}