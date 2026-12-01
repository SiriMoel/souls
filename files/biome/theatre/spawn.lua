local this = GetUpdatedEntityID()

local x, y = EntityGetTransform(this)

LoadPixelScene("mods/souls/files/biome/theatre/scene.png", "mods/souls/files/biome/theatre/visual.png", x-256, y-256, "mods/souls/files/biome/theatre/background.png", true)

EntityLoad("mods/souls/files/biome/theatre/machine.xml", x, y - 3)