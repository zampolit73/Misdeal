extends Node
## Installed on an already open CampStop by the branch review. Owns display
## and the lens only. The stock CampStop still applies and persists the action.
var table:Control
var hall:Node3D
var lens:Camera3D
var pieces:Node3D
var view:Control
var mode:=1
var age:=0.
var since:=-1.
var result:=""
var answers:=0
var restored:=false
var hidden:Array[Node]=[]
var paused_nodes:Dictionary={}
var bench:=0.
var action_time:=0.
var original_fov:=45.
var previous_focus:=-1

func install(host:Control, which:int) -> void:
	name="CampDisplay"
	table=host
	mode=which
	hall=host.get_node("DealerHall") as Node3D
	lens=hall.camera
	original_fov=lens.fov
	var panel:=host.get_node("CampStop") as Control
	process_priority=15
	for child in host.get_children():
		if child is CanvasItem and child!=panel and child.visible:
			hidden.append(child)
			child.hide()
	for child in hall.get_children():
		if child is Node2D or child.name=="FateCircle":
			if child.visible:
				hidden.append(child)
				child.hide()
			paused_nodes[child]=child.process_mode
			child.process_mode=Node.PROCESS_MODE_DISABLED
	hall.inspected=-1
	hall.selected=-1
	hall.hovered=-1
	hall.lean=0.
	var old:=panel.get_node("CampRest")
	panel.remove_child(old)
	old.free()
	view=load("res://scripts/table/camp_on_table.gd").new() as Control
	panel.add_child(view)
	var font=load("res://scripts/ui/misdeal_typography.gd")
	var data:Dictionary=load("res://scripts/table/embers_data.gd").quote()
	view.build(panel._title(),data,font.face(),font.face(true),mode)
	view.modulate.a=0.
	panel._message=view.message
	panel._action_buttons=view.action_buttons
	panel.finished.disconnect(table._resume_after_camp_stop)
	panel.finished.connect(_accept)
	view.action_requested.connect(panel._choose)
	pieces=load("res://scripts/table/camp_relief.gd" if mode==1 else "res://scripts/table/camp_miniatures.gd").new() as Node3D
	hall.add_child(pieces)
	pieces.build()

func _accept(delta:String) -> void:
	answers+=1
	since=0.
	result=delta
	view.reparent(table)
	view.z_index=100
	view.receipt=delta
	if hall.body_study!=null:
		hall.body_study.react_to("respect")
	print("TABLE_CAMP_ACTION ",mode," ",age," ",result)

func _process(dt:float) -> void:
	if restored or not is_instance_valid(view): return
	age+=dt
	if since>=0.: since+=dt
	var enter:=smoothstep(.47,2.03,age)
	var exit_t:=smoothstep(1.55,2.48,since)
	var reveal:=smoothstep(.65,2.,age)*(1.-exit_t)
	var heat:Vector3=view.heat
	pieces.update_scene(age,heat,reveal,since)
	bench=lerpf(bench,heat.z-heat.x,1.-exp(-dt*4.1))
	var pos:=Vector3(0,3.99,7.85)
	var aim:=Vector3(0,1.45,-.55)
	var blend:=enter*(1.-exit_t)
	if mode==1:
		lens.position=pos.lerp(Vector3(.075*bench,4.01,7.79),blend)
		lens.look_at(aim.lerp(Vector3(.09*bench,1.35,-.40),blend))
	else:
		lens.position=pos.lerp(Vector3(-.31*bench,4.2,6.50),blend)
		lens.look_at(aim.lerp(Vector3(.10*bench,1.28,.62),blend))
		lens.fov=lerpf(original_fov,41.,blend)
	view.modulate.a=smoothstep(.98,1.72,age)*(1.-smoothstep(1.52,2.13,since))
	if since>=2.5:
		_finish()

func _finish() -> void:
	restored=true
	lens.fov=original_fov
	lens.position=Vector3(0,3.99,7.85)
	lens.look_at(Vector3(0,1.45,-.55))
	pieces.hide()
	pieces.queue_free()
	view.hide()
	view.queue_free()
	for child in hidden:
		if is_instance_valid(child): child.show()
	for child in paused_nodes:
		if is_instance_valid(child): child.process_mode=paused_nodes[child]
	paused_nodes.clear()
	hidden.clear()
	table._resume_after_camp_stop(result)
	print("TABLE_CAMP_RETURN ",mode," ",age)
	set_process(false)
