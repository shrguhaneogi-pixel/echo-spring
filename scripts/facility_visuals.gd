extends RefCounted

const STEEL = preload("res://assets/kenney/industrial/tile_0085.png")
const GIRDER = preload("res://assets/kenney/industrial/tile_0005.png")
const PANEL = preload("res://assets/kenney/industrial/tile_0011.png")
const DOOR = preload("res://assets/kenney/industrial/tile_0028.png")
const WARNING = preload("res://assets/kenney/industrial/tile_0042.png")
const STRIPE = preload("res://assets/kenney/industrial/tile_0088.png")
const PIPE = preload("res://assets/kenney/industrial/tile_0108.png")
const JOINT = preload("res://assets/kenney/industrial/tile_0109.png")
const LIME := Color("#c9fa62")
const AMBER := Color("#ffc857")
const STEEL_TINT := Color("#657789")


static func reduced_motion() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and tree.root.has_meta(&"echo_reduce_motion"):
		return tree.root.get_meta(&"echo_reduce_motion")
	return OS.has_feature("web") and JavaScriptBridge.eval(
		"window.matchMedia('(prefers-reduced-motion: reduce)').matches"
	) == true


static func dress(room: Node2D, sector: int) -> void:
	var background: ColorRect = room.get_node("Background")
	background.color = Color("#10141c")
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var backdrop := Node2D.new()
	background.add_child(backdrop)
	var line_y := 152.0 + sector * 36.0
	var column_x := 102.0 + sector * 64.0
	var subdued := Color("#263241")
	_tiled(backdrop, PIPE, Rect2(0, line_y, 1152, 18), subdued)
	_tiled(backdrop, PIPE, Rect2(0, 526 - sector * 53, 1152, 18), subdued.darkened(0.25))
	for x in [column_x, column_x + 342.0, column_x + 684.0]:
		_tiled(backdrop, GIRDER, Rect2(x, line_y + 18, 18, 450), subdued.darkened(0.22))
		_tiled(backdrop, PANEL, Rect2(x - 9, line_y + 45, 36, 36), subdued, false)
		_tiled(backdrop, JOINT, Rect2(x - 9, line_y - 9, 36, 36), subdued, false)
	for child in room.get_children():
		if child is StaticBody2D:
			_dress_platform(child)
	_dress_exit(room.get_node("Goal/Look"))
	if not reduced_motion():
		backdrop.modulate.a = 0.5
		backdrop.create_tween().tween_property(backdrop, "modulate:a", 1.0, 0.23)


static func _dress_platform(body: StaticBody2D) -> void:
	var look: ColorRect = body.get_node("Look")
	look.color = Color("#263241")
	look.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	look.clip_contents = true
	_tiled(look, GIRDER, Rect2(0, 15, look.size.x, look.size.y - 15), STEEL_TINT.darkened(0.16))
	_tiled(look, STEEL, Rect2(0, 0, look.size.x, 15), STEEL_TINT.lightened(0.22))
	for x in [0.0, look.size.x - 18.0]:
		_tiled(look, PANEL, Rect2(x, 13, 18, 18), STEEL_TINT)
	var marker := body.get_node_or_null("PlacementStrip") as ColorRect
	if marker == null:
		return
	marker.color = LIME.darkened(0.22)
	marker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	marker.clip_contents = true
	_tiled(marker, STRIPE, Rect2(Vector2.ZERO, marker.size), Color(0.85, 0.98, 0.61, 0.46))
	var label := _label("ECHO STRIP", 13, LIME)
	label.position = Vector2(marker.position.x - look.position.x + 5.0, look.size.y - 18.0)
	look.add_child(label)


static func _dress_exit(look: ColorRect) -> void:
	look.color = Color.TRANSPARENT
	look.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tiled(look, DOOR, Rect2(-13, -9, 54, 54), Color("#ffdc90"), false)
	_tiled(look, WARNING, Rect2(-36, 5, 18, 18), AMBER, false)
	var label := _label("EXIT", 15, AMBER)
	label.position = Vector2(-2, -31)
	look.add_child(label)


static func _label(value: String, font_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	label.add_theme_color_override("font_outline_color", Color("#10141c"))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func _tiled(parent: CanvasItem, texture: Texture2D, bounds: Rect2, tint: Color,
		repeat: bool = true) -> void:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.position = bounds.position
	rect.size = bounds.size
	rect.stretch_mode = TextureRect.STRETCH_TILE if repeat else TextureRect.STRETCH_SCALE
	rect.modulate = tint
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
