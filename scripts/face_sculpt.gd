extends RefCounted
class_name FaceSculpt

# Local-space morphs for the original P3 head. Front is +Z in Godot.
# Each entry: jaw width, cheek width, chin depth, brow width, nose length.
const FORMS:Array[Vector3]=[] # reserved for future authored morphs
const SHAPES:Array=[
[.90,1.04,.92,1.00,.95],[.87,1.10,.88,.96,.88],
[1.12,1.04,1.08,1.05,1.12],[.94,.95,1.02,1.02,1.08],
[.92,1.07,.94,.98,.94],[1.06,1.02,1.05,1.08,1.03],
[.88,.96,.95,.95,1.13],[.95,1.12,.91,1.02,.91],
[1.04,1.10,.95,1.04,.92],[1.08,1.03,1.06,1.05,1.09],
[.91,1.08,.94,.97,.91],[1.13,1.08,1.03,1.07,1.10],
[1.05,1.13,.95,1.04,.94],[1.12,1.02,1.10,1.08,1.13],
[.94,1.01,1.02,1.01,1.04],[1.10,.98,1.10,1.06,1.15],
[.91,.98,1.04,.98,1.05],[.97,1.10,.92,1.01,.94],
[1.08,1.06,1.02,1.05,1.08],[1.12,1.08,1.07,1.06,1.10]]
static func apply(part:MeshInstance3D, variant:int)->void:
	if part.mesh==null:return
	var source:Mesh=part.mesh
	var bounds:AABB=source.get_aabb()
	if bounds.size.y<.001:return
	var s:Array=SHAPES[posmod(variant,SHAPES.size())]
	var result:=ArrayMesh.new()
	for surface in range(source.get_surface_count()):
		var arrays:Array=source.surface_get_arrays(surface)
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX]==null:return
		var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		for i in range(verts.size()):
			var v:Vector3=verts[i]
			var h:float=clampf((v.y-bounds.position.y)/bounds.size.y,0,1)
			var jaw:float=1.0-smoothstep(.10,.42,h)
			var cheek:float=smoothstep(.12,.40,h)*(1.0-smoothstep(.48,.73,h))
			var brow:float=smoothstep(.52,.76,h)
			var width:float=1.0+(float(s[0])-1)*jaw+(float(s[1])-1)*cheek+(float(s[3])-1)*brow
			v.x=bounds.get_center().x+(v.x-bounds.get_center().x)*width
			v.z+=float(s[2]-1)*jaw*bounds.size.z*.22
			verts[i]=v
		arrays[Mesh.ARRAY_VERTEX]=verts
		result.add_surface_from_arrays(source.surface_get_primitive_type(surface),arrays)
		result.surface_set_material(surface,source.surface_get_material(surface))
	part.mesh=result
