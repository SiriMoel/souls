local this = GetUpdatedEntityID()
local comp_worn = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "worn")
local worn = ComponentGetValue2(comp_worn, "value_bool")
if worn then
    local comp_item = EntityGetFirstComponentIncludingDisabled(this, "ItemComponent")
    local comp_sprite_hand = EntityGetFirstComponentIncludingDisabled(this, "SpriteComponent", "enabled_in_hand")
    ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/mask/sprite.png")
    ComponentSetValue2(comp_sprite_hand, "image_file", "mods/souls/files/entities/items/mask/sprite_in_hand.png")
    EntityRefreshSprite(this, comp_sprite_hand)
    EntityRemoveTag(this, "souls_mask_on")
    local player = EntityGetWithTag("player_unit")[1]
    local m = EntityGetAllChildren(player, "souls_mask_entity") or {}
    if #m > 0 then
        for i, v in ipairs(m) do
            EntityKill(v)
        end
    end
end
ComponentSetValue2(comp_worn, "value_bool", false)