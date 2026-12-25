extends Node3D

#The real ball rolls in Physics: a flat, invisible, 17 m copy of the maze, pushed sideways.
#Only the small visible copy (TiltPivot) tilts, so the floor can never throw the ball.
#Physics is top_level and on its own collision layer, so moving or scaling the root doesn't affect it

@export var max_tilt:float=7.0 #degrees
@export var tilt_speed:float=30.0 #degrees per second
@export var ball_gravity:float=49.0 #in Physics, where 1 m is 2 cm of the visible maze
@export var goal_radius:float=0.3 #in Physics
@export var interact_distance:float=3.0
@export var view_margin:float=1.12 #1 = the board touches the screen edges

@onready var player=get_tree().get_first_node_in_group("player")
@onready var ball:RigidBody3D=$Physics/Ball
@onready var tilt_pivot:Node3D=$TiltPivot
@onready var ball_mesh:MeshInstance3D=$TiltPivot/Board/BallMesh
@onready var start_point:Marker3D=$Physics/StartPoint
@onready var goal_point:Marker3D=$Physics/GoalPoint
@onready var maze_camera:Camera3D=$MazeCamera
@onready var ray:RayCast3D=$RayCast3D
@onready var time_ui:CanvasLayer=$TimeUI

const BOARD_HALF:float=0.17 #half the visible board's width at scale 1

var playing:bool=false
var won:bool=false
var tilt:Vector2=Vector2.ZERO #degrees, x = right, y = down the screen
var time:float=0.0
var best_time:float=-1.0 #-1 = no finished run yet
var win_tween:Tween

func _ready() -> void:
	ball.gravity_scale=ball_gravity/9.8
	reset_run()
	ball.freeze=true

func _physics_process(delta: float) -> void:
	if not playing:
		if Input.is_action_just_pressed("interaction") and looking_at_maze():
			start_game()
		return
	if Input.is_action_just_pressed("exit"):
		stop_game()
		return
	if Input.is_action_just_pressed("restart"):
		reset_run()

	var input:=Vector2.ZERO
	if not won:
		input=Input.get_vector("move_left","move_right","move_forward","move_backward")
		if input or time>0.0: #the timer starts with the first key press
			time+=delta
	tilt=tilt.move_toward(input*max_tilt,tilt_speed*delta)
	move_ball()
	if not won and ball_in_goal():
		win()
	update_ui()

func move_ball() -> void:
	var direction:=Vector3(tilt.x,0,tilt.y)
	var angle:=deg_to_rad(direction.length())
	direction=direction.normalized()
	#the same pull a real slope would give
	if not won:
		ball.apply_central_force(direction*ball_gravity*sin(angle)*ball.mass)
	#visuals only
	tilt_pivot.basis=Basis(Vector3.UP.cross(direction).normalized(),angle) if angle>0.0 else Basis.IDENTITY
	ball_mesh.transform=ball.transform

func ball_in_goal() -> bool:
	var offset:=ball.position-goal_point.position
	return Vector2(offset.x,offset.z).length()<=goal_radius

func win() -> void:
	won=true
	best_time=time if best_time<0.0 else minf(best_time,time)
	ball.freeze=true
	#drops into the hole
	win_tween=create_tween()
	win_tween.tween_property(ball,"position",goal_point.position,0.35).set_trans(Tween.TRANS_SINE)

func reset_run() -> void:
	if win_tween:
		win_tween.kill()
	won=false
	time=0.0
	tilt=Vector2.ZERO
	ball.freeze=true
	ball.linear_velocity=Vector3.ZERO
	ball.angular_velocity=Vector3.ZERO
	ball.transform=start_point.transform
	ball.freeze=false
	tilt_pivot.basis=Basis.IDENTITY
	ball_mesh.transform=ball.transform

func start_game() -> void:
	player.velocity=Vector3.ZERO
	player.set_physics_process(false) #no walking or looking
	player.set_process_input(false) #Esc doesn't release the mouse
	player.visible=false #the capsule would show from above
	fit_camera()
	maze_camera.make_current()
	reset_run()
	playing=true
	update_ui()

func stop_game() -> void:
	playing=false
	reset_run()
	ball.freeze=true
	time_ui.visible=false
	player.camera.make_current()
	player.visible=true
	player.set_physics_process(true)
	player.set_process_input(true)

#Moves the camera up until the whole board fits, whatever the window's shape
func fit_camera() -> void:
	var aspect:=get_viewport().get_visible_rect().size.aspect()
	maze_camera.position.y=tilt_pivot.position.y+BOARD_HALF*view_margin/tan(deg_to_rad(maze_camera.fov/2.0))/minf(1.0,aspect)

func update_ui() -> void:
	time_ui.show_text("%.1f" % time,"" if best_time<0.0 else "%.1f" % best_time)

func looking_at_maze() -> bool:
	ray.global_transform=player.camera.global_transform
	ray.force_raycast_update()
	var hit=ray.get_collider()
	return hit and is_ancestor_of(hit) and ray.global_position.distance_to(ray.get_collision_point())<=interact_distance
