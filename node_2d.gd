
extends Node2D

@export var player: AnimatedSprite2D = null
@export var hover_cell: Sprite2D = null

var astar = AstarGrid2DHeight.new()
@onready var tilemap1 = get_node("TileMapLayer1")
@onready var tilemap2 = get_node("TileMapLayer2")
@onready var tilemap3 = get_node("TileMapLayer3")
@onready var move_cells = get_node("MoveCells")

var tilemapLayers:Dictionary[int,TileMapLayer] = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(tilemap1.get_used_rect())
	astar.init_grid(tilemap1)
	player._view_player_position()
	tilemapLayers = {
		20: tilemap3,
		10: tilemap2,
		0: tilemap1,
	}

# 渲染地图坐标
func _render_map_cells() -> void:
	for cell in tilemap1.get_used_cells():
		var  label = Label.new()
		label.position = tilemap1.map_to_local(cell)
		label.text = str(cell)
		label.z_index = 0
		label.visible = true
		label.scale = Vector2(0.2, 0.2)
		label.position.y -= 10
		tilemap1.add_sibling(label)

# 渲染可移动范围
func _render_reachable_cells(reachable_cells: Array[Vector2i]) -> void:
	clear_move_cells()

	print(reachable_cells)
	for cell in reachable_cells:
		var sprite = Sprite2D.new()
		sprite.position = tilemap1.map_to_local(cell)
		sprite.texture = load("res://tilecell/move_cell.png")
		sprite.z_index = astar.get_hover_index(cell)
		sprite.visible = true
		sprite.scale = Vector2(0.25, 0.25)
		sprite.position.y -= astar.get_height(cell)

		move_cells.add_child(sprite)

func clear_move_cells() -> void:
	# 清空所有可移动范围
	for child in move_cells.get_children():
		child.queue_free()

func _process(_delta: float) -> void:
	var cell = get_hover_cell_position()

	# 如果鼠标左键点击了，则将player移动到该格子
	if Input.is_action_just_pressed("left_click"):
		if cell == Vector2i(-99999, -99999):
			return
		# 获取移动路径
		var path = astar.get_id_path(player.current_cell, cell)
		if path.size() > 1:
			player.move_to(path)

func get_hover_cell_position() -> Vector2i:
	# 获取鼠标位置
	var mouse_position = get_global_mouse_position()

	for layerIndex in tilemapLayers.keys():
		var tilemap = tilemapLayers.get(layerIndex)
		# 先判断是否在layer3上
		var cell = tilemap.local_to_map(mouse_position + Vector2(0, layerIndex))
		if tilemap.get_used_cells().has(cell):
			if astar.get_height(cell) > layerIndex:
				hover_cell.visible = false
				return Vector2i(-99999, -99999)
			hover_cell.position = tilemap.map_to_local(cell)
			hover_cell.position.y -= layerIndex
			hover_cell.z_index = astar.get_index(cell)
			hover_cell.visible = true
			return tilemap.local_to_map(hover_cell.position + Vector2(0, layerIndex))

	return Vector2i(-99999, -99999)
