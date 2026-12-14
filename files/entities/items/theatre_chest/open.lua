dofile_once("mods/souls/files/biome/theatre/theatre_rewards.lua")

function theatre_reward(chest)
    local x, y = EntityGetTransform(chest)
    local comp_c = EntityGetFirstComponentIncludingDisabled(chest, "VariableStorageComponent", "theatre_challenge")
    local c = ComponentGetValue2(comp_c, "value_int")
    TheatreRewards(c, x, y - 5)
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