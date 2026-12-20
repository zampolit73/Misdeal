extends SceneTree
## Run in a clean scratch project containing dealer.glb, after editor import.
func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var source := load("res://dealer.glb") as PackedScene
	if source == null:
		quit(1)
		return
	var model := source.instantiate()
	root.add_child(model)
	var rig := model.find_child("Skeleton3D", true, false) as Skeleton3D
	var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var meshes := model.find_children("*", "MeshInstance3D")
	if rig == null or player == null or meshes.size() != 1:
		quit(1)
		return
	var sleeve := meshes[0] as MeshInstance3D
	var elbow := rig.find_bone("Forearm")
	if sleeve.skin == null or sleeve.mesh.get_surface_count() != 2 or elbow < 0 or not player.has_animation("Dismiss"):
		quit(1)
		return
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Dismiss")
	var samples := PackedVector3Array()
	for time: float in [0.0, 0.5, player.current_animation_length]:
		player.seek(time, true)
		rig.force_update_all_bone_transforms()
		samples.append(rig.get_bone_global_pose(elbow) * Vector3(0, 0.70, 0))
	print("Dealer wrist samples ", samples)
	if samples[1].y - samples[0].y < 0.10 or samples[0].distance_to(samples[2]) > 0.003:
		quit(1)
		return
	print("DEALER_SLEEVE_PASS")
	quit()
