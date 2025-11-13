class_name TextLayer
extends CanvasLayer

# This canvas layer handles displaying text to the screen, such as dialog and book pages.
# When we give it dialog text, it shows a text box with the text and pauses the game.

# When initialized, it takes a book pages object and shows the first page.
	# It also pauses the game.

# If it's a book pages object, it shows the first page of the book.
	# The player can press buttons to go to the next page.
	# If they go past the last page, it hides the text box and resumes the game.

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
