local souls_to_add = {
    --[[{
        path = "mods/souls/files/entities/items/phylactery/item.xml",
        name = "Inactive Phylactery",
        xml = "item.xml",
    },]]
    --[[{
        path = "data/entities/animals/souls_boss_soul.xml",
        name = "$animal_souls_boss_soul",
        xml = "souls_boss_soul.xml",
    },
    {
        path = "mods/souls/files/entities/items/soul_of_the_diviner/item.xml",
        name = "Soul of the Diviner",
        xml = "item.xml",
    },]]
    {
        path = "mods/souls/files/entities/items/soulcrystals/limbs.xml",
        name = "Kolmisilmän koipi's Soul Crystal",
        xml = "limbs.xml",
    },
    {
        path = "mods/souls/files/entities/misc/haunting/entity.xml",
        name = "Haunting",
        xml = "entity.xml",
    },
    --[[{
        path = "mods/souls/files/entities/items/soulward/soulward.xml",
        name = "Soulward",
        xml = "soulward.xml",
    },]]
    {
        path = "mods/souls/files/entities/animals/boss_banshee/spawner.xml",
        name = "Banshee",
        xml = "spawner.xml",
    },
    --[[{
        path = "mods/souls/files/entities/animals/boss_banshee/minion_soul.xml",
        name = "Banshee Soul",
        xml = "minion_soul.xml",
    },]]
    {
        path = "mods/souls/files/entities/items/lantern/lantern.xml",
        name = "Soul Lantern",
        xml = "lantern.xml",
    },
    --[[{
        path = "mods/souls/files/entities/items/curse/curse_item.xml",
        name = "Derelict Soul",
        xml = "curse_item.xml",
    },]]
    {
        path = "data/entities/animals/fly.xml",
        name = "Fly",
        xml = "fly.xml",
    },
    --[[{
        path = "mods/souls/files/biome/gate/gate.xml",
        name = "Void Gate (rework)",
        xml = "gate.xml",
    },]]
    {
        path = "data/entities/animals/souls_gnome.xml",
        name = "Gnome",
        xml = "gnome.xml",
    },
    --[[{
        path = "mods/souls/files/biome/theatre/theatre.xml",
        name = "Void Theatre (rework)",
        xml = "theatre.xml",
    },]]
    {
        path = "mods/souls/files/entities/items/dead_ringer/dead_ringer.xml",
        name = "Dead Ringer",
        xml = "dead_ringer.xml",
    },
    {
        path = "mods/souls/files/entities/items/mask/mask.xml",
        name = "Soul Mask",
        xml = "mask.xml",
    },
}

for i,v in ipairs(souls_to_add) do
    table.insert(special_spawnables, v)
end