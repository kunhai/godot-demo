extends AnimatedSprite2D

@export var node_2d: Node2D = null
@export var tilemap: TileMapLayer = null
@export var move_speed: float = .3
@export var default_direction: Vector2 = Vector2.RIGHT

# 移动路径
var path: Array[Vector2i] = []
var lcoal_height: int = 0
var map_position: Vector2i = Vector2i(0, -1)

var height_tween: Tween
var move_tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	change_animation(default_direction, true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func move_to(cells: Array[Vector2i]) -> void:
	if cells.size() > 1:
		cells.pop_front()
		path = cells 
		node_2d.clear_move_cells()
		_start_moving()

func _start_moving() -> void:
	if path.size() == 0:
		return

	# 目标
	var target_cell = path.pop_front()

	var target_position = _get_real_position(target_cell)
	var current_layer = node_2d.astar.get_layer(map_position)
	var target_layer = node_2d.astar.get_layer(target_cell)
	var direction = _get_direction_to_target(target_cell)
	
	
	# 停止当前的移动Tween
	if move_tween and move_tween.is_valid():
		move_tween.kill()

	move_tween = create_tween()
	change_animation(direction)
	move_tween.tween_property(self, "position", target_position, move_speed)
	# 如果层级是由低到高，则 1/5 后切换层级
	if target_layer > current_layer:
		move_tween.parallel().tween_callback(func(): z_index = target_layer).set_delay(move_speed/5)
	# 如果层级是由高到低，则 4/5 后切换层级
	if target_layer < current_layer:
		move_tween.parallel().tween_callback(func(): z_index = target_layer).set_delay(move_speed/5 * 4)


	move_tween.tween_callback(func(): 
		map_position = target_cell
		if path.size() == 0:
			change_animation(direction, true)
			node_2d._reset_player_position()
		else:
			_start_moving()
	)

func _get_direction_to_target(target_cell: Vector2i) -> Vector2i:
	return (target_cell - map_position)

# 获取UI坐标：逻辑坐标 + 高度偏移
func _get_real_position(cell: Vector2i) -> Vector2:
	var height = node_2d.astar.get_height(cell)
	var logic_position = tilemap.map_to_local(cell)
	return logic_position + Vector2(0, -height)


var animation_walk_map = {
	Vector2i.UP: "left-up-walk",
	Vector2i.DOWN: "right-down-walk",
	Vector2i.LEFT: "left-down-walk",
	Vector2i.RIGHT: "right-up-walk"
}

var animation_idle_map = {
	Vector2i.UP: "left-up-idle",
	Vector2i.DOWN: "right-down-idle",
	Vector2i.LEFT: "left-down-idle",
	Vector2i.RIGHT: "right-up-idle"
}

func change_animation(dir: Vector2i, is_idle: bool = false) -> void:
	if dir == Vector2i.ZERO:
		return
	if is_idle:
		animation = animation_idle_map[dir]
	else:
		animation = animation_walk_map[dir]
	play()
