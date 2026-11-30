function void_gate_bought(item)
    local free_upgrades = tonumber(GlobalsGetValue("souls.free_tome_upgrades", "0"))
    GlobalsSetValue("souls.free_tome_upgrades", tostring(free_upgrades + 1))
    EntityKill(item)
    GamePrint("The next tome upgrade will be free!")
end
return {void_gate_bought = void_gate_bought}