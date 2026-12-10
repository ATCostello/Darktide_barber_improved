local mod = get_mod("Barber_Surgeon_Improved")
local gradient_text = mod:io_dofile("Barber_Surgeon_Improved/scripts/mods/Barber_Surgeon_Improved/utils/gradient_text")

mod:add_global_localize_strings({
	loc_bsi_show_gear = {
		en = "Show Equipped Gear",
	},
	loc_bsi_hide_gear = {
		en = "Hide Equipped Gear",
	},
})

local colours = {
	title = "200,140,20",
	subtitle = "226,199,126",
	text = "169,191,153",
}

local title_colour = colours.title

mod.gradientText = function(text, start_colour, end_colour, colour_spaces)
	if type(gradient_text) ~= "function" then
		return text
	end

	local gradient = gradient_text(text, start_colour, end_colour, colour_spaces) or ""

	return "{#color(" .. title_colour .. ")} " .. gradient .. "{#reset()}"
end

local mod_name = {
	en = "Barber Surgeon Improved",
}

mod.localisation = {

	mod_name = {
		en = mod_name["en"],
	},
	mod_name_pizazz = {
		en = mod.gradientText(mod_name["en"], { 255, 140, 0 }, { 255, 255, 0 }, true),
	},
	mod_name_boring = {
		en = mod_name["en"],
	},

	mod_description = {
		en = "{#color("
			.. colours.text
			.. ")}"
			.. "Various improvements to the 'Barber Surgeon' character appearance editor, to enhance your darktide experience."
			.. "{#reset()}\n\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Author: "
			.. "{#color("
			.. colours.text
			.. ")}Alfthebigheaded\n"
			.. "{#color("
			.. "{#reset()}",
	},

	mod_name_pizazz_toggle = {
		en = "Enable Name Pizazz",
	},
	mod_name_pizazz_tooltip = {
		en = "Toggles the rainbow colours effect on the mod name text. Requires a reload.\nIf enabled, you will get a small euphoric experience everytime you scroll through the mod menu, \nIf disabled - you will be a John Darktide and have no rainbow sprinkles (but I'll love you anyway).",
	},
	general_settings = {
		en = "{#color(" .. colours.title .. ")}General Settings{#reset()}",
	},
	height_unit = {
		en = "Height unit",
	},
	height_unit_meters = {
		en = "Meters (m)",
	},
	height_unit_feet = {
		en = "Feet/Inches (ft)",
	},
	placeholder = {
		en = "",
	},
	placeholder_tooltip = {
		en = "A placeholder entry to initialise the mod menu, does not do anything yet.\nMore features may be added at some point.",
	},
}

mod.toggle_pizazz = function()
	local localisation = mod.localisation

	if not localisation or type(localisation.mod_name) ~= "table" then
		return
	end

	local source = localisation.mod_name_boring

	if mod:get("mod_name_pizazz_toggle") ~= false then
		source = localisation.mod_name_pizazz
	end

	if type(source) ~= "table" then
		return
	end

	for language, name in pairs(source) do
		localisation.mod_name[language] = name
	end
end

mod.toggle_pizazz()

return mod.localisation
