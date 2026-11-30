extends Node2D
# Sample for Pixel Cyberpunk Street 1.2.3. Builds SpriteFrames for all 14 characters x 5 clips from characters.png and
# shows them in front of the showcase map with a 2D glow WorldEnvironment. Left/Right: change clip. Run headless in Godot 4.7.2 (scene instantiates, 70 animations build); visuals not checked.
const CHARS := ["ronin", "hacker", "punk", "cop", "gangster", "chef", "courier", "cyborg", "medic", "dancer", "secbot", "cyberdog", "spiderbot", "drone"]
const FW := 64
const FH := 32
# clip: [first frame, frame count, fps, loop]
const CLIPS := {"walk": [0, 6, 9.0, true], "idle": [6, 4, 4.5, true], "attack": [10, 4, 11.0, true], "hurt": [14, 2, 6.0, true], "death": [16, 5, 7.0, false]}
var clip_names: Array = CLIPS.keys()
var clip_i := 0
var sprites: Array[AnimatedSprite2D] = []
func _ready() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_CANVAS
    env.glow_enabled = true
    env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
    env.glow_intensity = 0.7
    env.glow_bloom = 0.05
    var we := WorldEnvironment.new()
    we.environment = env
    add_child(we)
    var bg := Sprite2D.new()
    bg.texture = load("res://street_showcase.png")
    bg.centered = false
    bg.scale = Vector2(2, 2)
    add_child(bg)
    var tex: Texture2D = load("res://characters.png")
    var frames := SpriteFrames.new()
    frames.remove_animation("default")
    for row in CHARS.size():
        for clip in CLIPS:
            var info: Array = CLIPS[clip]
            var anim := "%s_%s" % [CHARS[row], clip]
            frames.add_animation(anim)
            frames.set_animation_speed(anim, info[2])
            frames.set_animation_loop(anim, info[3])
            for i in info[1]:
                var at := AtlasTexture.new()
                at.atlas = tex
                at.region = Rect2((info[0] + i) * FW, row * FH, FW, FH)
                frames.add_frame(anim, at)
    for row in CHARS.size():
        var sp := AnimatedSprite2D.new()
        sp.sprite_frames = frames
        sp.scale = Vector2(2, 2)
        sp.position = Vector2(60 + (row % 7) * 176, 380 + (row / 7) * 150)
        sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        add_child(sp)
        sprites.append(sp)
    _play()
func _play() -> void:
    for row in sprites.size():
        sprites[row].play("%s_%s" % [CHARS[row], clip_names[clip_i]])
func _unhandled_input(e: InputEvent) -> void:
    if e.is_action_pressed("ui_right"):
        clip_i = (clip_i + 1) % clip_names.size()
        _play()
    elif e.is_action_pressed("ui_left"):
        clip_i = (clip_i - 1 + clip_names.size()) % clip_names.size()
        _play()
