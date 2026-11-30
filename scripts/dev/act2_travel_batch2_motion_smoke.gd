extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/travel/act2/batch2_storyboard.json")
var failures:=0
var checks:=0
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("TRAVEL II motion: "+label)
func _run() -> void:
	var films:=0
	for p in STORY.data:
		for b in p.branches:
			films+=1
			var stage:=FILM.new()
			root.add_child(stage)
			_check(FILM.supports_event(p.id,b.id),"supported real outcome")
			stage.profile=FILM.MANIFEST.data[p.id]
			stage.motion=stage.profile.branches[b.id]
			for rank in 3:
				var start: Vector2=stage._route(0.0,rank)
				var stop: Vector2=stage._route(FILM.IN_END,rank)
				var side: float=float(stage.profile.side)
				_check((start.x-stop.x)*side>0.0,"approach along open side")
				_check((stop.x-float(stage.profile.clear))*side>0.0,"stop outside action zone")
				if b.id=="boat":
					var on_deck: Vector2=stage._route(FILM.SAIL_START,rank)
					_check(stage._route(FILM.FILM_END,rank).is_equal_approx(on_deck+stage._boat_offset(FILM.FILM_END)),"passenger follows boat")
					_check(not stage._hero_moving(FILM.FILM_END,rank),"no walking while sailing")
				else:
					_check((stage._route(FILM.FILM_END,rank).x-stop.x)*side>0.0,"exit by open side")
			var missing: Array[String]=stage.required_missing(p.id)
			if not missing.is_empty():
				_check(not stage.configure_event(p.id,["knight"],b.id) and not stage.available,"missing art safely refuses playback")
			else:
				_check(stage.configure_event(p.id,["knight","ranger","mage"],b.id),"authored assets load")
				if stage.available:
					for t in [0.0,3.2,4.9,7.0,9.6,0.0]:
						stage.seek(t)
						_check(stage.actors.size()==3,"actual roster retained")
			stage.free()
	_check(films==9,"nine real outcomes")
	print("TRAVEL II motion: %d/%d checks; %d failures" % [checks-failures,checks,failures])
	quit(0 if failures==0 else 1)
