class_name TextLayer
extends CanvasLayer

# 此画布层处理在屏幕上显示文本，如对话和书页。
# 当我们给予它对话文本时，它会显示一个包含文本的文本框并暂停游戏。

# 初始化时，它接受一个书页对象并显示第一页。
	# 它也会暂停游戏。

# 如果是书页对象，它会显示书籍的第一页。
	# 玩家可以按按钮翻到下一页。
	# 如果超过最后一页，它会隐藏文本框并恢复游戏。

@onready var texture_rect: TextureRect = %TextureRect

var book : BookPages
var book_page : int = 0


func _ready() -> void:
	GameManager.text_layer = self
	GameManager.request_book_UI.connect(show_book)
	hide()


func _input(event: InputEvent) -> void:
	if !visible:
		return
	if event.is_action_pressed("interact") \
	or event.is_action_pressed("ui_accept") \
	or event.is_action_pressed("ui_cancel"):
		_on_next_button_pressed.call_deferred()


func _on_next_button_pressed() -> void:
	if not book:
		hide_layer()
		return
	
	var new_page = clamp(book_page + 1, 0, max(0, book.pages.size()))
	book_page = new_page
	show_book_page(book_page)


func show_book(book : BookPages) -> void:
	if not book:
		hide_layer()
		return
	
	self.book = book
	self.show()
	show_book_page(book_page)
	SfxManager.play_sound(SfxManager.OPEN_BOOK, 1.0, -8)
	get_tree().paused = true


func hide_layer() -> void:
	if not visible:
		return
	self.hide()
	book = null
	book_page = 0
	await get_tree().process_frame
	SfxManager.play_sound(SfxManager.OPEN_BOOK, 1.0, -8)
	get_tree().paused = false


func show_book_page(page : int) -> void:
	if not book:
		hide_layer()
		return

	if page < 0 or page >= book.pages.size():
		hide_layer()
		return

	book_page = page
	var page_texture : Texture2D = book.pages[book_page]
	if not page_texture:
		hide_layer()
		return
	texture_rect.texture = page_texture
	SfxManager.play_sound(SfxManager.PAGE_BOOK, 0.3, -8)
