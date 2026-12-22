local this = GetUpdatedEntityID()
local x, y = EntityGetTransform(this)

local comps = EntityGetComponentIncludingDisabled(this, "VariableStorageComponent", "theatre_enemy") or {}
if #comps > 0 then
    local comp = comps[1]

    local frame = GameGetFrameNum()
    SetRandomSeed(x + frame, y)

    local e_x = x + Random(-150, 150)
    local e_y = y + Random(-160, -30)

    e_x, e_y = FindFreePositionForBody(e_x, e_y, 0, 0, 8)

    local e = EntityLoad(ComponentGetValue2(comp, "value_string"), e_x, e_y - 2)

    EntityAddTag(e, "souls_soulless")
    EntityAddTag(e, "souls_theatre_enemy")

    local lua_comps = EntityGetComponentIncludingDisabled(e, "LuaComponent") or {}
    for i, lcomp in ipairs(lua_comps) do
        local script_death = ComponentGetValue2(lcomp, "script_death") --or ""
        --[[if script_death == "data/scripts/items/drop_money.lua" then
            EntityRemoveComponent(e, lcomp)
            break
        end]]
        if script_death ~= nil then
            EntityRemoveComponent(e, lcomp)
        end
    end

    local comp_genome = EntityGetFirstComponentIncludingDisabled(e, "GenomeDataComponent")
    if comp_genome ~= nil then
        ComponentSetValue2(comp_genome, "herd_id", StringToHerdId("souls_void"))
    end

    local hp_mult = ComponentGetValue2(comp, "value_float")
    local comps_dmg = EntityGetComponentIncludingDisabled(e, "DamageModelComponent") or {}
    if #comps_dmg > 0 then
        for i, comp_dmg in ipairs(comps_dmg) do
            local max_hp = ComponentGetValue2(comp_dmg, "max_hp")
            local hp = ComponentGetValue2(comp_dmg, "hp")
            max_hp = max_hp * hp_mult
            hp = hp * hp_mult
            ComponentSetValue2(comp_dmg, "max_hp", max_hp)
            ComponentSetValue2(comp_dmg, "hp", hp)
            --ComponentSetValue2(comp_dmg, "ragdoll_material", "souls_soul_particles")
            ComponentSetValue2(comp_dmg, "create_ragdoll", false)
        end
    end

    EntityAddComponent2(e, "LuaComponent", {
        script_death = "mods/souls/files/biome/theatre/enemy_death.lua"
    })

    EntityAddComponent2(e, "VariableStorageComponent", {
        _tags = "souls_theatre_frame_damaged",
        value_int = 0
    })
    EntityAddComponent2(e, "LuaComponent", {
        script_damage_about_to_be_received = "mods/souls/files/biome/theatre/enemy_damage_handler.lua",
        execute_every_n_frame = -1
    })

    -- load spawn fx entity

    local effect = EntityLoad("data/entities/misc/effect_protection_all_short.xml", e_x, e_y)
    EntityAddChild(e, effect)

    EntityLoad("mods/souls/files/entities/misc/soul_blood_fx.xml", e_x, e_y)

    EntityRemoveComponent(this, comp)
else
    EntityKill(this)
end