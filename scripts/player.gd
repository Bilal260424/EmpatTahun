extends CharacterBody3D
class_name StudentPlayer

var view: Camera3D
var visual: ActorVisual
var camera_yaw: float = 0.0
var camera_pitch: float = 0.39
var cam_distance: float = 4.8
var locked: bool = false
var need_speed:float=1.0
var indoors:bool=false
var touch_enabled: bool = true
var move_touch: int = -1
var look_touch: int = -1
var touch_origin: Vector2 = Vector2.ZERO
var stick: Vector2 = Vector2.ZERO
var external_move: Vector2 = Vector2.ZERO
var carry_prop:MeshInstance3D

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.84
	collision.shape = capsule
	collision.position.y = 0.92
	add_child(collision)
	visual = ActorVisual.new()
	visual.setup(Color("#315f65"), Color("#2c3645"), Color("#b97b55"), Color("#2e2725"), true)
	add_child(visual)
	view = Camera3D.new()
	view.name = "ThirdPersonCamera"
	view.fov = 62.0
	view.near = 0.08
	view.current = true
	view.top_level = true
	add_child(view)
	_update_camera(1.0)

func _physics_process(delta: float) -> void:
	var input_vec := Vector2.ZERO
	if not locked:
		input_vec = Vector2(
			float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
			float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		)
		input_vec += stick + external_move
		input_vec = input_vec.limit_length(1.0)
	var movement := Vector3(input_vec.x, 0, input_vec.y).rotated(Vector3.UP, camera_yaw)
	var speed: float = 3.05 if not Input.is_physical_key_pressed(KEY_SHIFT) else 4.75
	speed*=need_speed
	var accel:float=13.0 if movement.length()>0.05 else 17.0
	if locked:
		velocity.x=0.0
		velocity.z=0.0
	else:
		velocity.x=move_toward(velocity.x,movement.x*speed,accel*delta)
		velocity.z=move_toward(velocity.z,movement.z*speed,accel*delta)
	if not is_on_floor():
		velocity.y -= 13.0 * delta
	else:
		velocity.y = -0.25
	move_and_slide()
	if movement.length() > 0.05:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-movement.x, -movement.z), minf(delta * 12.0, 1.0))
	visual.animate_walk(delta, Vector2(velocity.x, velocity.z).length())
	if global_position.y < -2.0:
		global_position = Vector3(0, 0.2, 13)
		velocity = Vector3.ZERO
	_update_camera(delta)

func _update_camera(delta: float) -> void:
	if not is_instance_valid(view):
		return
	var target := global_position + Vector3(0.0, 1.26, 0.0)
	var distance:float=minf(cam_distance,3.4) if indoors else cam_distance
	var pitch:float=minf(camera_pitch,.45) if indoors else camera_pitch
	var offset := Vector3(0, sin(pitch) * distance, cos(pitch) * distance).rotated(Vector3.UP, camera_yaw)
	var desired := target + offset
	var query := PhysicsRayQueryParameters3D.create(target, desired)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		desired = hit["position"] + (target - hit["position"]).normalized() * 0.25
		if desired.distance_to(target) < 1.1:
			desired = target + offset.normalized() * 1.1
	view.global_position = view.global_position.lerp(desired, minf(delta * (21.0 if not hit.is_empty() else 9.0), 1.0))
	view.look_at(target, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.006
		camera_pitch = clampf(camera_pitch + event.relative.y * 0.004, 0.18, 1.05)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_distance = maxf(cam_distance - 0.6, 2.7)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_distance = minf(cam_distance + 0.6, 7.0)
	elif event is InputEventScreenTouch and touch_enabled:
		var screen := get_viewport().get_visible_rect().size
		if event.pressed:
			if event.position.x < screen.x * 0.34 and event.position.y > screen.y * 0.49 and move_touch == -1:
				move_touch = event.index
				touch_origin = event.position
			elif event.position.x > screen.x * 0.4 and event.position.y < screen.y * 0.77 and look_touch == -1:
				look_touch = event.index
		else:
			if event.index == move_touch:
				move_touch = -1
				stick = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag and touch_enabled:
		if event.index == move_touch:
			stick = ((event.position - touch_origin) / 65.0).limit_length(1.0)
		elif event.index == look_touch:
			camera_yaw -= event.relative.x * 0.005
			camera_pitch = clampf(camera_pitch + event.relative.y * 0.004, 0.18, 1.05)

func reset_touch() -> void:
	move_touch = -1
	look_touch = -1
	stick = Vector2.ZERO
	external_move = Vector2.ZERO

func apply_profile(profile:Dictionary) -> void:
	visual.apply_profile(profile,true)

func teleport(at:Vector3) -> void:
	global_position=at
	velocity=Vector3.ZERO
	camera_yaw=0.0
	visual.rotation.y=0.0
	_update_camera(1.0)

func set_carrying(active:bool) -> void:
	if is_instance_valid(carry_prop):
		visual.remove_child(carry_prop)
		carry_prop.queue_free()
		carry_prop=null
	if active:
		carry_prop=MeshInstance3D.new()
		var book:=BoxMesh.new()
		book.size=Vector3(.23,.045,.30)
		carry_prop.mesh=book
		var material:=StandardMaterial3D.new()
		material.albedo_color=Color("#b58b60")
		material.roughness=.8
		carry_prop.material_override=material
		carry_prop.position=Vector3(.20,.83,-.22)
		carry_prop.rotation_degrees=Vector3(14,0,-12)
		visual.add_child(carry_prop)
