class_name SceneLoader
extends Node

signal progress_changed(progress)
signal load_finished

var loading_screen: PackedScene = preload("uid://bwwniyeipdrrk")
var loaded_resource: PackedScene
var scene_path: String
var progress: Array = []
var use_sub_threads: bool = true
var parent: Node

func _ready() -> void:
    var os = OS.get_distribution_name()
    if os == "Fedora Linux":
        use_sub_threads = false


func load_scene(_scene_path: String, _parent: Node, play_transition: bool = true) -> Node:
    scene_path = _scene_path
    parent = _parent

    # Play loading screen if requested
    if play_transition:
        var new_load_screen = loading_screen.instantiate()
        progress_changed.connect(new_load_screen._on_progress_changed)
        load_finished.connect(new_load_screen._on_load_finished)
        add_child(new_load_screen)

        await new_load_screen.loading_screen_ready

    # Start loading
    var loaded_scene: Node = null
    var state = ResourceLoader.load_threaded_request(scene_path, "", use_sub_threads)
    if state == OK:
        while true:
            var load_status = ResourceLoader.load_threaded_get_status(scene_path, progress)
            progress_changed.emit(progress[0])
            
            match load_status:
                ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED:
                    push_error("Invalid Resource or Failed Load for ", scene_path)
                    break
                ResourceLoader.THREAD_LOAD_LOADED:
                    loaded_resource = ResourceLoader.load_threaded_get(scene_path)
                    loaded_scene = loaded_resource.instantiate()
                    parent.add_child(loaded_scene)
                    load_finished.emit()
                    break

    return loaded_scene