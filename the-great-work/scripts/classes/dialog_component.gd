class_name DialogComponent
extends Node

@export var dialog : Dialog

var parent : Node

# 当节点首次进入场景树时调用
func _ready() -> void:
	parent = get_parent()

	if parent.has_user_signal("interacted"):
		parent.connect("interacted", play_dialog.bind(dialog))


# 交互时调用
func play_dialog(_dialog : Dialog):
	assert(_dialog, "No dialog assigned to " + parent.name)
	if !_dialog:
		printerr("No dialog assigned to " + parent.name)
	DialogManager.play_dialog(_dialog)
