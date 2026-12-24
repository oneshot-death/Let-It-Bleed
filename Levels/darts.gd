extends Node3D

#What each value does and how to change it: docs/darts_tuning.md
#sway_amplitude and throw_offset are in metres at scale 1, so they grow with the root node
@export var sway_amplitude:float=0.06
@export var sway_speed:float=0.55 #full left-right cycles per second
@export var throw_offset:Vector2=Vector2(-0.0175,-0.012) #hidden from the player, same every throw
@export var min_hold_time:float=0.15 #shorter clicks don't throw
@export var interact_distance:float=3.0 #real metres, ignores the scale
@export var max_darts:int=6
@export var dart_scene:PackedScene
@export var latest_material:ShaderMaterial #colour of the most recent marker

@onready var player=get_tree().get_first_node_in_group("player")
@onready var ray:RayCast3D=$RayCast3D
@onready var throw_spot:Marker3D=$ThrowSpot
@onready var thrown_darts:Node3D=$ThrownDarts
@onready var score_ui:CanvasLayer=$ScoreUI
@onready var gained_label:Label=%GainedLabel
@onready var total_label:Label=%TotalLabel

var playing:bool=false
var hold_time:float=0.0
var total:int=0
var latest_marker:MeshInstance3D

func _process(delta: float) -> void:
	#sways only while LMB is held; the mouse can still aim because it turns the player instead
	if playing and Input.is_action_pressed("Select"):
		hold_time+=delta
		player.camera.position.x=sin(hold_time*TAU*sway_speed)*sway_amplitude*scale.x

func _physics_process(_delta: float) -> void:
	if not playing:
		if Input.is_action_just_pressed("interaction") and looking_at_board():
			start_game()
	elif Input.is_action_just_pressed("exit"):
		stop_game()
	elif Input.is_action_just_released("Select"):
		if hold_time>=min_hold_time:
			throw_dart()
		hold_time=0.0
		player.camera.position.x=0.0

func start_game() -> void:
	#only the position changes, the player keeps looking where they were looking
	player.global_position.x=throw_spot.global_position.x
	player.global_position.z=throw_spot.global_position.z
	player.velocity=Vector3.ZERO
	player.movement_locked=true
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	for dart in thrown_darts.get_children():
		dart.queue_free()
	latest_marker=null
	total=0
	gained_label.text=""
	total_label.text="0"
	score_ui.visible=true
	playing=true

func stop_game() -> void:
	playing=false
	hold_time=0.0
	player.camera.position.x=0.0
	player.movement_locked=false
	score_ui.visible=false

#Points the ray where the camera looks. The offset shifts the whole ray sideways/down
func aim_ray(offset:Vector2=Vector2.ZERO) -> void:
	ray.global_transform=player.camera.global_transform
	ray.global_position+=global_basis*Vector3(offset.x,offset.y,0)
	ray.force_raycast_update()

func looking_at_board() -> bool:
	aim_ray()
	var hit=ray.get_collider()
	return hit and is_ancestor_of(hit) and ray.global_position.distance_to(ray.get_collision_point())<=interact_distance

func throw_dart() -> void:
	aim_ray(throw_offset)
	var hit=ray.get_collider()
	var points:int=hit.points if hit is ScoreZone else 0
	total+=points
	gained_label.text="+%d" % points
	total_label.text=str(total)
	if hit:
		stick_dart()

func stick_dart() -> void:
	var dart=dart_scene.instantiate()
	thrown_darts.add_child(dart)
	dart.global_position=ray.get_collision_point()
	#lies flat against whatever it hit
	dart.look_at(dart.global_position-ray.get_collision_normal(),player.camera.global_basis.y)
	#the previous marker goes back to its own colour
	if latest_marker:
		latest_marker.material_override=null
	latest_marker=dart.get_node("MeshInstance3D")
	latest_marker.material_override=latest_material
	#remove the oldest markers above the limit
	for i in thrown_darts.get_child_count()-max_darts:
		thrown_darts.get_child(i).queue_free()
