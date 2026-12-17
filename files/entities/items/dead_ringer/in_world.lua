local this = GetUpdatedEntityID()
local comp_open = EntityGetFirstComponentIncludingDisabled(this, "VariableStorageComponent", "open")
ComponentSetValue2(comp_open, "value_bool", false)