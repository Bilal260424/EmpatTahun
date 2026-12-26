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
var holding_book:bool=false
var weather_speed:float=1.0
var camera_sensitivity:float=1.0

func _ready() -> void:
	collision_layer=2
	collision_mask=7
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
	# Full joystick deflection also runs on touch devices.
	var running:bool=Input.is_physical_key_pressed(KEY_SHIFT) or stick.length()>.92
	var speed: float = 4.75 if running else 3.05
	speed*=need_speed*weather_speed*(.89 if holding_book else 1.0)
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
	var target := global_position + Vector3(.18 if indoors else 0.0, 1.28, 0.0)
	var distance:float=minf(cam_distance,3.85) if indoors else cam_distance
	var pitch:float=maxf(camera_pitch,.58) if indoors else camera_pitch
	var offset := Vector3(0, sin(pitch) * distance, cos(pitch) * distance).rotated(Vector3.UP, camera_yaw)
	var desired := target + offset
	var query := PhysicsRayQueryParameters3D.create(target, desired)
	query.exclude = [get_rid()]
	query.collision_mask=1
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		desired = hit["position"] + (target - hit["position"]).normalized() * 0.25
		if desired.distance_to(target)<.22:desired=target+offset.normalized()*.22
	var candidate:Vector3=desired if not hit.is_empty() else view.global_position.lerp(desired,minf(delta*9.0,1.0))
	var safety_ray:=PhysicsRayQueryParameters3D.create(target,candidate)
	safety_ray.collision_mask=1;safety_ray.exclude=[get_rid()]
	var safety_hit:Dictionary=get_world_3d().direct_space_state.intersect_ray(safety_ray)
	if not safety_hit.is_empty():candidate=safety_hit["position"]+(target-safety_hit["position"]).normalized()*.12
	view.global_position=candidate
	view.look_at(target, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.006 * camera_sensitivity
		camera_pitch = clampf(camera_pitch + event.relative.y * 0.004 * camera_sensitivity, 0.18, 1.05)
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
			camera_yaw -= event.relative.x * 0.005 * camera_sensitivity
			camera_pitch = clampf(camera_pitch + event.relative.y * 0.004 * camera_sensitivity, 0.18, 1.05)

func reset_touch() -> void:
	move_touch = -1
	look_touch = -1
	stick = Vector2.ZERO
	external_move = Vector2.ZERO

func apply_profile(profile:Dictionary) -> void:
	var was_holding:bool=holding_book
	set_carrying(false)
	visual.apply_profile(profile,true)
	if was_holding:set_carrying(true)

func teleport(at:Vector3) -> void:
	global_position=at
	velocity=Vector3.ZERO
	camera_yaw=0.0
	visual.rotation.y=0.0
	_update_camera(1.0)

func set_backpack_visible(value:bool)->void:
	if is_instance_valid(visual):visual.set_backpack_visible(value)

func set_carrying(active:bool) -> void:
	holding_book=active
	visual.carrying=active
	if is_instance_valid(carry_prop):
		carry_prop.get_parent().remove_child(carry_prop)
		carry_prop.queue_free()
		carry_prop=null
	if not active:return
	var anchor:Node3D=visual.pivots.get("PivotForearmR",visual)
	carry_prop=MeshInstance3D.new()
	carry_prop.name="HeldNotebook"
	var book:=BoxMesh.new()
	book.size=Vector3(.205,.033,.274)
	carry_prop.mesh=book
	var leather:=StandardMaterial3D.new()
	leather.albedo_color=Color("#9d472b")
	leather.roughness=.92
	carry_prop.material_override=leather
	anchor.add_child(carry_prop)
	carry_prop.position=Vector3(0,-.253,-.034)
	carry_prop.rotation_degrees=Vector3(90,0,0)
	var pages:=MeshInstance3D.new()
	var page_box:=BoxMesh.new()
	page_box.size=Vector3(.192,.027,.253)
	pages.mesh=page_box
	var paper:=StandardMaterial3D.new();paper.albedo_color=Color("#f3dfb4")
	pages.material_override=paper
	carry_prop.add_child(pages);pages.position=Vector3(.009,-.013,0)
	var strip:=MeshInstance3D.new()
	var label_box:=BoxMesh.new();label_box.size=Vector3(.116,.003,.065)
	strip.mesh=label_box;strip.material_override=paper
	carry_prop.add_child(strip);strip.position=Vector3(0,.018,-.054)
