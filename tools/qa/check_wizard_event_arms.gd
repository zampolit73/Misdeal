extends SceneTree
## Include the hall's extra horizontal scale. Check the final event pose.
## Exercise three and four slots at fixed simulation rates, including early duplicate confirmation.

const Dealer := preload("res://scripts/qa/dealer_body.gd")
const Grasp := preload("res://scripts/event/ritual_grasp.gd")
const Deal := preload("res://scripts/event/tarot_deal.gd")

class Hall extends Node3D:
	func _update_contact() -> void:
		pass

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var actor := Dealer.new()
	root.add_child(actor)
	actor.position=Vector3(0,1.02,-2.91)
	actor.scale=Vector3(1.52*1.065,1.32,1.0)
	if not actor.mount() or not actor.check_motion():
		push_error("missing Keeper rig")
		quit(1)
		return
	var rig := actor.rig
	rig.set_bone_pose_scale(actor.head,Vector3(0.96,1.035,1.11))
	for i in 2:
		var wrist := actor.wrists[i]
		var elbow := actor.elbows[i]
		rig.set_bone_pose_position(elbow,rig.get_bone_rest(elbow).origin+Vector3(0,-0.074,-0.10 if i==0 else 0.025))
		rig.set_bone_pose_position(wrist,rig.get_bone_rest(wrist).origin+Vector3(0,-0.169,-0.14 if i==0 else 0.035))
	actor.pose(0.0,-1,0.0)

	root.size=Vector2i(1280,720)
	var stage := Hall.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.fov=45.
	camera.position=Vector3(0.,4.85,7.85)
	camera.look_at(Vector3(0,2.31,-.55))
	var linked := "--linked" in OS.get_cmdline_user_args()
	var peak_load := Vector2.ZERO
	var runs := 0
	var failures := 0
	var peak := Vector3.ZERO
	var lean_peak := 0.
	var drive_peak := 0.
	var fastest_release := 0.
	var settled := 0
	for fps: int in [24,30,60,120]:
		var biggest := Vector2.ZERO
		for count: int in [3,4]:
			for slot: int in count:
				for quick in [false,true]:
					var grip := Grasp.new(actor)
					var story := "gravedigger_shop" if quick else "last_signal"
					if linked:
						story = "whispering_well" if count==3 else ("debtor_bones" if quick else "candle_seller")
					actor.event_arms.bind_story(story)
					if actor.event_arms.linked!=linked: failures+=1
					grip.story = story if linked else "blood_ledger"
					var deal := Deal.new()
					stage.add_child(deal)
					var faces:Array[Control]=[]
					var cards:Array[Button]=[]
					for i in count:
						var b := Button.new()
						stage.add_child(b)
						var face := TextureRect.new()
						b.add_child(face)
						face.size=Vector2(202,298)
						face.pivot_offset=face.size*.5
						b.position=Vector2(539+(i-(count-1)*.5)*226.,387.)
						face.rotation=.013*(i-(count-1)*.5)
						cards.append(b)
						faces.append(face)
					deal.mount(grip,camera,cards,faces,null)
					var fired := int(fps*.31) if quick else int(fps*1.98)
					var previous: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
					var resting: Array[bool] = [false,false]
					for tick in range(fired+int(fps*3.16)):
						var age := float(tick)/fps
						var after:float=float(tick-fired)/fps if tick>=fired else -1.
						actor.pose(age,-1,0.)
						if tick==fired:
							deal.commit(slot)
							deal.commit((slot+1)%count)
						if after>=0.:
							for f in faces:
								f.position.y=-31.*smoothstep(0.,.30,after)
								f.scale=Vector2.ONE*(1.-.174*smoothstep(0.,.30,after))
							grip.prepare(1.3+after,after,slot)
						deal.advance(age,after)
						var left := grip.pad(0)
						var right := grip.pad(1)
						var chest_before := rig.get_bone_pose(actor.chest)
						var head_before := rig.get_bone_pose(actor.head)
						var shoulder := rig.get_bone_parent(actor.elbows[1])
						var support_before := rig.get_bone_pose_position(shoulder)
						if linked:
							var elapsed := maxf(0.,age-Deal.DEAL_END+.12)
							var action := "gamble_success" if quick else "knight"
							var carry := smoothstep(2.1,2.45,after)*(1.-smoothstep(2.88,3.25,after)) if count==3 else 0.
							actor.event_arms.solve(rig,actor.elbows,actor.wrists,actor.head,story,elapsed,after,
								carry,1./fps,deal.shoulder_effort(age,after),action if after>=0. else "")
							actor.finish_event_cloth()
							for load_pair: Vector2 in actor.event_arms.sleeve_load:
								if not load_pair.is_finite() or absf(load_pair.y)>.631: failures+=1
								peak_load = peak_load.max(load_pair.abs())
							if actor.hood_last!=age or not actor.drape.sling.is_finite(): failures+=1
						else:
							actor.event_arms.solve(rig,actor.elbows,actor.wrists,actor.head,story,age,after,0.,1./fps)
							if actor.event_arms.clothed: actor.finish_event_cloth()
						lean_peak = maxf(lean_peak,chest_before.origin.distance_to(rig.get_bone_pose_position(actor.chest)))
						drive_peak = maxf(drive_peak,support_before.distance_to(rig.get_bone_pose_position(shoulder)))
						for h in 2:
							var upper := rig.get_bone_parent(actor.elbows[h])
							var root_pos := rig.to_global(rig.get_bone_global_pose(upper).origin)
							var bend := rig.to_global(rig.get_bone_global_pose(actor.elbows[h]).origin)
							var palm := rig.to_global(rig.get_bone_global_pose(actor.wrists[h]).origin)
							var err := Vector3(absf(root_pos.distance_to(bend)-1.58),
								absf(bend.distance_to(palm)-1.36),
								grip.pad(h).distance_to(left if h==0 else right))
							if not err.is_finite() or bend.x*(float(h)*2.-1.)<0.0:
								failures += 1
							peak = peak.max(err)
							# A hand releases only its final stack. Keep collecting on
							# the original clock, then settle on the upper sheet.
							var tip: Vector3 = grip.pad(h)
							var last: int = deal.last_take[h]
							if last>=0:
								var layer: int = deal.take_order[last]
								var phase := after-Deal.RETURN_AT-.075*h-Deal.STEP*layer
								if phase>=Deal.RELEASE and not (deal.collected & (1<<last)):
									failures+=1
								if phase>=Deal.STACKED+1.0/fps:
									var speed: float = tip.distance_to(previous[h])*fps/24.
									fastest_release = maxf(fastest_release,speed)
									var low := tip.y
									for finger in range(1,5):
										low = minf(low,grip.pad(h,finger).y)
									var level := 1.18+.036*layer
									if low<level-.0001: failures+=1
									if after>=3.06:
										if absf(low-level)>.0001: failures+=1
										resting[h] = true
							previous[h] = tip
						actor.event_arms.restore(rig)
						if rig.get_bone_pose(actor.chest)!=chest_before or rig.get_bone_pose(actor.head)!=head_before:
							failures += 1
					actor.event_arms.bind_story("")
					if actor.event_arms.linked or actor.event_arms.sleeve_load!=[Vector2.ZERO,Vector2.ZERO]: failures+=1
					settled += int(resting[0])+int(resting[1])
					var wanted:int=((1<<count)-1)^(1<<slot)
					var good:bool=(deal.chosen==slot and deal.collected==wanted
						and deal.rolled_in==wanted and deal.pressed_mask==wanted
						and deal.press_error<=9 and deal.contact_error<=.012)
					if not good:
						print("MISSED ",fps," ",count," ",slot," ",quick," ",deal.rolled_in," ",deal.pressed_mask," ",deal.press_error," ",deal.contact_error)
						failures+=1
					biggest=biggest.max(Vector2(deal.press_error,deal.contact_error))
					runs+=1
					deal.free()
					for b in cards:b.free()
		print("FREQUENCY ",fps," ",biggest)
	actor.event_arms.restore(rig)
	print("MAX_SLEEVE_LOAD ",peak_load)
	if linked and (peak_load.x<.35 or peak_load.y<.04): failures+=1
	print("BONE_ERRORS ",peak)
	print("CHEST_CLAVICLE ",lean_peak," ",drive_peak)
	if peak.length()>.0001 or lean_peak<.04 or drive_peak<.025: failures += 1
	print("RELEASE ",fastest_release," RESTING ",settled)
	if settled!=2*runs or fastest_release>.46: failures+=1
	print("CHOICES ",runs," FAILED ",failures)
	stage.free()
	actor.free()
	quit(1 if failures else 0)
