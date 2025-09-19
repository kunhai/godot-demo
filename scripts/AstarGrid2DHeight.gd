class_name AstarGrid2DHeight extends AStarGrid2D

# 用于存储高度信息的二维数组
var height_map: Dictionary[Vector2i, int] = {}
var layer_map: Dictionary[Vector2i, int] = {}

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

			# 使用自定义数据或特定属性判断是否可通行
			if tile_data.get_custom_data("IsBlock"):
				set_point_solid(cell, true)

# 重写计算节点代价的方法
func _compute_cost(from: Vector2i, to: Vector2i) -> float:
	var height_diff = abs(get_height(to) - get_height(from))
	if height_diff > 10:
		return 999999
	return 1

func set_layer(cell: Vector2i, layer: int = 0) -> void:
	layer_map[cell] = layer

func get_layer(cell: Vector2i) -> int:
	return layer_map[cell] if layer_map.has(cell) else 0

func set_height(cell: Vector2i, height: int = 0) -> void:
	height_map[cell] = height

func get_height(cell: Vector2i) -> int:
	return height_map[cell] if height_map.has(cell) else 0
