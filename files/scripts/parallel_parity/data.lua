local par = ParallelParity

par.settings.souls = {
    ["gate"] = ModSettingGet("parallel_parity.mods.souls.gate")
}

par.pixel_scenes["mods/souls/files/biome/gate/gate.xml"] = par.settings.souls.gate