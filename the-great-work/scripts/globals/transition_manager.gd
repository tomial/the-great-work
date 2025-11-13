extends Node

const TRANSITION_LAYER = preload("res://scenes/ui/transition_layer.tscn")

var transition_layer : TransitionLayer
var duration := 2.0
var color := Color.BLACK

var progress : Array = [] # Tracking loading progress
var scene_name : String # Scene path to load
var scene_load_status := 0 # Status of the loading process
var is_loading : bool = false # Whether a scene is currently being loaded
# var is_preloading := false # Whether we are preloading a scene
var preloaded_scenes := {} # Store preloaded PackedScenes
var ready_to_change_scene := false

signal transition_finished
signal loading_finished
signal progress_percentage(value: float)

func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_ALWAYS
	transition_layer = TRANSITION_LAYER.instantiate()
	transition_layer.fade_in_finished.connect(self._on_fade_in_finished)
	#transition_layer.fade_out_finished.connect(self._on_fade_out_finished)
	add_child(transition_layer)
	transition_layer.hide()


# Start loading, whether preloading or changing scene
func load_scene(path: String, preloading: bool = false) -> void:
	# If the scene is already preloaded, use it immediately
	if preloaded_scenes.has(scene_name):
		if preloading: # This scene was already preloaded
			return		
		_transition_to_loaded_scene(preloaded_scenes[scene_name])

	# Otherwise, fade out and start loading
	await transition_layer.request_transition(duration, color)
	scene_name = path
	is_loading = true
	ready_to_change_scene = not preloading
	ResourceLoader.load_threaded_request(scene_name)


func allow_scene_change(allow: bool = true) -> void:
	ready_to_change_scene = allow



# --- PROCESS CHECK ---

func _process(_delta):
	if !is_loading or !scene_name:
		if ready_to_change_scene and preloaded_scenes.has(scene_name):
			_transition_to_loaded_scene(preloaded_scenes[scene_name])
		return

	scene_load_status = ResourceLoader.load_threaded_get_status(scene_name, progress)

	# Check if there are errors while loading:
	if scene_load_status == ResourceLoader.THREAD_LOAD_FAILED \
	or scene_load_status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		#push_error("Failed to load scene: ", scene_name)
		assert(false, "Failed to load scene: " + scene_name)

	if scene_load_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		progress_percentage.emit(progress) # For updating progress bar
		
	# Load the new scene as soon as it is finished
	if scene_load_status == ResourceLoader.THREAD_LOAD_LOADED:
		print("Scene loaded: ", scene_name)
		var packed_scene = ResourceLoader.load_threaded_get(scene_name)
		preloaded_scenes[scene_name] = packed_scene
		loading_finished.emit()
		is_loading = false
		
	if (ready_to_change_scene and preloaded_scenes.has(scene_name)):
		_transition_to_loaded_scene(preloaded_scenes[scene_name])


# --- APPLY / CLEANUP ---

func _transition_to_loaded_scene(scene: PackedScene) -> void:
	get_tree().change_scene_to_packed(scene)
	transition_layer.fade_in()
	scene_name = ""
	ready_to_change_scene = false


func _on_fade_in_finished() -> void:
	transition_finished.emit()
