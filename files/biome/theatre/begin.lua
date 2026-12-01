dofile_once("mods/souls/files/biome/theatre/theatre_options.lua")
dofile_once("mods/souls/files/biome/theatre/theatre_enemies.lua")

function begin(theatre, machine, c_i)
    local c = theatre_options[c_i]

    local x, y = EntityGetTransform(theatre)
    local frame = GameGetFrameNum()

    local comp_theatre = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "theatre_challenge")
    ComponentSetValue2(comp_theatre, "value_int", c_i)

    SoulsPrintImportant(c.name, "NYI", "void")
    GameScreenshake(30)
    GamePlaySound("data/audio/Desktop/animals.bank", "animals/boss_centipede/open_mouth", x, y)
    -- do curtain fx

    local function pick_enemy(enemies)
        local e = enemies[Random(1, #enemies)]
        return e
    end

    local function enemy_init(e, hp_mult)
        EntityAddTag(e, "souls_soulless")
        -- update genome
        local comps = EntityGetComponentIncludingDisabled(e, "DamageModelComponent") or {}
        if #comps > 0 then
            for i, comp in ipairs(comps) do
                local max_hp = ComponentGetValue2(comp, "max_hp")
                local hp = ComponentGetValue2(comp, "hp")
                max_hp = max_hp * hp_mult
                hp = hp * hp_mult
                ComponentSetValue2(comp, "max_hp", max_hp)
                ComponentSetValue2(comp, "hp", hp)
            end
        end
        -- set souls force soul type comp (if it exists)?
        -- add death script
        -- add other things ??? (attacks? damage handler?)
    end

    local enemy_count = 0
    if c.enemies.weak ~= nil then
        local count = c.enemies.weak
        enemy_count = enemy_count + count
        for i = 1, count do
            SetRandomSeed(x + frame + i, y)

            local e = pick_enemy(theatre_enemies_weak)
            enemy_init(e, 2.2)
        end
    end

    if c.enemies.strong ~= nil then
        local count = c.enemies.strong
        enemy_count = enemy_count + count
        for i = 1, count do
            SetRandomSeed(x + frame + i, y)

            local e = pick_enemy(theatre_enemies_strong)
            enemy_init(e, 2.5)
        end
    end

    if c.enemies.boss ~= nil then
        local count = c.enemies.boss
        enemy_count = enemy_count + count
        for i = 1, count do
            SetRandomSeed(x + frame + i, y)

            local e = pick_enemy(theatre_enemies_boss)
            enemy_init(e, 1.7)
        end
    end

    -- set theatre enemy comp
    
    -- load spawner entity

end

return begin