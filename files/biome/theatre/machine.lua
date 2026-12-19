dofile_once("mods/souls/files/scripts/souls.lua")
dofile_once("mods/souls/files/biome/theatre/theatre_options.lua")

local this = GetUpdatedEntityID()
local x, y = EntityGetTransform(this)
local theatre = EntityGetClosestWithTag(x, y, "souls_theatre")

theatre_gui = nil

local function text_outline(text, tx, ty, z)
    local dist = 1
    local pos = { -- box :)
        {tx - dist, ty - dist}, {tx, ty - dist}, {tx + dist, ty - dist},
        {tx - dist, ty},                                {tx + dist, ty},
        {tx - dist, ty + dist}, {tx, ty + dist}, {tx + dist, ty + dist},
    }
    for i = 1, #pos do
        GuiColorSetForNextWidget(theatre_gui, 0.1, 0.1, 0.1, 1.0)
        GuiZSetForNextWidget(theatre_gui, z + 0.1)
        GuiText(theatre_gui, pos[i][1], pos[i][2], text)
    end
end

function TheatreGuiUpdate(player)
    theatre_gui = theatre_gui or GuiCreate()

    GuiStartFrame(theatre_gui)

    local gui_id = 0
    local function get_gui_id()
        gui_id = gui_id + 1
        return gui_id
    end

    local screen_width, screen_height = GuiGetScreenDimensions(theatre_gui)
    local cam_x, cam_y = GameGetCameraPos()
    local _, _, cam_w, cam_h = GameGetCameraBounds()
    local draw_pos = {
        x = (x - (cam_x - cam_w/2)) / (cam_w),
        y = (y + 14 - (cam_y - cam_h/2)) / (cam_h),

    }
    local gui_x = screen_width * draw_pos.x
    local gui_y = screen_height * draw_pos.y

    GuiIdPushString(theatre_gui, "theatre_gui_" .. this)

    local soul_types, all_soul_types, shifts = GetSoulTypes()
    local soulcounts = SoulCounts()

    GuiOptionsAdd(theatre_gui, GUI_OPTION.NoPositionTween)

    local title_text = "Use souls to challenge enemies for various rewards..."
    local title_text_width = GuiGetTextDimensions(theatre_gui, title_text)
    text_outline(title_text, gui_x - title_text_width * 0.5, gui_y - 15, 5)
    GuiZSetForNextWidget(theatre_gui, 5)
    GuiText(theatre_gui, gui_x - title_text_width * 0.5, gui_y - 15, title_text)

    local c_width = 80
    local opts_count = #theatre_options -- update this when/if i add unlockable challenges
    for i = 1, opts_count do
        local c = theatre_options[i]

        local c_pos = {
            x = gui_x - (opts_count + 1) * 0.5 * c_width + c_width * i,
            y = gui_y
        }

        GuiZSetForNextWidget(theatre_gui, 5)
        GuiImage(theatre_gui, get_gui_id(), c_pos.x - 40, c_pos.y, "mods/souls/files/biome/theatre/gui/bg.png", 1, 2, 2, 0)

        GuiZSetForNextWidget(theatre_gui, 4)
        local button = GuiImageButton(theatre_gui, get_gui_id(), c_pos.x - 20, c_pos.y, "", c.icon)

        local name_text = GameTextGetTranslatedOrNot(c.name)
        local name_width = GuiGetTextDimensions(theatre_gui, name_text)
        text_outline(name_text, c_pos.x - name_width * 0.5, c_pos.y + 48, 3)
        GuiZSetForNextWidget(theatre_gui, 3)
        GuiColorSetForNextWidget(theatre_gui, 1.0, 1.0, 1.0, 1.0)
        GuiText(theatre_gui, c_pos.x - name_width * 0.5, c_pos.y + 48, name_text)

        local affordable = true
        for ii = 1, #c.price do
            local p = c.price[ii]
            local soul = p[1]
            local price = p[2]
            if shifts[soul] ~= nil then soul = shifts[soul] end
            GuiImage(theatre_gui, get_gui_id(), c_pos.x - 7, c_pos.y + 50 + 17 * ii, "mods/souls/files/soul_sprites/souls.xml", 1, 1.5, 1.5, 0, GUI_RECT_ANIMATION_PLAYBACK.Loop, soul)
            local price_text = "x" .. tostring(price)
            local text_x = c_pos.x + 9
            local text_y = c_pos.y + 52 + 17 * ii
            text_outline(price_text, text_x, text_y, 0)
            if (soul == "soul" and soulcounts["total"] >= price) or ((soulcounts[tostring(soul)] or 0) >= price) then
                GuiColorSetForNextWidget(theatre_gui, 0.25, 0.89, 0.87, 1.0)
            else
                GuiColorSetForNextWidget(theatre_gui, 0.7, 0.4, 0.55, 1.0)
                affordable = false
            end
            GuiText(theatre_gui, text_x, text_y, price_text)
        end

        if button then
            GamePlaySound("data/audio/Desktop/projectiles.bank", "projectiles/enlightened_laser/launch_dark", x, y)
            if affordable then
                for ii = 1, #c.price do
                    local p = c.price[ii]
                    if p[1] == "soul" then
                        SpellUseSouls(player, p[2])
                    else
                        SpellUseSpecificSouls(player, {[tostring(p[1])] = p[2]})
                    end
                    dofile_once("mods/souls/files/biome/theatre/begin.lua")(theatre, this, i)
                end
            else
                SoulsPrint("You do not have enough souls for this.")
            end
        end
    end

    GuiIdPop(theatre_gui)
end

local comp_theatre = EntityGetFirstComponentIncludingDisabled(theatre, "VariableStorageComponent", "theatre_challenge")
local current_challenge = ComponentGetValue2(comp_theatre, "value_int")
if current_challenge == 0 then
    local targets = EntityGetInRadiusWithTag(x, y, 14, "player_unit") or {}
    local targets2 = EntityGetInRadiusWithTag(x, y, 20, "souls_theatre_chest") or {}
    if #targets > 0 and #targets2 == 0 then
        TheatreGuiUpdate(targets[1])
    else
        GuiDestroy(theatre_gui)
    end
end