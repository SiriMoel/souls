local this = GetUpdatedEntityID()
local comp_frame = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "frame")

local root = EntityGetRootEntity(this)
if not EntityHasTag(root, "player_unit") then return end

local comp_controls = EntityGetFirstComponentIncludingDisabled(root, "ControlsComponent")
local button = ComponentGetValue2(comp_controls, "mButtonFrameThrow")

if button == GameGetFrameNum() then
    local comp_worn = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "worn")
    local worn = ComponentGetValue2(comp_worn, "value_bool")
    local x, y = EntityGetTransform(root)
 
    worn = not worn

    local comp_item = EntityGetFirstComponentIncludingDisabled(this, "ItemComponent")
    local comp_sprite_hand = EntityGetFirstComponentIncludingDisabled(this, "SpriteComponent", "enabled_in_hand")

    if worn then
        GameEntityPlaySoundLoop(this, "on", 0.3)
        ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/mask/sprite_on.png")
        ComponentSetValue2(comp_sprite_hand, "image_file", "mods/souls/files/entities/items/mask/sprite_on_in_hand.png")
        EntityRefreshSprite(this, comp_sprite_hand)
        EntityAddTag(this, "souls_mask_on")
        local m = EntityGetAllChildren(root, "souls_mask_entity") or {}
        if #m == 0 then
            local x, y = EntityGetTransform(root)
            local mask = EntityLoad("mods/souls/files/entities/items/mask/entity_on.xml", x, y)
            EntityAddChild(root, mask)
        end
    else
        GameEntityPlaySoundLoop(this, "off", 0.45)
        ComponentSetValue2(comp_item, "ui_sprite", "mods/souls/files/entities/items/mask/sprite.png")
        ComponentSetValue2(comp_sprite_hand, "image_file", "mods/souls/files/entities/items/mask/sprite_in_hand.png")
        EntityRefreshSprite(this, comp_sprite_hand)
        EntityRemoveTag(this, "souls_mask_on")
        local m = EntityGetAllChildren(root, "souls_mask_entity") or {}
        if #m > 0 then
            for i, v in ipairs(m) do
                EntityKill(v)
            end
        end
    end

    ComponentSetValue2(comp_worn, "value_bool", worn)
end