extends Control

# Tela de intro — Exibe o vídeo IntroNinoEdu.ogv e depois vai para o menu principal.

@onready var video_player = $VideoStreamPlayer
@onready var btn_pular = $BtnPular

func _ready():
	btn_pular.pressed.connect(_pular_intro)
	video_player.finished.connect(_ir_para_menu)
	# Inicia o vídeo
	video_player.play()

func _input(event):
	# Pular com qualquer tecla também
	if event is InputEventKey and event.pressed:
		_pular_intro()

func _pular_intro():
	video_player.stop()
	_ir_para_menu()

func _ir_para_menu():
	get_tree().change_scene_to_file("res://menu_principal.tscn")
