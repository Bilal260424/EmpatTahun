extends RefCounted
class_name CastFinishing

# Small authored silhouette accents in head-local coordinates (front = -Z).
static func oval(parent:Node3D, pos:Vector3, size:Vector3, color:Color, tilt:float=0.0)->void:
	var mesh:=SphereMesh.new()
	mesh.radius=1.0
	mesh.height=2.0
	mesh.radial_segments=16
	mesh.rings=8
	var node:=MeshInstance3D.new()
	node.add_to_group("cast_finishing_detail")
	node.mesh=mesh
	node.position=pos
	node.scale=size
	node.rotation.z=tilt
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.78
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

static func attach(head:Node3D, variant:int, hair:Color, hero:bool, style:int)->void:
	if hero:
		# Chaca: side-parted swept fringe, small gold drop earrings.
		oval(head,Vector3(-.060,.302,-.080),Vector3(.070,.038,.038),hair,-.36)
		oval(head,Vector3(.045,.318,-.083),Vector3(.081,.035,.038),hair,.25)
		for side in [-1.0,1.0]:
			oval(head,Vector3(side*.132,.095,-.013),Vector3(.012,.026,.011),Color("#c99a49"))
			oval(head,Vector3(side*.132,.063,-.013),Vector3(.014,.015,.012),Color("#e0b86b"))
		return
	# Distinct parting and temples for the rest of the cast; avoid adding
	# hair over hijabs or caps.
	if style==4 or style==5:return
	var side:float=1.0 if variant%2==0 else -1.0
	oval(head,Vector3(side*.052,.308,-.081),Vector3(.073,.031,.037),hair,side*.28)
	if style==1 or style==2:
		oval(head,Vector3(-side*.105,.228,-.052),Vector3(.027,.080,.032),hair,side*.13)

# Chaca's signature styling: fine necklace, pendant and hair clip.
# The outfit and bag remain separate from the body mesh.
static func chaca_details(torso:Node3D, head:Node3D)->void:
	var gold:=Color("#cda55c")
	oval(torso,Vector3(0,1.355,-.092),Vector3(.018,.023,.009),gold)
	# A small chain follows the neckline in two angled segments.
	for side in [-1.0,1.0]:
		var chain:=Node3D.new()
		torso.add_child(chain)
		chain.position=Vector3(side*.044,1.376,-.088)
		chain.rotation.z=side*.65
		oval(chain,Vector3.ZERO,Vector3(.007,.048,.006),gold)
	oval(head,Vector3(.108,.298,-.047),Vector3(.027,.009,.009),gold,-.35)
