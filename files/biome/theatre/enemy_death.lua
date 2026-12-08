dofile_once("mods/souls/files/scripts/souls.lua")

function death(damage_type_bit_field, damage_message, entity_thats_responsible, drop_items)
	local this = GetUpdatedEntityID()
    local x, y = EntityGetTransform(this)

   local theatres = EntityGetWithTag("souls_theatre") or {}
    for _, t in ipairs(theatres) do
        local comp = EntityGetFirstComponentIncludingDisabled(t, "VariableStorageComponent", "enemies")
        local enemies = ComponentGetValue2(comp, "value_int")
        enemies = enemies - 1
        ComponentSetValue2(comp, "value_int", enemies)
    end
end