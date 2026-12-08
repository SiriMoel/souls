theatre_options = {
    {
        id = "normal",
        name = "Song & Dance",
        icon = "mods/souls/files/biome/theatre/gui/icon_1.png",
        unlocked = function() 
            return true
        end,
        price = {
            {"soul", 30},
        },
        enemies = {
            weak = 12,
            strong = 3,
        },
        rewards = function() 
            local rewards = {}
            return rewards
        end,
    },
    {
        id = "grand",
        name = "Grand Performance",
        icon = "mods/souls/files/biome/theatre/gui/icon_2.png",
        unlocked = function() 
            return true
        end,
        price = {
            {"soul", 50},
            {"souls_void", 5},
        },
        enemies = {
            weak = 18,
            strong = 9,
        },
        rewards = function() 
            local rewards = {}
            return rewards
        end,
    },
    {
        id = "finale",
        name = "Finale",
        icon = "mods/souls/files/biome/theatre/gui/icon_3.png",
        unlocked = function() 
            return true
        end,
        price = {
            {"soul", 50},
            {"souls_void", 10},
            {"boss", 1}
        },
        enemies = {
            weak = 22,
            strong = 12,
            boss = 1,
        },
        rewards = function() 
            local rewards = {}
            return rewards
        end,
    },
}