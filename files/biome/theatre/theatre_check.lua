dofile_once("mods/souls/files/scripts/souls.lua")

local theatre = GetUpdatedEntityID()

local comp_c = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "theatre_challenge")
local comp_e = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "enemies")
if comp_c ~= nil and comp_e ~= nil then
    local challenge = ComponentGetValue2(comp_c, "value_int")
    local enemies = ComponentGetValue2(comp_e, "value_int")
    
    if challenge ~= 0 and enemies <= 0 then
        SoulsPrintImportant("Challenge defeated!", "NYI", "void")
        ComponentSetValue2(comp_c, "value_int", 0)
        
        local x, y = EntityGetTransform(this)

        LoadPixelScene("mods/souls/files/biome/theatre/scene.png", "mods/souls/files/biome/theatre/visual.png", x-256, y-256, "", true)

        -- load chest
    end
end