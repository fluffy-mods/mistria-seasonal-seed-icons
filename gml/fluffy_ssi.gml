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

function fluffy_ssi_debug_print_value(key, value, depth) {
	_prefix = ""; 
	for (var i = 0; i < depth; i++) {
		_prefix = _prefix + "  ";
	}
	
	switch (typeof(value)) {
		case "undefined": 
			mmapi_log_info("fluffy_ssi", _prefix + key + ": undefined");
			break;
		
		case "int64":
		case "string":
		case "bool":
		case "real": 
			mmapi_log_info("fluffy_ssi", _prefix + key + ": <" + typeof(value) + "> " + string(value));
			break;
			
		case "struct":
			mmapi_log_info("fluffy_ssi", _prefix + key + ": <struct> ...");
			break;
			
		default: 
			mmapi_log_info("fluffy_ssi", _prefix + key + ": <" + typeof(value));
	}
}

function fluffy_ssi_debug_print_struct(label, obj, max_depth = 3) {
	// recursion has issues, we'll do a stack.
	stack = [{key: label, obj, depth: 0}];
	
	while (array_length(stack) > 0) {
		cur = array_pop(stack);
		fluffy_ssi_debug_print_value(cur.key, cur.obj, cur.depth);
		
		if (typeof(cur.obj) == "struct" && cur.depth < max_depth){ 
			var keys = struct_get_names(cur.obj);
			for (var i = 0; i < array_length(keys); i++) {
				array_push(stack, {key: keys[i], obj: struct_get(cur.obj, keys[i]), depth: cur.depth + 1});
			}
		}
	}
}

function fluffy_ssi_filter_ui_icon_node(val, _ctx) {
	// todo: move to config
	static _sprite_scale = 0.5;
	static _sprite_width = sprite_get_width(fluffy_ssi_get_season_sprite(0)) * _sprite_scale;

	// margin is only applied in between seasonal icons. A negative margin may actually look better
    // especially for modded seeds plantable in 3 or more seasons. We'll try how 1/3rd overlap looks first.
	static _margin = _sprite_width / -3;

	// is there an item?
	if (val == undefined || struct_get(val, "item") == undefined || struct_get(val, "node") == undefined) return;
	var _item = struct_get(val, "item"); 
	var _node = struct_get(val, "node");

	// attach a canvas to each node
	var _canvas = struct_get(_node, "season_icons");

	if (_canvas != undefined) {
		// free current child nodes (seasonal icons)
		if (!_item.prototype.tags.contains("seed") && array_length(_canvas.children) > 0) {
			mmapi_log_info("fluffy_ssi", item_id_to_string(_item.item_id) + " has seasonal canvas with " + string(array_length(_canvas.children)) + " icons!");
		}
		ANCHOR.free_children(_canvas);
	} else {
		_canvas = ANCHOR.canvas(_node)
			.set_align(Align.LeftIn, Align.BottomIn)
			.set_size(_node.get_size());
		_node.season_icons = _canvas;
	}

	// is the item a seed?
	if (!_item.prototype.tags.contains("seed")) { return; }

	// fluffy_ssi_debug_print_struct("item", _item, 2);
	// mmapi_log_info("fluffy_ssi", "Attaching icons for seed: " + item_id_to_string(_item.item_id) + ", " + object_id_to_string(_item.prototype.crop_object));

	// // what crop is this a seed for?
	var _crop_id = undefined;
	var _crop_node = undefined;
	try {
		_crop_id = _item.prototype.crop_object;
	} catch (e) { 
		mmapi_log_info("fluffy_ssi", "Failed to get crop_id:" + string(e));
	}

	try {
		_crop_node = NODE_PROTOTYPES[_crop_id];
		// fluffy_ssi_debug_print_struct("crop_node", _crop_node, 2);
	} catch (e) {
		mmapi_log_info("fluffy_ssi", "Failed to get crop node from id:" + string(e));
	}

	if (_crop_node == undefined || _crop_node.seasons == undefined){
		return;
	}

	// add icons for each season
	var _x_pos = 0;
	var _sprite = undefined;

	for (var i = 0; i < Season.LEN; i++){ 
		// fluffy_ssi_debug_print_struct(format("{Season}", i), _crop_node.seasons[i]);

		if (_crop_node.seasons[i]){
			_sprite = fluffy_ssi_get_season_sprite(i);
			// fluffy_ssi_debug_print_struct("sprite", _sprite);

			ANCHOR.sprite(_canvas)
				.set_align(Align.LeftIn, Align.BottomIn)
				.set_sprite(_sprite)
				.set_x(_x_pos)
				.set_scale(0.5, 0.5)
				.set_z(0);
			
			_x_pos += _sprite_width + _margin;
		}
	}
}

mmapi_mod_declare("fluffy_ssi", "0.0.1");
mmapi_log_info("fluffy_ssi", "Fluffy Seasonal Seed Icons starting...");
fluffy_ssi_initialize();