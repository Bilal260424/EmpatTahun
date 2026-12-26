extends RefCounted
# Small, low-poly costume accents in the character's local metre coordinates.
# The torso pivot in the imported models uses the model origin, facing -Z.
class_name CostumeDetails

static func attach(torso:Node3D, hero:bool, outfit:String)->void:
	if not hero:return
	# Chaca's brass brooch and waist clasp. Kept clear of the blouse buttons.
	var brass:=StandardMaterial3D.new()
	brass.albedo_color=Color("#d9ad58")
	brass.metallic=.55
	brass.roughness=.38
	var leather:=StandardMaterial3D.new()
	leather.albedo_color=Color("#604535")
	leather.roughness=.82
	var gem:=StandardMaterial3D.new()
	gem.albedo_color=Color("#437b70")
	gem.roughness=.35
	ellipsoid(torso,Vector3(-.105,1.30,-.128),Vector3(.042,.052,.018),brass)
	ellipsoid(torso,Vector3(-.105,1.30,-.140),Vector3(.022,.030,.012),gem)
	# Belt buckle at the front, not across the face or hands.
	ellipsoid(torso,Vector3(0,.85,-.139),Vector3(.062,.036,.018),brass)
	ellipsoid(torso,Vector3(0,.85,-.151),Vector3(.035,.018,.010),leather)

static func ellipsoid(parent:Node3D, at:Vector3, size:Vector3, material:Material)->void:
	var mesh:=SphereMesh.new()
	mesh.radius=.5
	mesh.height=1.0
	mesh.radial_segments=8
	mesh.rings=4
	var part:=MeshInstance3D.new()
	part.mesh=mesh
	part.material_override=material
	part.position=at
	part.scale=size
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
