global.__fluffy_ssi_state = undefined;

function fluffy_ssi_get_state() {
	if (global.__fluffy_ssi_state == undefined) { 
		global.__fluffy_ssi_state = {
			registered_hooks: undefined,
			sprites: undefined
		}
	}

	return global.__fluffy_ssi_state; 
}

function fluffy_ssi_initialize() {
	mmapi_log_info("fluffy_ssi", "Starting initialization...");
	var _state = fluffy_ssi_get_state();
	
	if (_state.registered_hooks == undefined) {
		mmapi_log_info("fluffy_ssi", "Registering hooks...");
		mmapi_filter("ui.item_node", fluffy_ssi_filter_ui_icon_node);
		
		_state.registered_hooks = ["filter.node_item"];
	}
		
	return _state.registered_hooks;
}

function fluffy_ssi_get_season_sprite(season) {
	var _state = fluffy_ssi_get_state();
	if (_state.sprites == undefined) { 
		mmapi_log_info("fluffy_ssi", "Initializing sprites...");
		_state.sprites = [
				try_string_to_asset("spr_ui_journal_inventory_season_spring_icon"),
				try_string_to_asset("spr_ui_journal_inventory_season_summer_icon"),
				try_string_to_asset("spr_ui_journal_inventory_season_fall_icon"),
				try_string_to_asset("spr_ui_journal_inventory_season_winter_icon")
			]
	}

	if (season < 0 || season > 3) {
		mmapi_warn_rate_limited("fluffy_ssi_get_season_sprite", "fluffy_ssi", "season index out of bounds: " + string(season));
		return undefined;
	}

	return _state.sprites[season];
}

function fluffy_ssi_debug_print_struct(obj, max_depth = 3, cur_depth = 1) {
	prefix = "";
	for (var i = 0; i < cur_depth; i++) {
		prefix = prefix + "  ";
	}

	var key = "";
	var val = undefined;
	var keys = struct_get_names(obj); 
	for (var i = 0; i < array_length(keys); i++) {
		key = keys[i];
		val = struct_get(obj, key);
		mmapi_log_info("fluffy_ssi", prefix + key + ": " + typeof(val));
		if (typeof(val) == "struct" && cur_depth < max_depth) {
			fluffy_ssi_debug_print_struct(val, max_depth = max_depth, cur_depth = cur_depth + 1);
		}
	}
}

function fluffy_ssi_filter_ui_icon_node(val, _ctx) {
	mmapi_log_info("fluffy_ssi", "filter: ui.icon_node");
	fluffy_ssi_debug_print_struct(val);
	
	// is this a seed?
	// if (!val.item.prototype.tags.contains("seed")) return;

	// // what crop is this a seed for?
	// var crop = val.item.prototype.crop_object;

	// // add icons for each season
	// var layout = centered_positions(4, 16, 2);
	// var index = 0;

	// for (var i = 0; i < Season.LEN; i++){ 
	// 	if (crop.prototype.seasons[Season[i]]){
	// 		ANCHOR.sprite(val.node)
	// 			.set_align(Align.LeftIn, Align.BottomIn)
	// 			.set_sprite(fluffy_ssi_get_season_sprite(Season[i]))
	// 			.set_x(layout[index])
	// 			.set_z(0)
	// 			.set_scale(0.5, 0.5);
	// 		index += 1;
	// 	}
	// }
}

mmapi_mod_declare("fluffy_ssi", "0.0.1");
mmapi_log_info("fluffy_ssi", "Fluffy Seasonal Seed Icons starting...");
fluffy_ssi_initialize();