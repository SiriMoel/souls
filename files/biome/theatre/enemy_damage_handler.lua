function damage_about_to_be_received(damage, x, y, entity_thats_responsible, critical_hit_chance)
    local this = GetUpdatedEntityID()

    critical_hit_chance = 0

    local comp = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "souls_theatre_frame_damaged")
    if comp ~= nil then
        local now = GameGetFrameNum()
        local frame = ComponentGetValue2(comp, "value_int")
        if now <= frame + 8 then
            return 0, 0
        else
            ComponentSetValue2(comp, "value_int", now)
        end
    end
    
    return damage, critical_hit_chance
end