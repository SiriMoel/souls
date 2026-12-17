local this = GetUpdatedEntityID()
local comp_frame = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "frame")

local root = EntityGetRootEntity(this)
if not EntityHasTag(root, "player_unit") then return end

local comp_controls = EntityGetFirstComponentIncludingDisabled(root, "ControlsComponent")
local button = ComponentGetValue2(comp_controls, "mButtonFrameThrow")

if button == GameGetFrameNum() then
    local comp_open = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "open")
    local open = ComponentGetValue2(comp_open, "value_bool")
    local x, y = EntityGetTransform(root)

    if open then
        GameEntityPlaySoundLoop(this, "close", 0.45)
    else
        GameEntityPlaySoundLoop(this, "open", 0.3)
    end
 
    open = not open
    ComponentSetValue2(comp_open, "value_bool", open)
end