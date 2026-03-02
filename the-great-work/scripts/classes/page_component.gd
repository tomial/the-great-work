class_name PageComponent
extends Node

var page : Texture
var parent : Node
var text : DialogPiece

# 当节点首次进入场景树时调用
func _ready() -> void:
	parent = get_parent()
	if parent is Page:
		if parent.page:
			page = parent.page
		#if parent.text:
		#	text = parent.text

	if parent.has_user_signal("interacted"):
		parent.connect("interacted", Callable(self, "request_page_UI"))


func request_page_UI():
	if text:
		GameManager.request_text_UI(text)
	elif page:
		GameManager.request_page_UI(page)
