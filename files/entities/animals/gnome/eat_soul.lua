local this = GetUpdatedEntityID()
local comp_frame = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "frame_ate")
local frame_ate = ComponentGetValue2(comp_frame, "value_int")

local frame_now = GameGetFrameNum()

if frame_now >= frame_ate + 30 then
    local x, y = EntityGetTransform(this)

    local targets = EntityGetInRadiusWithTag(x, y, 8, "souls_soul") or {}
    if #targets > 0 then
        local target = targets[1]
        if not EntityHasTag(target, "souls_gate_shop_item") and not EntityHasTag(target, "souls_void_soul") then
            SetRandomSeed(x + frame_now + this, y)
            GamePlayAnimation(this, "bite", 11)
            GamePlaySound("data/audio/Desktop/animals.bank", "animals/generic/attack_bite", x, y)
            local new_gnome = EntityLoad("data/entities/animals/souls_gnome.xml", x + Random(-3, 3), y - 2 + Random(-3, 1))
            ComponentSetValue2(comp_frame, "value_int", frame_now)
            EntityKill(target)
        end
    end

    local gnomes = EntityGetInRadiusWithTag(x, y, 160, "souls_gnome") or {}
    if #gnomes >= 5 then
        local targets2 = EntityGetInRadiusWithTag(x, y, 8, "player_unit") or {}
        if #targets2 > 0 then
            local player = targets2[1]
            GamePlayAnimation(this, "bite", 11)
            EntityInflictDamage(player, 0.2, "DAMAGE_BITE", "The gnomes ate your soul.", "DISINTEGRATED", 0, 0, this, x, y, 0)
            GamePlaySound("data/audio/Desktop/animals.bank", "animals/generic/attack_bite", x, y)
            ComponentSetValue2(comp_frame, "value_int", frame_now)
        end
    end
end