extends RefCounted

static func validate(data:Dictionary)->bool:
	var version:Variant=data.get("version",null)
	if not (version is int or version is float):return false
	if not is_finite(float(version)) or float(version)!=float(int(version)) or int(version) not in [2,3,4]:return false
	for key in ["profile","relations","wardrobe","inventory","decorations","roommate_memory"]:
		if data.has(key) and not data[key] is Dictionary:return false
	for key in ["day","minute","cash","energy","stage","visits","friend_count","study_count","work_day","weekly_allowance","academic_points","academic_count","academic_day","last_quiz_score","food","water","camera_yaw"]:
		if data.has(key) and not (data[key] is int or data[key] is float):return false
	for key in ["low_detail","carrying"]:
		if data.has(key) and not data[key] is bool:return false
	if data.has("zone") and not data["zone"] is String:return false
	if data.has("position"):
		if not data["position"] is Array or data["position"].size()!=3:return false
		for coordinate in data["position"]:
			if not (coordinate is int or coordinate is float):return false
	var profile_data:Dictionary=data.get("profile",{})
	for key in ["name","gender","outfit","budget"]:
		if profile_data.has(key) and not profile_data[key] is String:return false
	for key in ["skin","hair","hair_color","shirt","face"]:
		if profile_data.has(key) and not (profile_data[key] is int or profile_data[key] is float):return false
	for key in ["inventory","wardrobe","decorations","roommate_memory","relations"]:
		var values:Dictionary=data.get(key,{})
		for value in values.values():
			if key=="inventory" and not (value is int or value is float):return false
			if key in ["wardrobe","decorations"] and not value is bool:return false
			if key=="roommate_memory" and not (value is int or value is float):return false
			if key=="relations":
				if not value is Dictionary:return false
				for field in ["score","day","gain","talks"]:
					if value.has(field) and not (value[field] is int or value[field] is float):return false
	return true

static func write_atomic(path:String,data:Dictionary)->bool:
	var temporary:String=path+".tmp"
	var file:=FileAccess.open(temporary,FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(data));file.flush();file.close()
	var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(temporary))
	if not parsed is Dictionary or not validate(parsed):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false
	# Never replace a valid backup with a corrupt or unsupported primary save.
	if FileAccess.file_exists(path):
		var previous:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if previous is Dictionary and validate(previous):
			if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(path+".bak"))!=OK:
				DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
				return false
		elif previous is Dictionary and (previous.get("version",0) is int or previous.get("version",0) is float) and float(previous.get("version",0))>4:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
			return false
	if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var result:int=DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary),ProjectSettings.globalize_path(path))
	if result!=OK:
		if FileAccess.file_exists(path+".bak"):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(path+".bak"),ProjectSettings.globalize_path(path))
		return false
	return true

static func read_first_valid(candidates:Array[String])->Dictionary:
	var unsupported:bool=false
	for candidate in candidates:
		if not FileAccess.file_exists(candidate):continue
		var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if not parsed is Dictionary:continue
		var data:Dictionary=parsed
		var version:Variant=data.get("version",0)
		if (version is int or version is float) and int(version)>4:
			unsupported=true
			continue
		if not validate(data):continue
		return {"ok":true,"data":data,"path":candidate,"error":""}
	return {"ok":false,"data":{},"path":"","error":"Simpanan dibuat oleh versi game yang lebih baru. File asli tidak diubah." if unsupported else "Simpanan tidak valid atau tidak ditemukan."}
