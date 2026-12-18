dofile_once("mods/souls/files/biome/theatre/theatre_options.lua")
dofile_once("mods/souls/files/biome/theatre/theatre_enemies.lua")

function begin(theatre, machine, c_i)
    local c = theatre_options[c_i]

    local x, y = EntityGetTransform(theatre)
    local frame = GameGetFrameNum()

    local comp_theatre = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "theatre_challenge")
    ComponentSetValue2(comp_theatre, "value_int", c_i)

    SoulsPrintImportant(c.name, "A performance begins...", "void")
    GameScreenshake(30)
    GamePlaySound("data/audio/Desktop/animals.bank", "animals/boss_centipede/open_mouth", x, y)
    EntityLoad("mods/souls/files/biome/theatre/curtain_fx.xml", x, y)

    LoadPixelScene("mods/souls/files/biome/theatre/scene.png", "mods/souls/files/biome/theatre/visual.png", x-256, y-256, "", true, nil, nil, nil, true)

    local function pick_enemy(enemies)
        local e = enemies[Random(1, #enemies)]
        return e
    end

    local enemies = {}

    if c.enemies.weak ~= nil then
        for i = 1, c.enemies.weak do
            SetRandomSeed(x + frame + i, y)
            local e = pick_enemy(theatre_enemies_weak)
            local hp_mult = 5 + c_i * 3
            if e.count ~= nil then
                for i = 1, e.count do
                    table.insert(enemies, {e.path, hp_mult})
                end
            else
                table.insert(enemies, {e.path, hp_mult})
            end
        end
    end

    if c.enemies.strong ~= nil then
        for i = 1, c.enemies.strong do
            SetRandomSeed(x + frame + i, y)
            local e = pick_enemy(theatre_enemies_strong)
            local hp_mult = 7 + c_i * 4
            if e.count ~= nil then
                for i = 1, e.count do
                    table.insert(enemies, {e.path, hp_mult})
                end
            else
                table.insert(enemies, {e.path, hp_mult})
            end
        end
    end

    if c.enemies.boss ~= nil then
        for i = 1, c.enemies.boss do
            SetRandomSeed(x + frame + i, y)
            local e = pick_enemy(theatre_enemies_boss)
            local hp_mult = 2 + c_i
            if e.count ~= nil then
                for i = 1, e.count do
                    table.insert(enemies, {e.path, hp_mult})
                end
            else
                table.insert(enemies, {e.path, hp_mult})
            end
        end
    end

    local comp_enemies = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "enemies")
    if comp_enemies ~= nil then
        ComponentSetValue2(comp_enemies, "value_int", #enemies)
    end

    local comp_frame = EntityGetFirstComponentIncludingDisabled(theare, "VariableStorageComponent", "frame_started") or EntityAddComponent2(theatre, "VariableStorageComponent", {
        _tags = "frame_started",
        value_int = 0
    })
    ComponentSetValue2(comp_frame, "value_int", GameGetFrameNum())

    local spawner = EntityLoad("mods/souls/files/biome/theatre/spawner.xml", x, y)
    for i, v in ipairs(enemies) do
        EntityAddComponent2(spawner, "VariableStorageComponent", {
            _tags = "theatre_enemy",
            value_string = v[1],
            value_float = v[2]
        })
    end
end

return begin