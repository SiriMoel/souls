dofile_once("mods/souls/files/scripts/souls.lua")
dofile_once("mods/souls/files/biome/theatre/theatre_rewards.lua")

function theatre_reward(chest)
    local x, y = EntityGetTransform(chest)
    local comp_c = EntityGetFirstComponentIncludingDisabled(chest, "VariableStorageComponent", "theatre_challenge")
    local c = ComponentGetValue2(comp_c, "value_int")
    TheatreRewards(c, x, y - 5)
	SoulsPrintImportant("$log_chest", "", "souls")
	EntityLoad("mods/souls/files/entities/items/theatre_chest/fx.xml", x, y)
	GamePlaySound("data/audio/Desktop/projectiles.bank", "projectiles/enlightened_laser/launch_dark", x, y)
end

function item_pickup(item, picker, name)
	theatre_reward(item)
	EntityKill(item)
end

function physics_body_modified(is_destroyed)
	local this = GetUpdatedEntityID()
	theatre_reward(this)
	EntityKill(this)
end