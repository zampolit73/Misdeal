extends RefCounted
## Shared artwork only. Opening a menu must not load the live table renderer.
const FACE := preload("res://assets/pixel/ui/chapel_v23/face.webp")
const GLASS := preload("res://assets/pixel/ui/chapel_v23/arch.webp")
const GLINT := preload("res://assets/pixel/ui/chapel_v23/glint.webp")
const PAPER := preload("res://assets/pixel/ui/chapel_v23/paper.webp")
const SEALS := [
	preload("res://assets/pixel/ui/chapel_v23/seal_0.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_1.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_2.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_3.webp")
]
