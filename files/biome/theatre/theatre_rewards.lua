dofile_once("mods/souls/files/scripts/souls.lua")
dofile_once("mods/souls/files/scripts/tome_upgrades.lua")

theatre_rewards = {
    {
        id = "souls",
        chance = function(c) 
            return 3.0
        end,
        spawn = function(c, x, y) 
            local soul_types = GetSoulTypes()
            local frame = GameGetFrameNum()
            for i = 1, 5 + c * 15 do
                SetRandomSeed(x + i + frame, y)
                local soul = soul_types[Random(1, #soul_types - 1)]
                local pos_x = x + Random(-5, 5)
                local pos_y = y + Random(-5, 5)
                SpawnSoulEntity(soul, pos_x, pos_y)
            end
        end,
    },
    {
        id = "boss_soul",
        chance = function(c) 
            if c >= 2 then
                return c - 1.5
            else
                return 0
            end            
        end,
        spawn = function(c, x, y) 
            for i = 1, c + 1 do
                SpawnSoulEntity("boss", x - 3 * c + 6 * (i-1), y)
            end
        end,
    },
    {
        id = "taq_pol",
        chance = function(c) 
            return c * 1.4      
        end,
        spawn = function(c, x, y) 
            EntityLoad("mods/souls/files/entities/items/taq_pol/item.xml", x, y)
        end,
    },
    {
        id = "free_tome_upgrade",
        chance = function(c) 
            if c <= 2 then
                local player = EntityGetWithTag("player_unit")[1]
                local tomes = EntityGetWithTag("soul_tome") or {}
                if #tomes > 0 then
                    local tome = tomes[1]
                    if EntityGetRootEntity(tome) == player and not CheckIsTomeMaxed(tome, false) then
                        return (3 - c) * 0.2
                    end
                end
            end
            return 0
        end,
        spawn = function(c, x, y) 
            local free_upgrades = tonumber(GlobalsGetValue("souls.free_tome_upgrades", "0"))
            GlobalsSetValue("souls.free_tome_upgrades", tostring(free_upgrades + 1))
            GamePrint("The next tome upgrade will be free!")
        end,
    },
    {
        id = "wand_t6",
        chance = function(c) 
            if c < 2 then
                return 0.9
            else
                return 0.4
            end
        end,
        spawn = function(c, x, y) 
            EntityLoad("data/entities/items/wand_unshuffle_06.xml", x, y)
        end,
    },
    {
        id = "wand_t10",
        chance = function(c) 
            if c >= 2 then
                return c * 0.6
            else
                return 0
            end
        end,
        spawn = function(c, x, y) 
            EntityLoad("data/entities/items/wand_unshuffle_10.xml", x, y)
        end,
    },
    {
        id = "heart_fullhp",
        chance = function(c) 
            return 1.0
        end,
        spawn = function(c, x, y) 
            EntityLoad("data/entities/items/pickup/heart_fullhp.xml", x, y)
        end,
    },
    {
        id = "spell_t10",
        chance = function(c) 
            return 2.2
        end,
        spawn = function(c, x, y) 
            CreateItemActionEntity(GetRandomAction(x + GameGetFrameNum(), y, 10), x, y)
        end,
    },
    {
        id = "soulward",
        chance = function(c) 
            return 0.1
        end,
        spawn = function(c, x, y) 
            EntityLoad("mods/souls/files/entities/items/soulward/soulward.xml", x, y)
        end,
    },
    {
        id = "dead_ringer",
        chance = function(c) 
            return 0.6
        end,
        spawn = function(c, x, y) 
            EntityLoad("mods/souls/files/entities/items/dead_ringer/dead_ringer.xml", x, y)
        end,
    },
    {
        id = "mask",
        chance = function(c) 
            return 0.2
        end,
        spawn = function(c, x, y) 
            EntityLoad("mods/souls/files/entities/items/mask/mask.xml", x, y)
        end,
    },
}

function TheatreRewards(c, x, y, n)
    n = n or (c + 1)

    local chance_total = 0.0
    local possible_rewards = {}
    for i, v in ipairs(theatre_rewards) do
        local chance = v.chance(c)
        if chance > 0 then
            v.chance_min = chance_total
            v.chance_max = chance_total + chance
            chance_total = v.chance_max
            table.insert(possible_rewards, v)
        end
    end

    for i = 1, n do
        local num = Random(0, math.floor(chance_total)) + 0.1 * Random(0, (chance_total - math.floor(chance_total)) * 10)
        local reward
        for i, v in ipairs(possible_rewards) do
            if num >= v.chance_min and num < v.chance_max then
                reward = v
                break
            end
        end
        if reward ~= nil then
            local pos_x = x - 5 * (n-1) + 10 * (i-1) 
            local pos_y = y - 2
            reward.spawn(c, pos_x, pos_y)
        end
    end

    local frame = GameGetFrameNum()
    for i = 1, c * 3 do
        SetRandomSeed(x + i + frame, y)
        local pos_x = x + Random(-5, 5)
        local pos_y = y + Random(-5, 5)
        SpawnSoulEntity("souls_void", pos_x, pos_y)
    end
end