extends "res://scripts/travel/cinematic_v5/road_v5.gd"
func _road_camera(t: float) -> Transform2D:
	var focus := _p(profile.focus)
	var e := smoothstep(0.7,ARRIVAL,t)*(1.0-smoothstep(DEPARTURE,6.4,t))
	var zoom := 1.012+e*0.09
	var camera_focus := Vector2(640,360).lerp(focus,0.7*e)
	return Transform2D(0,Vector2.ONE*zoom,0,Vector2(clampf(640-camera_focus.x*zoom,1280-1280*zoom,0),clampf(360-camera_focus.y*zoom,720-720*zoom,0)))
