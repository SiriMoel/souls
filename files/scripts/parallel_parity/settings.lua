table.insert(ParallelParity_Settings.mod_compat_settings, {
	id = "souls", 
	type = "group", 
    translations = {
		en = "Souls",
	},
	items = {
		--[[{
			id = "souls_note",
			type = "note",
			translations = {
				en = "Custom Pixel Scenes!",
				en_desc = "These are my custom pixel scenes!"
			},
		},]]
		{
			id = "gate",
			value_default = true,
			translations = {
				en = "Void Gate",
				en_desc = "Should the Void Gate spawn in Parallel Worlds?",
			},
			c = {
				r = .2,
				g = .75,
				b = .9,
            },
		},
	},
})