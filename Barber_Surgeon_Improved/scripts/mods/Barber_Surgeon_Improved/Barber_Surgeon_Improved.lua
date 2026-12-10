local mod = get_mod("Barber_Surgeon_Improved")

local CharacterAppearanceView = require("scripts/ui/views/character_appearance_view/character_appearance_view")
local CharacterAppearanceViewContentBlueprints =
	require("scripts/ui/views/character_appearance_view/character_appearance_view_content_blueprints")
local BreedSettings = require("scripts/settings/breed/breed_settings")
local Breeds = require("scripts/settings/breed/breeds")

local LOC_SHOW_GEAR = "loc_bsi_show_gear"
local LOC_HIDE_GEAR = "loc_bsi_hide_gear"
local LOC_HEIGHT_MIN = "loc_character_create_height_min"

local GEAR_SLOTS = {
	"slot_gear_head",
	"slot_gear_upperbody",
	"slot_gear_lowerbody",
	"slot_gear_extra_cosmetic",
}
local NUM_GEAR_SLOTS = #GEAR_SLOTS

local function get_equipped_loadout()
	local player_manager = Managers.player
	local player = player_manager and player_manager:local_player(1)

	if not player then
		return nil
	end

	local profile = player:profile()

	return profile and profile.loadout or nil
end

local function gear_is_hidden(view)
	if not view then
		return false
	end

	return not view._bsi_gear_shown
end

CharacterAppearanceView.cb_toggle_gear = function(self)
	local character_create = self and self._character_create

	if not character_create or type(character_create.set_item_per_slot) ~= "function" then
		return
	end

	if self._is_barber_companion_appearance then
		return
	end

	local show_gear = not self._bsi_gear_shown
	local loadout = show_gear and get_equipped_loadout() or nil

	if show_gear and not loadout then
		return
	end

	self._bsi_gear_shown = show_gear

	for i = 1, NUM_GEAR_SLOTS do
		local slot_name = GEAR_SLOTS[i]
		local item = loadout and loadout[slot_name] or nil

		character_create:set_item_per_slot(slot_name, item)
	end
end

local function get_height_display_text(view)
	local character_create = view and view._character_create

	if not character_create then
		return ""
	end

	local profile = character_create:profile()

	if not profile or not profile.archetype then
		return ""
	end

	local breed_name = character_create:breed()
	local breed = breed_name and Breeds[breed_name]

	if not breed then
		return ""
	end

	local profile_character_height = character_create:height()

	if not profile_character_height then
		return ""
	end

	local body_size = breed.body_size
	local base_heights = body_size and BreedSettings.base_player_body_size_heights
	local base_height = base_heights and base_heights[body_size]
	local average_size = breed.average_size

	if not base_height or not average_size or average_size == 0 then
		return ""
	end

	local height_m = base_height * (profile_character_height / average_size)

	if mod:get("height_unit") == "feet" then
		local total_inches = height_m / 0.0254
		local feet = math.floor(total_inches / 12 + 0.0001)
		local inches = math.floor(total_inches - feet * 12 + 0.5)

		if inches >= 12 then
			feet = feet + 1
			inches = 0
		end

		return string.format("{#color(255,230,180)}%d'%d\"{#reset()}", feet, inches)
	end

	return string.format("{#color(255,230,180)}%.2f m{#reset()}", height_m)
end

local function get_height_texts(view)
	local height_text = get_height_display_text(view)
	local min_text = Localize(LOC_HEIGHT_MIN) or ""

	return height_text, min_text .. "\n" .. height_text
end

local function apply_height_text(widget, height_text, value_text)
	local content = widget and widget.content

	if not content then
		return
	end

	content.bsi_height_value = height_text

	if content.value_text_bottom ~= nil then
		content.value_text_bottom = value_text
	end
end

local function setup_height_widget(widget, view)
	local content = widget and widget.content

	if not content then
		return
	end

	content._bsi_is_height_slider = true

	local height_text, value_text = get_height_texts(view)

	apply_height_text(widget, height_text, value_text)
end

local function update_height_widgets(view)
	local widgets_by_name = view and view._widgets_by_name

	if not widgets_by_name then
		return
	end

	local height_text, value_text = get_height_texts(view)

	for _, widget in pairs(widgets_by_name) do
		local content = widget and widget.content

		if content and content._bsi_is_height_slider then
			apply_height_text(widget, height_text, value_text)
		end
	end
end

mod:hook_safe(CLASS.CharacterAppearanceView, "_setup_input_legend", function(self)
	if not self or not self._is_barber then
		return
	end

	local input_legend = self._input_legend_element

	if not input_legend then
		return
	end

	input_legend:add_entry(LOC_SHOW_GEAR, "hotkey_menu_special_1", function(parent, id)
		if not parent or not parent._is_barber or parent._is_barber_companion_appearance then
			return false
		end

		local legend = parent._input_legend_element

		if legend and id then
			legend:set_display_name(id, gear_is_hidden(parent) and LOC_SHOW_GEAR or LOC_HIDE_GEAR)
		end

		return parent._is_character_showing
	end, callback(self, "cb_toggle_gear"), "right_alignment")
end)

local vertical_slider_blueprint = CharacterAppearanceViewContentBlueprints.vertical_slider

if vertical_slider_blueprint then
	local original_init = vertical_slider_blueprint.init
	local original_reset = vertical_slider_blueprint.reset

	vertical_slider_blueprint.init = function(parent, widget, element, option, grid_index, callback_name)
		if original_init then
			original_init(parent, widget, element, option, grid_index, callback_name)
		end

		setup_height_widget(widget, parent)
	end

	vertical_slider_blueprint.reset = function(parent, widget)
		if original_reset then
			original_reset(parent, widget)
		end

		setup_height_widget(widget, parent)
	end
end

mod:hook_safe(CLASS.CharacterAppearanceView, "_set_character_height", function(self)
	if not self or self._destroyed then
		return
	end

	update_height_widgets(self)
end)

mod.on_setting_changed = function(setting_id)
	if setting_id ~= "height_unit" then
		return
	end

	local ui_manager = Managers.ui
	local view = ui_manager and ui_manager:view_instance("character_appearance_view")

	if not view or view._destroyed then
		return
	end

	update_height_widgets(view)
end

return mod
