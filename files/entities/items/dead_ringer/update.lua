local this = GetUpdatedEntityID()
local root = EntityGetRootEntity(this)

local comp_cd = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "cd")
local cd = ComponentGetValue2(comp_cd, "value_int")

if cd == 1 then
    local x, y = EntityGetTransform(root)
    GamePlaySound("data/audio/Desktop/misc.bank", "misc/telekinesis/grab_start", x, y)
end

cd = math.max(cd - 1, 0)
ComponentSetValue2(comp_cd, "value_int", cd)

local comp_open = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "open")
local open = ComponentGetValue2(comp_open, "value_bool")

local comp_item = EntityGetFirstComponentIncludingDisabled(this, "ItemComponent")
local comp_sprite_hand = EntityGetFirstComponentIncludingDisabled(this, "SpriteComponent", "enabled_in_hand")
local comp_part = EntityGetFirstComponentIncludingDisabled(this, "ParticleEmitterComponent")

local effects = EntityGetAllChildren(root, "souls_dead_ringer_effect") or {}

if cd > 0 then
    ComponentSetValue2(comp_item, "uses_remaining", math.ceil(cd/60))
    if #effects > 0 then
        ComponentSetValue2(comp_part, "emitted_material_name", "souls_soul_particles")
    else
        ComponentSetValue2(comp_part, "emitted_material_name", "spark_red")
    end
else
    ComponentSetValue2(comp_item, "uses_remaining", -2)
    ComponentSetValue2(comp_part, "emitted_material_name", "souls_soul_particles")
end


if open then
    ComponentSetValue2(comp_sprite_hand, "image_file", "mods/souls/files/entities/items/dead_ringer/sprite_open_in_hand.png")
    EntityRefreshSprite(this, comp_sprite_hand)
    if #effects > 0 then
        ComponentSetValue2(comp_part, "count_min", 3)
        ComponentSetValue2(comp_part, "count_max", 7)
        ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite_open_e.png")
    else
        ComponentSetValue2(comp_part, "count_min", 1)
        ComponentSetValue2(comp_part, "count_max", 3)
        if cd > 0 then
            ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite_open_cd.png")
        else
            ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite_open.png")
        end
    end
else
    ComponentSetValue2(comp_sprite_hand, "image_file", "mods/souls/files/entities/items/dead_ringer/sprite_in_hand.png")
    EntityRefreshSprite(this, comp_sprite_hand)
    if #effects > 0 then
        ComponentSetValue2(comp_part, "count_min", 1)
        ComponentSetValue2(comp_part, "count_max", 4)
        ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite_e.png")
    else
        ComponentSetValue2(comp_part, "count_min", 0)
        ComponentSetValue2(comp_part, "count_max", 1)
        if cd > 0 then
            ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite_cd.png")
        else
            ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/dead_ringer/sprite.png")
        end
    end
end