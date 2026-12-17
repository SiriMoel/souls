dofile("data/scripts/lib/mod_settings.lua")
dofile_once("data/scripts/lib/utilities.lua")
--dofile_once("mods/souls/files/scripts/keys.lua")

skeys = {
    [4] = "A",
    [5] = "B",
    [6] = "C",
    [7] = "D",
    [8] = "E",
    [9] = "F",
    [10] = "G",
    [11] = "H",
    [12] = "I",
    [13] = "J",
    [14] = "K",
    [15] = "L",
    [16] = "M",
    [17] = "N",
    [18] = "O",
    [19] = "P",
    [20] = "Q",
    [21] = "R",
    [22] = "S",
    [23] = "T",
    [24] = "U",
    [25] = "V",
    [26] = "W",
    [27] = "X",
    [28] = "Y",
    [29] = "Z",
    [30] = "1",
    [31] = "2",
    [32] = "3",
    [33] = "4",
    [34] = "5",
    [35] = "6",
    [36] = "7",
    [37] = "8",
    [38] = "9",
    [39] = "0",
    [40] = "Return",
    [42] = "Back",
    [43] = "Tab",
    [44] = "Space",
    [45] = "-",
    [46] = "=",
    [47] = "[",
    [48] = "]",
    [49] = [[\]],
    [51] = ";",
    [52] = "'",
    [53] = ",",
    [54] = "~",
    [55] = ".",
    [56] = "/",
    [57] = "CAPS",
    [73] = "Ins",
    [74] = "Home",
    [75] = "PgUp",
    [76] = "Del",
    [77] = "End",
    [78] = "PgDown",
    [79] = "Right",
    [80] = "Left",
    [81] = "Down",
    [82] = "Up",
    [83] = "Num",
    [84] = "KpDiv",
    [85] = "KpMult",
    [86] = "KpMinus",
    [87] = "KpPlus",
    [88] = "KpEnter",
    [89] = "Kp1",
    [90] = "Kp2",
    [91] = "Kp3",
    [92] = "Kp4",
    [93] = "Kp5",
    [94] = "Kp6",
    [95] = "Kp7",
    [96] = "Kp8",
    [97] = "Kp9",
    [98] = "Kp0",
    [99] = "Kp.",
    [103] = "KpEquals",
}

function mod_setting_bool_souls(mod_id, gui, in_main_menu, im_id, setting)
	local value = ModSettingGetNextValue( mod_setting_get_id(mod_id,setting) )
	if type(value) ~= "boolean" then value = setting.value_default or false end

	local text = "" 

    if in_main_menu then
		text = value and "ON!" or "Off"
	else
        text = GameTextGet(value and "$souls_setting_on" or "$souls_setting_off")
    end

    if value then
        GuiColorSetForNextWidget(gui, 0.6, 1.0, 1.0, 1.0)
    else
        GuiColorSetForNextWidget(gui, 0.6, 0.4, 0.4, 1.0)
    end

	GuiText(gui, mod_setting_group_x_offset, 0, text, 1, "", true)

    GuiColorSetForNextWidget(gui, 0.6, 0.6, 0.6, 1)

    local clicked,right_clicked = GuiButton(gui, im_id, mod_setting_group_x_offset + 24, -11, setting.ui_name)

    GuiColorSetForNextWidget(gui, 1, 1, 1, 1)

    if clicked then
		ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), not value, false)
		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, not value)
	end
	if right_clicked then
		local new_value = setting.value_default or false
		ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), new_value, false)
		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, new_value)
	end

	mod_setting_tooltip(mod_id, gui, in_main_menu, setting)
end

function mod_setting_bool_souls_enemy(mod_id, gui, in_main_menu, im_id, setting)
	local value = ModSettingGetNextValue( mod_setting_get_id(mod_id,setting) )
	if type(value) ~= "boolean" then value = setting.value_default or false end

    setting.souls_view = setting.souls_view or false

    local text = "" 
    if in_main_menu then
		text = value and "ON!" or "Off"
	else
        text = GameTextGet(value and "$souls_setting_on" or "$souls_setting_off")
    end
    if value then
        GuiColorSetForNextWidget(gui, 0.6, 1.0, 1.0, 1.0)
    else
        GuiColorSetForNextWidget(gui, 0.6, 0.4, 0.4, 1.0)
    end
	GuiText(gui, mod_setting_group_x_offset, 0, text, 1, "", true)

    local view_image = setting.souls_view and (setting.enemy_icon or "mods/souls/files/ui_gfx/soul_mask.png") or "mods/souls/files/ui_gfx/enemy_icon.png"
    local view_clicked = GuiImageButton(gui, im_id, mod_setting_group_x_offset + 20, -11, "", view_image)

    if view_clicked then
        setting.souls_view = not setting.souls_view
    end

    if setting.souls_view then
        GuiColorSetForNextWidget(gui, 0.57, 1.0, 0.78, 1.0)
        local enemy_text = setting.enemy_name .. ". "
        local clicked, right_clicked = GuiButton(gui, im_id + 1, mod_setting_group_x_offset + 31, -11, enemy_text)

        mod_setting_tooltip(mod_id, gui, in_main_menu, setting)

        local enemy_text_width = GuiGetTextDimensions(gui, enemy_text)
        GuiColorSetForNextWidget(gui, 0.25, 0.7, 0.89, 1.0)
        --local clicked2, right_clicked2 = GuiButton(gui, im_id + 1, mod_setting_group_x_offset + 31 + enemy_text_width, -11, setting.enemy_desc)
        --clicked = clicked or clicked2
        GuiText(gui, mod_setting_group_x_offset + 31 + enemy_text_width, -11, setting.enemy_desc, 1, "", true)
        right_clicked = right_clicked or right_clicked2
        if clicked then
		    ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), not value, false)
    		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, not value)
	    end
	    if right_clicked then
		    local new_value = setting.value_default or false
		    ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), new_value, false)
    		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, new_value)
	    end
    else
        GuiColorSetForNextWidget(gui, 0.6, 0.6, 0.6, 1)
        local clicked, right_clicked = GuiButton(gui, im_id + 1, mod_setting_group_x_offset + 31, -11, setting.ui_name)
        if clicked then
		    ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), not value, false)
    		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, not value)
	    end
	    if right_clicked then
		    local new_value = setting.value_default or false
		    ModSettingSetNextValue(mod_setting_get_id(mod_id,setting), new_value, false)
    		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, new_value)
	    end

        mod_setting_tooltip(mod_id, gui, in_main_menu, setting)
    end

    --GuiColorSetForNextWidget(gui, 1, 1, 1, 1)
end

function mod_setting_enum_souls(mod_id, gui, in_main_menu, im_id, setting)
	local value = ModSettingGetNextValue( mod_setting_get_id(mod_id,setting) )
	if type(value) ~= "string" then value = setting.value_default or "" end

	local value_id = 1
	for i,val in ipairs(setting.values) do
		if val[1] == value then
			value_id = i
			break
		end
	end

	local text = setting.values[value_id][2]

    local p = value_id / #setting.values

    GuiColorSetForNextWidget(gui, 0.7 - 0.4 * p, 0.3 + 0.4 * p, 0.6 + 0.4 * p, 1.0)

	GuiText(gui, mod_setting_group_x_offset, 0, text, 1, "", true)
	
    GuiColorSetForNextWidget(gui, 0.6, 0.6, 0.6, 1)

    local clicked,right_clicked = GuiButton(gui, im_id, mod_setting_group_x_offset + 24, -11, setting.ui_name)

    GuiColorSetForNextWidget(gui, 1, 1, 1, 1)

    if clicked then
		local value_old = value
		value_id = value_id + 1
		if value_id > #(setting.values) then
			value_id = 1
		end
		value = setting.values[value_id][1]
		ModSettingSetNextValue( mod_setting_get_id(mod_id,setting), value, false  )
		mod_setting_handle_change_callback( mod_id, gui, in_main_menu, setting, value_old, value )
	end
	if right_clicked and setting.value_default then
		ModSettingSetNextValue( mod_setting_get_id(mod_id,setting), setting.value_default, false  )
		mod_setting_handle_change_callback( mod_id, gui, in_main_menu, setting, value, setting.value_default )
	end

	mod_setting_tooltip( mod_id, gui, in_main_menu, setting )
end

function mod_setting_category_button_souls(mod_id, gui, im_id, im_id2, category, in_main_menu, souls_category_num)
	local image_file = "mods/souls/files/ui_gfx/button_fold_close.png"
	if category._folded then
		image_file = "mods/souls/files/ui_gfx/button_fold_open.png"
        if not in_main_menu then
            dofile_once("mods/souls/files/scripts/souls.lua")
            local soul_types = {
                "bat",
                "fly",
                "friendly",
                "mage",
                "orcs",
                "slimes",
                "spider",
                "zombie",
                "worm",
                "fungus",
                "ghost",
            }
            image_file = "mods/souls/files/soul_sprites/" .. soul_types[souls_category_num] .. ".png"
        end
	end

	GuiLayoutBeginHorizontal(gui, 0, 0)
	GuiIdPush(gui, 892304589)

    GuiOptionsAddForNextWidget(gui, GUI_OPTION.DrawActiveWidgetCursorOff)
	GuiOptionsAddForNextWidget(gui, GUI_OPTION.NoPositionTween)
	local clicked2 = GuiImageButton(gui, im_id2, 0, 0, "", image_file)

	--GuiOptionsAddForNextWidget( gui, GUI_OPTION.DrawSemiTransparent )
    GuiColorSetForNextWidget(gui, 0.7, 0.7, 0.7, 0.8)
	local clicked1 = GuiButton(gui, im_id, mod_setting_group_x_offset + 3, 0, category.ui_name)
    GuiColorSetForNextWidget(gui, 1, 1, 1, 1)
	if is_visible_string(category.ui_description) then
		GuiTooltip(gui, category.ui_description, "")
	end

	if is_visible_string(category.ui_description) then
		GuiTooltip(gui, category.ui_description, "")
	end

	local clicked = clicked1 or clicked2
	if clicked then
		category._folded = not category._folded
	end

	GuiIdPop(gui)
	GuiLayoutEnd(gui)

	return clicked
end

function mod_setting_souls_key_magic(mod_id, gui, in_main_menu, im_id, setting)
	local value = ModSettingGetNextValue(mod_setting_get_id(mod_id, setting))
	if type(value) ~= "boolean" then value = setting.value_default or false end

    local key_now = ModSettingGetNextValue(setting.key_setting)

    local key_string = (skeys[key_now] ~= nil) and ("[" .. skeys[key_now] .. "]") or "???"

    local text = value and "!!! " or key_string

    if value then
        GuiColorSetForNextWidget(gui, 1.0, 0.4, 0.7, 1.0)
    else
        GuiColorSetForNextWidget(gui, 0.6, 1.0, 1.0, 1.0)
    end

	GuiText(gui, mod_setting_group_x_offset, 0, text, 1, "", true)

    GuiColorSetForNextWidget(gui, 0.6, 0.6, 0.6, 1.0)

    local text_offset = math.max(GuiGetTextDimensions(gui, text) + 4, 24)

    local clicked, right_clicked = GuiButton(gui, im_id, mod_setting_group_x_offset + text_offset, -11, setting.ui_name)

    GuiColorSetForNextWidget(gui, 1, 1, 1, 1)

    local set_key

    if value then
        for key = 4, 103 do
            if skeys[key] ~= nil and InputIsKeyDown(key) then
                set_key = key
                break
            end
        end
        if set_key ~= nil then
            ModSettingSetNextValue(setting.key_setting, set_key, false)
            ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), false, false)
        end
    end

    if clicked then
		ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), not value, false)
		mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, value, not value)
	end
    if right_clicked then
        ModSettingSetNextValue(setting.key_setting, setting.key_setting_default, false)
        ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), false, false)
        mod_setting_handle_change_callback(mod_id, gui, in_main_menu, setting, false, setting.value_default)
    end

	mod_setting_tooltip(mod_id, gui, in_main_menu, setting)
end

function mod_setting_change_callback(mod_id, gui, in_main_menu, setting, old_value, new_value)

end

local mod_id = "souls"
mod_settings_version = 3
mod_settings = {
    {
        id = "version",
        ui_name = "Version",
        ui_description = "Version",
        value_default = 6.00,
        hidden = true,
    },
    {
        category_id = "souls_controls",
        ui_name = "Controls",
        ui_description = "Bind keys!!!",
        foldable = true,
        _folded = true,
        settings = {
            {
		        id = "souls_gui_key",
		        ui_name = "Souls Gui Key",
		        value_default = 29,
		        hidden = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
	        },
            {
                id = "set_gui_key",
                ui_name = "Open GUI",
                ui_description = "Click this and then press the desired key.\nThis opens the Souls GUI.",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_souls_key_magic,
                key_setting = "souls.souls_gui_key",
                key_setting_default = 29,
            },
            {
		        id = "souls_wand_key",
		        ui_name = "Souls Wand Key",
		        value_default = 25,
		        hidden = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
	        },
            {
                id = "set_wand_key",
                ui_name = "Select item soul type",
                ui_description = "Click this and then press the desired key.\nThis lets you select what soul type is consumed by a wand or other item.",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_souls_key_magic,
                key_setting = "souls.souls_wand_key",
                key_setting_default = 25,
            },
        },
    },
    {
        category_id = "souls_comms",
        ui_name = "Alerts",
        ui_description = "What do you want to be told?",
        foldable = true,
        _folded = true,
        settings = {
            {
                id = "say_soul",
                ui_name = "Acquired souls",
                ui_description = "If you want to be told what souls you acquire.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "say_used",
                ui_name = "Souls used",
                ui_description = "If you want to be told how many souls are consumed when you cast spells.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            --[[{
                id = "say_consumed_soul",
                ui_name = "Say consumed soul",
                ui_description = "If you want to be told what souls you consume when using adaptive spells.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },]]
            {
                id = "say_not_enough",
                ui_name = "Not enough souls",
                ui_description = "If you want to be told when you don't have enough souls when casting spells.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
        },
    },
    {
        category_id = "souls_counts",
        ui_name = "GUI Settings",
        ui_description = "Souls GUI settings...",
        foldable = true,
        _folded = true,
        settings = {
            {
                id = "total_boss",
                ui_name = "Include boss souls in total soul count",
                ui_description = "Boss souls aren't normally consumed like other souls.",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "animated_souls",
                ui_name = "Animated souls",
                ui_description = "Should souls be animated in the GUI?",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "hats",
                ui_name = "Enable hats",
                ui_description = "Some souls have an unlockable hat in the GUI.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "first_gui",
                ui_name = "Legacy GUI",
                ui_description = "Display soul counts in the bottom right corner of the screen.",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
        },
    },
    {
        category_id = "souls_structures",
        ui_name = "Structures",
        ui_description = "Toggle the structures of this mod.\nWarning: Disabling structures will interfere with some content in the mod.",
        foldable = true,
        _folded = true,
        settings = {
            {
                id = "enable_soulplace",
                ui_name = "Tree room",
                ui_description = "This structure contains the Soul Tome.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "enable_souldoor",
                ui_name = "Void Gate",
                ui_description = "This structure is used to trade souls for various spells & items.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "enable_amphitheatre",
                ui_name = "Theatre",
                ui_description = "Souls can be used here to challenge enemies for various rewards.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "enable_shop_structure",
                ui_name = "Soul Shop",
                ui_description = "This structure contains a selection of spells that are bought with souls.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "enable_fountain_structure",
                ui_name = "Fountain",
                ui_description = "This structure provides recipes for a specific material.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            --[[{
                id = "enable_curseroom",
                ui_name = "Soul Curse room",
                ui_description = "Should this structure appear?",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },]]
        },
    },
    {
        category_id = "souls_enemies",
        ui_name = "Enemies",
        ui_description = "Adjust the spawning of the mod's enemies.",
        foldable = true,
        _folded = true,
        settings = {
            {
                id = "enable_enemies",
                ui_name = "Enemies",
                ui_description = "Should this mod's enemies spawn?",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "e_puppet_master",
                ui_name = "Nukkejenmestari",
                ui_description = "Should the Souls Master spawn?",
                enemy_name = "Nukkejenmestari",
                enemy_desc = "Found in the Magical Temple and the Wizard's Den.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_puppet_master.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "e_soul_angry",
                ui_name = "Ilkeä naama",
                ui_description = "Should the Angry Soul spawn?",
                enemy_name = "Ilkeä naama",
                enemy_desc = "Found in the Wizard's Den and The Work.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_soul_angry.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "e_soul_rogue",
                ui_name = "Roisto sielu",
                ui_description = "Should the Rogue Soul spawn?",
                enemy_name = "Roisto sielu",
                enemy_desc = "A soul that escaped from the void. Found in The Work.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_soul_rogue.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "e_soul_eye",
                ui_name = "Sielun silmä",
                ui_description = "Should the Soul Eye spawn?",
                enemy_name = "Sielun silmä",
                enemy_desc = "A scout sent from the void. Found in The Work.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_soul_eye.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "e_gnome",
                ui_name = "Viikatemies",
                ui_description = "Should reaper gnomes spawn?",
                enemy_name = "Viikatemies",
                enemy_desc = "A soul-hungry critter. Found in the Overgrown Cavern.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_gnome.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "enable_hauntings",
                ui_name = "Hauntings",
                ui_description = "An optional encounter in some Orb Rooms.",
                enemy_name = "Sielu",
                enemy_desc = "A resident of the void.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_haunting.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
            {
                id = "enable_banshee",
                ui_name = "Huutava sielu",
                ui_description = "A boss...",
                enemy_name = "Huutava sielu",
                enemy_desc = "A boss. Found in the Magical Temple.",
                enemy_icon = "mods/souls/files/ui_gfx/enemy_icons/souls_boss_banshee.png",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_bool_souls_enemy,
            },
        },
    },
    {
        category_id = "misc",
        ui_name = "Miscellaneous",
        ui_description = "More settings!",
        foldable = true,
        _folded = true,
        settings = {
            {
                id = "update_informing",
                ui_name = "Update informing",
                ui_description = "Do you want to be told when Souls is updated?",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "collect_soul_from_entity",
                ui_name = "Soul pickup",
                ui_description = "Should souls have to be picked up to be collected?\nThe mod is designed around this setting being on.\nA small portion of the mod's content will be affected if it isn't.",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            {
                id = "enable_soul_shops",
                ui_name = "Purchase items with souls",
                ui_description = "Should some items be bought with souls instead of gold?",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                ui_fn = mod_setting_bool_souls,
            },
            --[[{
                id = "starting_souls",
                ui_name = "Start with souls",
                ui_description = "How many souls you want to start with (this is kinda cheaty).",
                value_default = "0",
                values = {{"0", "0"}, {"10", "10"}, {"20", "20"}, {"30", "30"}, {"40", "40"}, {"50", "50"}, {"60", "60"}, {"70", "70"}, {"80", "80"}, {"90", "90"}, {"100", "100"}},
                scope = MOD_SETTING_SCOPE_NEW_GAME,
                ui_fn = mod_setting_enum_souls,
            },]]
            --[[{
                id = "green",
                ui_name = "Green mode",
                ui_description = "Green mode",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME_RESTART,
                ui_fn = mod_setting_bool_souls,
            },]]
        },
    },
}

function ModSettingsUpdate( init_scope )
	local old_version = mod_settings_get_version( mod_id )
	mod_settings_update( mod_id, mod_settings, init_scope )
end

function ModSettingsGuiCount()
	return mod_settings_gui_count( mod_id, mod_settings )
end

function souls_mod_settings_gui( mod_id, settings, gui, in_main_menu )
	local im_id = 1
    local function get_im_id()
        im_id = im_id + 1
        return im_id
    end
    local souls_category_num = 0

	for i,setting in ipairs(settings) do
		if setting.category_id ~= nil then
			-- setting category
			GuiIdPush( gui, get_im_id() )
			if setting.foldable then
				local im_id2 = im_id
				--im_id = im_id + 1
                souls_category_num = souls_category_num + 1
				local clicked_category_heading = mod_setting_category_button_souls(mod_id, gui, get_im_id(), im_id2, setting, in_main_menu, souls_category_num)
				if not setting._folded then
					GuiAnimateBegin( gui )
					GuiAnimateAlphaFadeIn( gui, 3458923234, 0.1, 0.0, clicked_category_heading )
					mod_setting_group_x_offset = mod_setting_group_x_offset + 6
					souls_mod_settings_gui( mod_id, setting.settings, gui, in_main_menu )
					mod_setting_group_x_offset = mod_setting_group_x_offset - 6
					GuiAnimateEnd( gui )
					GuiLayoutAddVerticalSpacing( gui, 4 )
				end
			else
				GuiOptionsAddForNextWidget( gui, GUI_OPTION.DrawSemiTransparent )
				GuiText( gui, mod_setting_group_x_offset, 0, setting.ui_name )
				if is_visible_string( setting.ui_description ) then
					GuiTooltip( gui, setting.ui_description, "" )
				end
				mod_setting_group_x_offset = mod_setting_group_x_offset + 2
				souls_mod_settings_gui( mod_id, setting.settings, gui, in_main_menu )
				mod_setting_group_x_offset = mod_setting_group_x_offset - 2
				GuiLayoutAddVerticalSpacing( gui, 4 )
			end
			GuiIdPop( gui )
		else
			-- setting
			local auto_gui = setting.ui_fn == nil
			local visible = (setting.hidden == nil or not setting.hidden)
			if auto_gui and visible then
				local value_type = type(setting.value_default)
				if setting.not_setting then
					mod_setting_title( mod_id, gui, in_main_menu, get_im_id(), setting )
				elseif value_type == "boolean" then
					mod_setting_bool( mod_id, gui, in_main_menu, get_im_id(), setting )
				elseif value_type == "number" then
					mod_setting_number( mod_id, gui, in_main_menu, get_im_id(), setting )
				elseif value_type == "string" and setting.values ~= nil then
					mod_setting_enum( mod_id, gui, in_main_menu, get_im_id(), setting )
				elseif value_type == "string" then
					mod_setting_text( mod_id, gui, in_main_menu, get_im_id(), setting )
				end
			elseif visible then
				setting.ui_fn( mod_id, gui, in_main_menu, get_im_id(), setting )
			end
		end

		im_id = im_id+1
	end
end

function ModSettingsGui(gui, in_main_menu)
	souls_mod_settings_gui(mod_id, mod_settings, gui, in_main_menu)
end