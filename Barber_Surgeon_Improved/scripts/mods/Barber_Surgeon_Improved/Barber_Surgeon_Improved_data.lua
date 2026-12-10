local mod = get_mod("Barber_Surgeon_Improved")

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = false,

	options = {
		widgets = {
			{
				setting_id = "general_settings",
				type = "group",

				sub_widgets = {
					{
						setting_id = "mod_name_pizazz_toggle",
						type = "checkbox",
						default_value = true,
						tooltip = "mod_name_pizazz_tooltip",
					},
					{
						setting_id = "height_unit",
						type = "dropdown",
						default_value = "meters",
						options = {
							{ text = "height_unit_meters", value = "meters" },
							{ text = "height_unit_feet", value = "feet" },
						},
					},
				},
			},
		},
	},
}
