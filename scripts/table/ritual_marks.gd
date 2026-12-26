extends Node2D
## Fading diegetic marks for the most recent resolutions only.
## Rebuild from confirmed history on arrival. No preview of future cards.
const SPOTS := {
	"whispering_well": Vector2(633,526),
	"black_altar": Vector2(583,457),
	"last_camp": Vector2(715,520),
	"chained_prisoner": Vector2(617,575),
	"lost_purse": Vector2(692,489),
}
var marks: Array[String] = []

func _ready() -> void:
	z_index = -1
	for i in mini(RunState.resolved_card_ids.size(),4):
		marks.append(RunState.resolved_card_ids[-1-i])
	if not marks.any(func(key: String) -> bool: return SPOTS.has(key)):
		queue_free()
		return
	var tween := create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(self,"modulate:a",0.0,6.0)
	tween.tween_callback(queue_free)


func _draw() -> void:
	for i in marks.size():
		var id := marks[i]
		if not SPOTS.has(id): continue
		var strength := 1.0-i*0.23
		var pos: Vector2 = SPOTS[id]
		draw_set_transform(pos,0,Vector2(1.0,0.42))
		if id == "whispering_well":
			draw_circle(Vector2.ZERO,97,Color(0.028,0.098,0.11,0.33*strength),true,-1,true)
			for j in 17:
				var a := j*0.38
				draw_arc(Vector2.ZERO,95+sin(a*4.0),a,a+0.29,12,Color(0.37,0.57,0.63,0.41*strength),1.6,true)
		elif id == "chained_prisoner":
			for j in 4:
				draw_line(Vector2(-26,12*j),Vector2(24+j*7,-18+j*12),Color(0.69,0.48,0.30,0.49*strength),1.9,true)
		else:
			var stain := Color("958468")
			if id == "black_altar": stain = Color("7a1912")
			if id == "lost_purse": stain = Color("b18c4e")
			for j in 21:
				stain.a = strength*(0.39+0.16*sin(j*9))
				var point := Vector2(sin(j*2.7)*j*2,cos(j*1.35)*30)
				draw_circle(point,(1.6 if id != "black_altar" else 4.3)+sin(j*3.4),stain,true,-1,true)
