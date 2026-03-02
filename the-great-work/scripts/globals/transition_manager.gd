extends Node

const TRANSITION_LAYER = preload("res://scenes/ui/transition_layer.tscn")

var transition_layer : TransitionLayer
var duration := 2.0
var color := Color.BLACK

var progress : Array = []  # 跟踪加载进度
var scene_name : String  # 要加载的场景路径
var scene_load_status := 0  # 加载过程的状态
var is_loading : bool = false  # 当前是否正在加载场景
# var is_preloading := false  # 是否正在预加载场景
var preloaded_scenes := {}  # 存储预加载的 PackedScenes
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


# 开始加载，无论是预加载还是切换场景
func load_scene(path: String, preloading: bool = false) -> void:
	# 如果场景已经预加载，立即使用它
	if preloaded_scenes.has(scene_name):
		if preloading:  # 这个场景已经预加载过了
			return		
		_transition_to_loaded_scene(preloaded_scenes[scene_name])

	# 否则，淡出并开始加载
	await transition_layer.request_transition(duration, color)
	scene_name = path
	is_loading = true
	ready_to_change_scene = not preloading
	ResourceLoader.load_threaded_request(scene_name)


func allow_scene_change(allow: bool = true) -> void:
	ready_to_change_scene = allow



# --- 进程检查 ---

func _process(_delta):
	if !is_loading or !scene_name:
		if ready_to_change_scene and preloaded_scenes.has(scene_name):
			_transition_to_loaded_scene(preloaded_scenes[scene_name])
		return

	scene_load_status = ResourceLoader.load_threaded_get_status(scene_name, progress)

	# 检查加载时是否有错误：
	if scene_load_status == ResourceLoader.THREAD_LOAD_FAILED \
	or scene_load_status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		#push_error("Failed to load scene: ", scene_name)
		assert(false, "Failed to load scene: " + scene_name)

	if scene_load_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		progress_percentage.emit(progress)  # 用于更新进度条
		
	# 场景加载完成后立即加载新场景
	if scene_load_status == ResourceLoader.THREAD_LOAD_LOADED:
		print("Scene loaded: ", scene_name)
		var packed_scene = ResourceLoader.load_threaded_get(scene_name)
		preloaded_scenes[scene_name] = packed_scene
		loading_finished.emit()
		is_loading = false
		
	if (ready_to_change_scene and preloaded_scenes.has(scene_name)):
		_transition_to_loaded_scene(preloaded_scenes[scene_name])


# --- 应用/清理 ---

func _transition_to_loaded_scene(scene: PackedScene) -> void:
	get_tree().change_scene_to_packed(scene)
	transition_layer.fade_in()
	scene_name = ""
	ready_to_change_scene = false


func _on_fade_in_finished() -> void:
	transition_finished.emit()
