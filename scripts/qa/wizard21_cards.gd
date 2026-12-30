extends SceneTree
## Isolated hand regression. Invoke with --headless --script res://scripts/qa/wizard21_cards.gd.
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
	actor.scale=Vector3(1.52,1.32,1.0)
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
	var runs := 0
	var failures := 0
	for fps: int in [24,30,60,120]:
		var biggest := Vector2.ZERO
		for count: int in [3,4]:
			for slot: int in count:
				for quick in [false,true]:
					var grip := Grasp.new(actor)
					grip.story="blood_ledger"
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
					for tick in range(fired+int(fps*3.08)):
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
	print("CHOICES ",runs," FAILED ",failures)
	stage.free()
	actor.free()
	quit(1 if failures else 0)
