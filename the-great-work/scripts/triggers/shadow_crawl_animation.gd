extends Marker3D

@onready var running_crawl_imported: Node3D = $"Running Crawl_Imported"
@onready var animation_player: AnimationPlayer = $"Running Crawl_Imported/AnimationPlayer"

const SOUND = preload("res://assets/sounds/sfx/shadow/shadow_crawl.mp3")
var played : bool = false

# 当节点首次进入场景树时调用
func _ready() -> void:
	running_crawl_imported.hide()
	GameManager.shadow_crawl_trigger.connect(_on_player_walk_by)


func _on_player_walk_by():
	if played:
		return
	running_crawl_imported.show()
	animation_player.play("Crawl_downstairs")
	SfxManager.play_sound(SOUND, 0.0, +5.0)
	played = true
