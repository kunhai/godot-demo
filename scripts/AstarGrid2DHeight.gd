class_name AstarGrid2DHeight extends AStarGrid2D

# 用于存储高度信息的二维数组
var height_map: Dictionary[Vector2i, int] = {}
var layer_map: Dictionary[Vector2i, int] = {}
var index_map: Dictionary[Vector2i, int] = {}
var hover_index_map: Dictionary[Vector2i, int] = {}

func init_grid(tilemap: TileMapLayer) -> void:
	region = tilemap.get_used_rect()
	cell_size = tilemap.tile_set.tile_size
	default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	update()
	_init_grid_data(tilemap)

func _init_grid_data(tilemap: TileMapLayer) -> void:
	# 标记不可行走的格子
	var used_cells = tilemap.get_used_cells()
	for cell in used_cells:
		var tile_data = tilemap.get_cell_tile_data(cell)
		if tile_data:
			# 获取自定义高度
			set_height(cell, tile_data.get_custom_data("Height"))
			set_layer(cell, tile_data.get_custom_data("Layer"))
			set_index(cell, tile_data.get_custom_data("ZIndex"))
			set_hover_index(cell, tile_data.get_custom_data("HoverIndex"))

			# 使用自定义数据或特定属性判断是否可通行
			if tile_data.get_custom_data("IsBlock"):
				set_point_solid(cell, true)

# 重写计算节点代价的方法
func _compute_cost(from: Vector2i, to: Vector2i) -> float:
	var layer_diff = abs(get_layer(to) - get_layer(from))
	if layer_diff > 1:
		return 999999
	return 1

func set_height(cell: Vector2i, height: int = 0) -> void:
	height_map[cell] = height

func get_height(cell: Vector2i) -> int:
	return height_map[cell] if height_map.has(cell) else 0

func set_layer(cell: Vector2i, layer: int = 0) -> void:
	layer_map[cell] = layer

func get_layer(cell: Vector2i) -> int:
	return layer_map[cell] if layer_map.has(cell) else 0

func set_index(cell: Vector2i, index: int = 0) -> void:
	index_map[cell] = index

func get_index(cell: Vector2i) -> int:
	return index_map[cell] if index_map.has(cell) else 0

func set_hover_index(cell: Vector2i, hover_index: int = 0) -> void:
	hover_index_map[cell] = hover_index

func get_hover_index(cell: Vector2i) -> int:
	return hover_index_map[cell] if hover_index_map.has(cell) else 0

# 获取可移动范围的格子
func get_reachable_cells(player: Vector2i, move_points: int = 3) -> Array[Vector2i]:	
	var start_coord = player
	var max_cost = move_points;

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
			if not is_in_boundsv(neighbor):
				continue

			# 检查是否可通行
			if is_point_solid(neighbor):
				continue

			# 计算移动成本（可以加上地形权重）
			var move_cost = _compute_cost(current, neighbor)  # 基础移动成本
			var new_cost = cost_so_far[current] + move_cost

			# 如果新成本在移动力范围内且未被记录或找到更优路径
			if new_cost <= max_cost and (not neighbor in cost_so_far or new_cost < cost_so_far[neighbor]):
				cost_so_far[neighbor] = new_cost
				frontier.append(neighbor)
				reachable.append(neighbor)

	return reachable
