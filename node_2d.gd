
extends Node2D

@export var player: AnimatedSprite2D = null
@export var hover_cell: Sprite2D = null

var astar = AstarGrid2DHeight.new()
@onready var tilemap1 = get_node("Layer1/TileMapLayer1")
@onready var tilemap2 = get_node("Layer2/TileMapLayer2")
@onready var tilemap3 = get_node("Layer3/TileMapLayer3")
@onready var layer1 = get_node("Layer1")
@onready var layer2 = get_node("Layer2")
@onready var layer3 = get_node("Layer3")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(tilemap1.get_used_rect())
	astar.init_grid(tilemap1)

	var reachable_cells = _get_reachable_cells()
	_render_reachable_cells(reachable_cells)
	# _render_map_cells()

# 获取可移动范围的格子
func _get_reachable_cells() -> Array[Vector2i]:
	if not player:
		print("Player not assigned!")
		return []
	
	var start_coord = player.map_position
	var max_cost = 2;

	var reachable: Array[Vector2i] = []
	var frontier: Array[Vector2i] = []  # 待探索的格子队列
	var cost_so_far: Dictionary = {}  # 记录到达每个格子的消耗

	frontier.append(start_coord)
	cost_so_far[start_coord] = 0

	while not frontier.is_empty():
		var current = frontier.pop_front()
		# 检查四个方向（上下左右）
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbor = current + dir
			# 检查是否在地图范围内
			if not astar.is_in_boundsv(neighbor):
				continue

			# 检查是否可通行
			if astar.is_point_solid(neighbor):
				continue

			# 计算移动成本（可以加上地形权重）
			var move_cost = astar._compute_cost(current, neighbor)  # 基础移动成本
			var new_cost = cost_so_far[current] + move_cost

			# 如果新成本在移动力范围内且未被记录或找到更优路径
			if new_cost <= max_cost and (not neighbor in cost_so_far or new_cost < cost_so_far[neighbor]):
				cost_so_far[neighbor] = new_cost
				frontier.append(neighbor)
				reachable.append(neighbor)

	return reachable

# 渲染地图坐标
func _render_map_cells() -> void:
	for cell in tilemap2.get_used_cells():
		var  label = Label.new()
		label.position = tilemap2.map_to_local(cell)
		label.text = str(cell)
		label.z_index = 0
		label.visible = true
		label.scale = Vector2(0.2, 0.2)
		label.position.y -= 10
		tilemap2.add_sibling(label)

# 渲染可移动范围
func _render_reachable_cells(reachable_cells: Array[Vector2i]) -> void:
	clear_move_cells()
		
	# 渲染可移动范围
	for cell in reachable_cells:
		var sprite = Sprite2D.new()
		sprite.position = tilemap1.map_to_local(cell)
		sprite.texture = load("res://tilecell/move_cell.png")
		sprite.scale = Vector2(0.25, 0.25)
		sprite.z_index = 1
		sprite.visible = true

		if astar.get_height(cell) == 20:
			layer3.add_child(sprite)
		elif astar.get_height(cell) == 10:
			layer2.add_child(sprite)
		else:
			layer1.add_child(sprite)

		sprite.position.y -= astar.get_height(cell)

func clear_move_cells() -> void:
	 # 清空所有可移动范围
	for child in layer1.get_children():
		if child is Sprite2D:
			child.queue_free()
	for child in layer2.get_children():
		if child is Sprite2D:
			child.queue_free()
	for child in layer3.get_children():
		if child is Sprite2D:
			child.queue_free()

func _process(_delta: float) -> void:
	var cell = get_hover_cell_position()

	# 如果鼠标左键点击了，则将player移动到该格子
	if Input.is_action_just_pressed("left_click"):
		if cell == Vector2i(-99999, -99999):
			return
		# 获取移动路径
		var path = astar.get_id_path(player.map_position, cell)
		if path.size() > 1:
			player.move_to(path)

func _reset_player_position() -> void:
	var reachable_cells = _get_reachable_cells()
	_render_reachable_cells(reachable_cells)


func get_hover_cell_position() -> Vector2i:
	# 获取鼠标位置
	var mouse_position = get_global_mouse_position()

	# 先判断是否在layer3上
	var cell = tilemap3.local_to_map(mouse_position + Vector2(0, 20))
	if tilemap3.get_used_cells().has(cell):
		hover_cell.position = tilemap3.map_to_local(cell)
		hover_cell.position.y -= 20
		hover_cell.z_index = astar.get_layer(cell)
		hover_cell.visible = true
		return tilemap1.local_to_map(hover_cell.position + Vector2(0, 18))

	# 如果不在layer2上，则在layer1上
	cell = tilemap2.local_to_map(mouse_position + Vector2(0, 10))
	if tilemap2.get_used_cells().has(cell):
		if astar.get_height(cell) > 10:
			hover_cell.visible = false
			return Vector2i(-99999, -99999)
		hover_cell.position = tilemap2.map_to_local(cell)
		hover_cell.position.y -= 10
		hover_cell.z_index = astar.get_layer(cell)
		hover_cell.visible = true
		return tilemap1.local_to_map(hover_cell.position + Vector2(0, 8))
	else:
		cell = tilemap1.local_to_map(mouse_position)
		if astar.get_height(cell) > 0:
			hover_cell.visible = false
			return Vector2i(-99999, -99999)
		hover_cell.position = tilemap1.map_to_local(cell)
		hover_cell.z_index = 1
		hover_cell.z_index = astar.get_layer(cell)
		hover_cell.visible = true
		return cell
