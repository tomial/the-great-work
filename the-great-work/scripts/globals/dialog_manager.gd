extends Node

var dialog_layer : DialogLayer
var subtitles_layer : SubtitleLayer

const INTRO := preload("res://assets/dialog/intro_dialog.tres")

signal dialog_finished


# 首先创建 DialogPiece.new() 并设置 dialog_text 为要说的文本，dialog_name 为说话者名称
# 要在屏幕上显示对话，只需调用 DialogManager.show_text(DialoguePiece)
# 可以从任何地方调用


# 接受一个字符串并显示包含它的文本框
# 可选地，你可以在第二个参数中包含一个名称
func create_dialog_piece(text: String, speaker: String = "Melchiades:"):
	var dialog_piece := DialogPiece.new()
	dialog_piece.dialog_text = text
	dialog_piece.dialog_speaker = speaker

	var _dialog = Dialog.new()
	_dialog.dialog.append(dialog_piece)
	play_dialog(_dialog)

func create_subtitles_piece(text: String, duration: float = 2.0):
	var dialog_piece := DialogPiece.new()
	dialog_piece.dialog_text = text

	var _dialog = Dialog.new()
	_dialog.dialog.append(dialog_piece)
	play_subtitles(_dialog, duration)


func play_dialog(dialog : Dialog):
	GameManager.current_state = GameManager.GameState.DIALOG
	dialog_layer.play_dialog(dialog)


func play_subtitles(dialog : Dialog, duration : float = 2.0):
	#GameManager.current_state = GameManager.GameState.DIALOG
	subtitles_layer.play_subtitles(dialog, duration)


func play_shadow_subtitles(dialog_piece : DialogPiece, duration : float = 1.0):
	subtitles_layer.play_shadow_subtitles(dialog_piece, duration)


func play_cinematic(dialog : Dialog, duration : float):
	subtitles_layer.play_subtitles(dialog, duration)


func skip_dialog():
	dialog_layer.hide_text()


func _on_dialog_finished():
#	await get_tree().create_timer(0.2).timeout
	dialog_finished.emit()
	GameManager.current_state = GameManager.GameState.PLAYING


func _on_subtitle_finished():
	pass
