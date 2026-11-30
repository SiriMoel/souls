SOULS_VERSION = 6.02 -- update mod.xml, also settings.lua for the version after major updates
SOULS_SET_VERSION = true
SOULS_FORCE_VERSION = nil

function souls_version_update(pos_x, pos_y)
    --print("Souls v1." .. math.floor(SOULS_VERSION) .. "." .. math.floor((SOULS_VERSION - math.floor(SOULS_VERSION)) * 100 + 0.5))
    local version_before = SOULS_FORCE_VERSION or ModSettingGet("souls.version")
    if version_before < math.floor(SOULS_VERSION) then
        if SOULS_SET_VERSION then
            ModSettingSet("souls.version", SOULS_FORCE_VERSION or SOULS_VERSION)
        end
        if ModSettingGet("souls.update_informing") then
            SoulsPrintImportant("Souls has been (majorly) updated!", "The change notes are on the workshop page.", "souls")
            --[[local informer_path = "mods/souls/files/entities/items/update_informer/1_" .. math.floor(SOULS_VERSION) .. ".xml"
            if ModTextFileGetContent(informer_path) ~= nil then
                EntityLoad(informer_path, pos_x, pos_y - 5)
            end]]
        end
    elseif version_before < SOULS_VERSION then
        if SOULS_SET_VERSION then
            ModSettingSet("souls.version", SOULS_FORCE_VERSION or SOULS_VERSION)
        end
        if ModSettingGet("souls.update_informing") then
            SoulsPrintImportant("Souls has been updated!", "The change notes are on the workshop page.", "souls")
        end
    end
end

function souls_update_settings_globals()
    GlobalsSetValue("souls.collect_soul_from_entity", tostring(ModSettingGet("souls.collect_soul_from_entity")))
    GlobalsSetValue("souls.say_soul", tostring(ModSettingGet("souls.say_soul")))
    GlobalsSetValue("souls.say_consumed_soul", tostring(ModSettingGet("souls.say_consumed_soul")))
    GlobalsSetValue("souls.say_not_enough", tostring(ModSettingGet("souls.say_not_enough")))
    GlobalsSetValue("souls.enable_soul_shops", tostring(ModSettingGet("souls.enable_soul_shops")))
    GlobalsSetValue("souls.first_gui", tostring(ModSettingGet("souls.first_gui")))
    GlobalsSetValue("souls.total_boss", tostring(ModSettingGet("souls.total_boss")))
    GlobalsSetValue("souls.hats", tostring(ModSettingGet("souls.hats")))
    GlobalsSetValue("souls.souls_gui_key", tostring(ModSettingGet("souls.souls_gui_key")))
    GlobalsSetValue("souls.souls_wand_key", tostring(ModSettingGet("souls.souls_wand_key")))
    --GlobalsSetValue("souls.spell_spawn_chance_multiplier", tostring(ModSettingGet("souls.spell_spawn_chance_multiplier")))
    GlobalsSetValue("souls.enable_enemies", tostring(ModSettingGet("souls.enable_enemies")))
    --GlobalsSetValue("souls.enemy_puppet_master", tostring(ModSettingGet("souls.enemy_puppet_master")))
    --GlobalsSetValue("souls.enemy_soul_angry", tostring(ModSettingGet("souls.enemy_soul_angry")))
    --GlobalsSetValue("souls.enemy_soul_rogue", tostring(ModSettingGet("souls.enemy_soul_rogue")))
    --GlobalsSetValue("souls.enemy_soul_eye", tostring(ModSettingGet("souls.enemy_soul_eye")))
    GlobalsSetValue("souls.enable_hauntings", tostring(ModSettingGet("souls.enable_hauntings")))
    GlobalsSetValue("souls.animated_souls", tostring(ModSettingGet("souls.animated_souls")))
end

--ModMagicNumbersFileAdd("mods/souls/files/magic_numbers.xml")
ModMaterialsFileAdd("mods/souls/files/materials.xml")
ModMaterialsFileAdd("mods/souls/files/reactions.xml")

dofile_once("mods/souls/files/scripts/utils.lua")
dofile_once("mods/souls/files/scripts/souls.lua")

dofile_once("mods/souls/lib/injection.lua")

-- appends
ModLuaFileAppend("data/scripts/gun/gun_actions.lua", "mods/souls/files/actions.lua")
ModLuaFileAppend("data/scripts/perks/perk_list.lua", "mods/souls/files/perks.lua")
ModLuaFileAppend("data/scripts/status_effects/status_list.lua", "mods/souls/files/scripts/status_list.lua")
ModLuaFileAppend("data/scripts/items/drop_money.lua", "mods/souls/files/scripts/drop_money_append.lua")
ModLuaFileAppend("data/scripts/items/generate_shop_item.lua", "mods/souls/files/scripts/generate_shop_item_append.lua")
ModLuaFileAppend("data/scripts/gun/gun.lua", "mods/souls/files/scripts/gun_append.lua")

-- nxml
local nxml = dofile_once("mods/souls/lib/nxml.lua")

dofile_once("mods/souls/files/scripts/gizmo.lua")

dofile_once("mods/souls/files/scripts/create_sprites.lua")

-- biome things
local biomes = {
    {path = "data/scripts/biomes/coalmine.lua", script = "mods/souls/files/scripts/biome/coalmine.lua"},
    {path = "data/scripts/biomes/mountain_tree.lua", script = "mods/souls/files/scripts/biome/mountain_tree.lua"},
    {path = "data/scripts/biomes/the_end.lua", script = "mods/souls/files/scripts/biome/the_end.lua"},
}
for i,v in ipairs(biomes) do
    if ModTextFileGetContent(v.path) ~= nil then ModLuaFileAppend(v.path, v.script) end
end

-- enemies
if ModSettingGet("souls.enable_enemies") == true then
    local enemies = {
        {
            func_add = function()
                ModLuaFileAppend("data/scripts/biomes/wandcave.lua", "mods/souls/files/scripts/enemies/puppet_master_wandcave.lua")
                ModLuaFileAppend("data/scripts/biomes/wizardcave.lua", "mods/souls/files/scripts/enemies/puppet_master_wizardcave.lua")
            end,
            func_enabled = function() 
                --local prob_mult = tonumber(ModSettingGet("souls.enemy_puppet_master"))
                --if prob_mult > 0 then return true end
                return true
            end,
        },
        {
            func_add = function()
                ModLuaFileAppend("data/scripts/biomes/wizardcave.lua", "mods/souls/files/scripts/enemies/soul_angry_wizardcave.lua")
                ModLuaFileAppend("data/scripts/biomes/the_end.lua", "mods/souls/files/scripts/enemies/soul_angry_the_end.lua")
            end,
            func_enabled = function() 
                --local prob_mult = tonumber(ModSettingGet("souls.enemy_soul_angry"))
                --if prob_mult > 0 then return true end
                return true
            end,
        },
        {
            func_add = function()
                ModLuaFileAppend("data/scripts/biomes/the_end.lua", "mods/souls/files/scripts/enemies/soul_rogue_the_end.lua")
            end,
            func_enabled = function() 
                --local prob_mult = tonumber(ModSettingGet("souls.enemy_soul_rogue"))
                --if prob_mult > 0 then return true end
                return true
            end,
        },
        {
            func_add = function()
                ModLuaFileAppend("data/scripts/biomes/the_end.lua", "mods/souls/files/scripts/enemies/soul_eye_the_end.lua")
            end,
            func_enabled = function() 
                --local prob_mult = tonumber(ModSettingGet("souls.enemy_soul_eye"))
                --if prob_mult > 0 then return true end
                return true
            end,
        },
        {
            func_add = function()
                ModLuaFileAppend("data/scripts/biomes/fungiforest.lua", "mods/souls/files/scripts/enemies/gnomes_fungiforest.lua")
            end,
            func_enabled = function() 
                return ModSettingGet("souls.collect_soul_from_entity")
            end,
        },
    }
    for _, v in ipairs(enemies) do
        --[[if v.func_enabled() == true then
            v.func_add()
        end]]
        v.func_add()
    end
end

-- translations
local translations = ModTextFileGetContent("data/translations/common.csv")
if translations ~= nil then
	local translations_files = {
		"mods/souls/files/translations/translations.csv",
        "mods/souls/files/translations/spells.csv",
        "mods/souls/files/translations/souls.csv",
        "mods/souls/files/translations/items.csv",
        "mods/souls/files/translations/materials.csv",
        "mods/souls/files/translations/effects.csv",
        "mods/souls/files/translations/animals.csv",
        "mods/souls/files/translations/perks.csv",
	}
	for _,v in ipairs(translations_files) do
		while translations:find("\r\n\r\n") do
        	translations = translations:gsub("\r\n\r\n","\r\n")
    	end
    	local new_translations = ModTextFileGetContent(table.concat({v}))
    	translations = translations .. new_translations
	end
	ModTextFileSetContent("data/translations/common.csv", translations)
end

-- idk???
--[[local content = ModTextFileGetContent("data/biome/_biomes_all.xml")
local xml = nxml.parse(content)
xml:add_children(nxml.parse_many[[
    <Biome height_index="0" color="ff3fe2df" biome_filename="mods/souls/files/biome/soulbiome/biome.xml" />
)
ModTextFileSetContent("data/biome/_biomes_all.xml", tostring(xml))]]

-- pixel scenes (thanks graham)
local function add_scene(table)
	local biome_path = ModIsEnabled("noitavania") and "mods/noitavania/data/biome/_pixel_scenes.xml" or "data/biome/_pixel_scenes.xml"
	local content = ModTextFileGetContent(biome_path)
	local string = "<mBufferedPixelScenes>"
	local worldsize = ModTextFileGetContent("data/compatibilitydata/worldsize.txt") or 35840
	for i = 1, #table do
		string = string .. [[<PixelScene pos_x="]] .. table[i][1] .. [[" pos_y="]] .. table[i][2] .. [[" just_load_an_entity="]] .. table[i][3] .. [["/>]]
		if table[i][4] then
			-- make things show up in first 2 parallel worlds
			-- hopefully this won't cause too much lag when starting a run
			string = string .. [[<PixelScene pos_x="]] .. table[i][1] + worldsize .. [[" pos_y="]] .. table[i][2] .. [[" just_load_an_entity="]] .. table[i][3] .. [["/>]]
			string = string .. [[<PixelScene pos_x="]] .. table[i][1] - worldsize .. [[" pos_y="]] .. table[i][2] .. [[" just_load_an_entity="]] .. table[i][3] .. [["/>]]
			string = string .. [[<PixelScene pos_x="]] .. table[i][1] + worldsize * 2 .. [[" pos_y="]] .. table[i][2] .. [[" just_load_an_entity="]] .. table[i][3] .. [["/>]]
			string = string .. [[<PixelScene pos_x="]] .. table[i][1] - worldsize * 2 .. [[" pos_y="]] .. table[i][2] .. [[" just_load_an_entity="]] .. table[i][3] .. [["/>]]
		end
	end
	content = content:gsub("<mBufferedPixelScenes>", string)
	ModTextFileSetContent(biome_path, content)
end
local scenes = {}
local possible_scenes = {
    --[[{ -- this is the old one
        scene = {13080, 1650, "mods/souls/files/biome/souldoor/souldoor.xml", true},
        func = function() return ModSettingGet("souls.enable_souldoor") end,
    },]]
    { -- this is the new one
        scene = {13080, 1650, "mods/souls/files/biome/gate/gate.xml", true},
        func = function() return ModSettingGet("souls.enable_souldoor") end,
    },
    {
        scene = {-1568, -400, "mods/souls/files/biome/soulplace/place.xml", false},
        func = function() return ModSettingGet("souls.enable_soulplace") end,
    },
    {
        scene = {-1144, -455, "mods/souls/files/biome/soulplace/sign.xml", false},
        func = function() return ModSettingGet("souls.enable_soulplace") end,
    },
    {
        scene = {-270, 18100, "mods/souls/files/biome/amphitheatre/amphitheatre.xml", false},
        func = function() return ModSettingGet("souls.enable_amphitheatre") end,
    },
    {
        scene = {0, 19500, "mods/souls/files/biome/soulshop/soulshop.xml", true},
        func = function() return ModSettingGet("souls.enable_shop_structure") end,
    },
    {
        scene = {-2470, 3170, "mods/souls/files/biome/fountain/fountain.xml", true},
        func = function() return ModSettingGet("souls.enable_fountain_structure") end,
    },
    {
        scene = {-2980, 3800, "mods/souls/files/biome/bansheeplace/bansheeplace.xml", true},
        func = function() return ModSettingGet("souls.enable_banshee") end,
    },
    {
        scene = {-2400, 3800, "mods/souls/files/biome/lanternplace/lanternplace.xml", true},
        func = function() return ModSettingGet("souls.enable_banshee") end,
    },
    --[[{
        scene = {5800, 1600, "mods/souls/files/biome/curseroom/curseroom.xml", false},
        func = function() return ModSettingGet("souls.enable_curseroom") end,
    },]]
}
for _,v in ipairs(possible_scenes) do
    if v.func() then table.insert(scenes, v.scene) end
end
add_scene(scenes)

-- shaders (ty nathan)
inject(args.StringFile, modes.PREPEND, "data/shaders/post_final.frag", "// liquid distortion", "mods/souls/files/shaders/pre.frag")
inject(args.StringFile, modes.PREPEND, "data/shaders/post_final.frag", "gl_FragColor", "mods/souls/files/shaders/post.frag")
inject(args.StringFile, modes.PREPEND, "data/shaders/post_final.frag", "varying vec2 tex_coord_fogofwar;", "mods/souls/files/shaders/global.frag")
GameSetPostFxParameter("souls_boss_soul_effect_amount", 0, 0, 0, 0)
GameSetPostFxParameter("souls_trip", 0, 0, 0, 0)

-- glimmers expanded
if ModIsEnabled("GlimmersExpanded") then
	ModLuaFileAppend("mods/GlimmersExpanded/files/lib/glimmer_data.lua", "mods/souls/files/scripts/glimmersexpanded.lua")
end

-- meta leveling
--[[if ModIsEnabled("meta_leveling") then
    ModLuaFileAppend("mods/meta_leveling/files/for_modders/rewards_append.lua", "mods/souls/files/scripts/ml_rewards.lua")
    ModLuaFileAppend("mods/meta_leveling/files/for_modders/progress_appends.lua", "mods/souls/files/scripts/ml_progress.lua")
    --ModLuaFileAppend("mods/meta_leveling/files/for_modders/stats_append.lua", "mods/souls/files/scripts/ml_stats.lua")
end]]

if ModIsEnabled("cheatgui") then
	ModLuaFileAppend("data/hax/special_spawnables.lua", "mods/souls/files/scripts/cheatgui_special_spawnables.lua")
end

if ModIsEnabled("foolish_flame") then
	ModLuaFileAppend("mods/foolish_flame/files/scripts/bounty_rewards.lua", "mods/souls/files/scripts/ff_bounty_rewards.lua")
end

if ModIsEnabled("anvil_of_destiny") then
    ModLuaFileAppend("mods/anvil_of_destiny/files/scripts/modded_content.lua", "mods/souls/files/scripts/anvil_of_destiny.lua")
end

--[[if ModIsEnabled("parallel_parity") then -- UserK? I barely know her!
    ModLuaFileAppend("mods/parallel_parity/settings.lua", "mods/souls/files/scripts/parallel_parity_settings.lua")
    ModLuaFileAppend("mods/parallel_parity/data.lua", "mods/souls/files/scripts/parallel_parity_data.lua")
end]]

dofile_once("mods/souls/files/scripts/souls_gui.lua")

function OnWorldPreUpdate()
    if GameHasFlagRun("souls_init") then
        SoulsGuiUpdate()
    end
end

-- player
function OnPlayerSpawned(player)
    dofile_once("mods/souls/files/scripts/souls.lua")

    local px, py = EntityGetTransform(player)

    souls_version_update(px, py)

    if GameHasFlagRun("souls_init") then return end

    SoulsInit(player)

    souls_update_settings_globals()

    GlobalsSetValue("souls.amphitheatre_enemy_count", "10")
    GlobalsSetValue("souls.bosses_revived", "0")
    GlobalsSetValue("souls.hauntings_killed", "0")
    GlobalsSetValue("souls.shifted_frame", "0")
    GlobalsSetValue("souls.free_tome_upgrades", "0")
    
    EntityAddComponent2(player, "LuaComponent", {
        script_damage_about_to_be_received = "mods/souls/files/scripts/player_damage_handler.lua",
        script_damage_received = "mods/souls/files/scripts/player_damage_handler.lua",
    })

    EntityAddComponent2(player, "LuaComponent", {
        script_source_file = "mods/souls/files/scripts/player_everyframe.lua",
        execute_every_n_frame = 1,
    })

    GameAddFlagRun("souls_init")
end

-- genomes
dofile_once("mods/souls/files/scripts/genomes.lua")

function OnPausedChanged(is_paused, is_inventory_pause)
    if is_paused then
        souls_update_settings_globals()
    end
end