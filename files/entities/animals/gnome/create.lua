local this = GetUpdatedEntityID()
local x, y = EntityGetTransform(this)
local frame = GameGetFrameNum()
SetRandomSeed(x + this + frame, y)
if Random(1, 7) == 1 then
    EntityAddComponent2(this, "VariableStorageComponent", {
        _tags = "souls_reaper",
        name = "souls_void",
        value_int = 1,
    })
end