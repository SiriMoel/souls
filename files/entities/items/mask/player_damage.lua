function player_damage(item, player, damage, critical_hit_chance, is_held)
    if damage > 0 then
        local comp_worn = EntityGetFirstComponentIncludingDisabled(item, "VariableStorageComponent", "worn")
        local worn = ComponentGetValue2(comp_worn, "value_bool")
        if worn then
            damage = damage * 1.05
        end
    end
    return damage, critical_hit_chance
end
return {player_damage = player_damage}