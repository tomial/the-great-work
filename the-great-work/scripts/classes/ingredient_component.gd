class_name IngredientComponent
extends Node

var parent : Node


# 当节点首次进入场景树时调用
func _ready() -> void:
	parent = get_parent()
	
	assert(parent is Ingredient or Flare, "Parent is not an ingredient")
		
	if parent.has_user_signal("interacted"):
		parent.connect("interacted", Callable(self, "pick_up_ingredient"))


func pick_up_ingredient() -> void:
	GameManager.player.ingredient_in_hand = parent
