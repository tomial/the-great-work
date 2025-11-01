class_name TransitionLayer
extends CanvasLayer

@onready var screen: ColorRect = $Screen
@onready var progress_label: Label = $Progress

signal fade_out_finished
signal fade_in_finished

var duration


func request_transition(_duration, color : Color = Color.BLACK):
	var tween := create_tween()
	duration = _duration
	show()
	tween = get_tree().create_tween()
	tween.tween_property(screen, "modulate", color, duration)
	tween.finished.connect(
		func():
			fade_out_finished.emit()
	)

func fade_in():
	var tween := create_tween()
	tween.tween_property(screen, "modulate", Color.TRANSPARENT, 1.0)
	tween.finished.connect(
		func():
			hide()
			fade_in_finished.emit()
	)
