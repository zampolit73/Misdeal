extends "res://scripts/dev/act2_ground_v19.gd"
## F6 only. Sample the visible walk atlas without changing its timing.
var sole_enabled := true
var plants := {}
var impressions := 0
var held := 0
var pivots := 0

# Use the widest grounded stance and the opposite half-cycle. The lower
# silhouette, rather than transparent cell padding, supplies both shoe edges.
func _sample_cycle(actor: BattleUnit) -> Dictionary:
	var frames := actor.sprite_frames
	var count := frames.get_frame_count("walk")
	var spans: Array[Vector2] = []
	var best := 0
	for i in count:
		var img := frames.get_frame_texture("walk",i).get_image()
		if img.is_compressed(): img.decompress()
		var sole := mini(img.get_height()-1,roundi(actor.get_animation_sole_y()))
		var lo := img.get_width()
		var hi := -1
		for y in range(mini(sole+2,img.get_height()-1),maxi(-1,sole-10),-1):
			for x in img.get_width():
				if img.get_pixel(x,y).a < 0.65: continue
				lo = mini(lo,x)
				hi = maxi(hi,x)
			if hi-lo >= 10: break
		var center := img.get_width()*0.5
		spans.append(Vector2(lo-center,hi-center))
		if hi-lo > spans[best].y-spans[best].x: best = i
	var other := (best+floori(count*0.5))%count
	return {best:spans[best],other:spans[other]}

func _collect_steps() -> void:
	if not sole_enabled:
		super._collect_steps()
		return
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive: continue
		var foot: Vector2 = _ritual_stage.display_point(actor)+CONTACT
		if not tracks.has(actor):
			tracks[actor] = {"last":actor.position,"foot":foot,"cel":-1,"dir":Vector2.ZERO,"side":1.0}
		var track: Dictionary = tracks[actor]
		var travel: Vector2 = actor.position-track.last
		var motion: Vector2 = foot-track.foot
		track.last = actor.position
		track.foot = foot
		if actor.frame_state != "walk" or actor.sprite_frames == null:
			track.cel = -1
			track.dir = Vector2.ZERO
			continue
		var frames := actor.sprite_frames
		var n := frames.get_frame_count("walk")
		if n < 2: continue
		var cel := int(actor.frame_time*frames.get_animation_speed("walk"))%n
		var changed: bool = cel != track.cel
		track.cel = cel
		if not actor.visual_moving or travel.length_squared()<0.01 or motion.length_squared()<0.01:
			held += 1
			continue
		if motion.length()>30.0 or travel.length()>30.0: continue
		var direction := motion.normalized()
		var pivot := direction.dot(track.dir)<-0.25
		track.dir = direction
		if pivot:
			pivots += 1
			continue
		if not changed or actor.art_sprite.texture != frames.get_frame_texture("walk",cel): continue
		if not plants.has(frames): plants[frames] = _sample_cycle(actor)
		if not plants[frames].has(cel): continue
		var span: Vector2 = plants[frames][cel]
		if span.y <= span.x: continue
		if actor.art_sprite.flip_h: span = Vector2(-span.y,-span.x)
		var edge := span.y if direction.x>=0.0 else span.x
		var inset := minf(5.0,(span.y-span.x)*0.5)
		var dx := (edge-signf(direction.x)*inset)*actor.art_sprite.scale.x
		track.side *= -1.0
		var origin: Vector2 = foot+Vector2(dx+actor.art_sprite.position.x,track.side*2.0)
		steps.append({"pos":origin.round(),"time":seconds,"dir":-direction,"side":track.side})
		impressions += 1

func _paint_mark(mark: Dictionary, forest: bool) -> void:
	if not sole_enabled:
		super._paint_mark(mark,forest)
		return
	var t: float = (seconds-mark.time)/0.84
	var at: Vector2 = mark.pos
	var back: Vector2 = mark.dir
	var width: Vector2 = back.orthogonal()*mark.side
	var fade := 1.0-smoothstep(0.25,1.0,t)
	var dark := Color(0.10,0.055,0.025,fade*0.48)
	ground_pass.draw_line(at-back*4,at+back*3,dark,4)
	ground_pass.draw_line(at+back*6,at+back*9,dark,3)
	if t>=0.60: return
	var u := t/0.60
	# Fine chalk hangs in the lee of the foot. Forest grit falls faster.
	var tint := Color("be7838") if forest else Color("fbe6c8")
	for i in 8:
		var q := minf(1.0,u*(1.0+0.13*(i%4))*(1.21 if forest else 1.0))
		var point := at+back*(4.0+(10.0+i*3)*q)+width*((i%3-1)*7.0*q)
		point.y -= (5+i%4*3)*4.0*q*(1.0-q)
		tint.a = (1.0-q)*(0.65 if forest else 0.48)
		ground_pass.draw_rect(Rect2(point.round(),Vector2(3+i%3,2)),tint)
		if not forest:
			tint.a *= 0.24
			ground_pass.draw_rect(Rect2(point.round()-Vector2(5,2),Vector2(14,6)),tint)
