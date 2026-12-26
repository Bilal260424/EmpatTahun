extends Node3D
class_name DayAtmosphere

var env:Environment
var sunlight:DirectionalLight3D
var sky_material:ProceduralSkyMaterial
var rain:CPUParticles3D
var drizzle:float=0.0
var current_weather:String="clear"
var label_text:String="Cerah"
var last_minute:int=-1
var last_day:int=-1
var cloud_haze:float=0.0
var light_fraction:float=1.0
var render_clock:float=1.0
const WEATHER_NAMES:Dictionary={"clear":"Cerah","cloudy":"Berawan","rain":"Hujan"}

func setup(environment:Environment,sun:DirectionalLight3D)->void:
	env=environment;sunlight=sun
	sky_material=ProceduralSkyMaterial.new()
	sky_material.sky_top_color=Color("#668eb1")
	sky_material.sky_horizon_color=Color("#e3dac0")
	sky_material.ground_bottom_color=Color("#9aab9e")
	sky_material.ground_horizon_color=Color("#e3dac0")
	sky_material.sun_angle_max=4.0
	sky_material.sun_curve=0.12
	var sky:=Sky.new()
	sky.sky_material=sky_material
	sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.sky=sky;env.background_mode=Environment.BG_SKY
	rain=CPUParticles3D.new()
	rain.name="LocalRain"
	rain.amount=88
	rain.lifetime=1.0
	rain.preprocess=.15
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(7,1,7)
	rain.direction=Vector3(-.10,-1,.03)
	rain.spread=3
	rain.gravity=Vector3(0,-9,0)
	rain.initial_velocity_min=6.0;rain.initial_velocity_max=9.0
	rain.local_coords=false
	var streak:=BoxMesh.new();streak.size=Vector3(.014,.25,.014)
	var rmat:=StandardMaterial3D.new()
	rmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color=Color("#a0c3d7")
	streak.material=rmat
	rain.mesh=streak;rain.emitting=false
	add_child(rain)

static func weather_for(day:int,minute:int)->String:
	# Reproducible tropical day patterns; late afternoon rain, not random every frame.
	var pattern:int=posmod(day-1,5)
	if pattern in [0,3]:
		if minute>=900 and minute<1120:return "rain"
		if minute>=780 and minute<900:return "cloudy"
		if minute>=1120 and minute<1200:return "cloudy"
	if pattern==1:
		if minute>=435 and minute<560:return "rain"
		if minute<750 or minute>=1030:return "cloudy"
	if pattern==2 and minute>=700 and minute<990:return "cloudy"
	if pattern==4 and minute>=840 and minute<1020:return "rain"
	return "clear"

func update(delta:float,day:int,minute:int,at:Vector3,outdoors:bool,low_detail:bool)->void:
	var next:String=weather_for(day,minute)
	var clock_changed:bool=last_day!=day or last_minute!=minute or next!=current_weather
	if clock_changed:
		last_day=day;last_minute=minute;current_weather=next
		label_text=WEATHER_NAMES[next]
	var storm:float=1.0 if current_weather=="rain" else (.55 if current_weather=="cloudy" else 0.0)
	cloud_haze=move_toward(cloud_haze,storm,delta*.65)
	light_fraction=clampf(sin((float(minute)-355.0)/780.0*PI),0.0,1.0)
	var dusk:float=clampf(1.0-absf(float(minute)-1070)/105.0,0.0,1.0)
	var dawn:float=clampf(1.0-absf(float(minute)-405)/105.0,0.0,1.0)
	var warm:float=maxf(dusk,dawn)
	render_clock+=delta
	rain.global_position=at+Vector3(0,5.9,0)
	rain.emitting=outdoors and current_weather=="rain"
	var target_amount:int=40 if low_detail else 88
	if rain.amount!=target_amount:rain.amount=target_amount
	if render_clock<.16:return
	render_clock=0.0
	if not clock_changed and is_equal_approx(cloud_haze,storm):return
	var top:Color=Color("#25384c").lerp(Color("#6395bd"),light_fraction).lerp(Color("#778a93"),cloud_haze*.8)
	var horizon:Color=Color("#747d83").lerp(Color("#ebdfc5"),light_fraction).lerp(Color("#db9170"),warm*.65).lerp(Color("#aeb9b8"),cloud_haze*.65)
	sky_material.sky_top_color=top
	sky_material.sky_horizon_color=horizon
	sky_material.ground_horizon_color=horizon
	sunlight.light_color=Color("#fff1d3").lerp(Color("#e9a470"),warm*.45).lerp(Color("#d4e2e7"),cloud_haze*.45)
	sunlight.light_energy=lerpf(.20,1.12,light_fraction)*(1.0-cloud_haze*.5)
	env.ambient_light_color=Color("#aab8c2").lerp(Color("#eee1cb"),light_fraction)
	env.ambient_light_energy=lerpf(.33,.64,light_fraction)*(1.0-cloud_haze*.15)
	sunlight.rotation_degrees=Vector3(-18-light_fraction*36,-32+float(minute-720)*.035,0)
