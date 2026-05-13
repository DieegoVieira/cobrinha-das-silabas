extends VBoxContainer

# HUD de acessibilidade — posicionado à esquerda da tela, centralizado verticalmente.
# Contém: Botão Sair, Botão Som (mute/unmute), Slider de Volume.
# Todos os ícones são desenhados programaticamente (sem imagens externas).

signal sair_pressionado

@onready var btn_sair: Button = $BtnSair
@onready var btn_som: Button = $BtnSom
@onready var slider_volume: VSlider = $SliderVolume

func _ready():
	btn_sair.pressed.connect(_on_sair)
	btn_som.pressed.connect(_on_som)
	slider_volume.value_changed.connect(_on_volume_changed)
	
	# Configura slider
	slider_volume.min_value = 0.0
	slider_volume.max_value = 1.0
	slider_volume.step = 0.05
	slider_volume.value = Global.volume_musica
	
	# Aplica estado atual do som
	_atualizar_visual_som()
	Global.aplicar_volume()

func _on_sair():
	sair_pressionado.emit()

func _on_som():
	Global.som_mutado = !Global.som_mutado
	_atualizar_visual_som()
	Global.aplicar_volume()

func _on_volume_changed(valor: float):
	Global.volume_musica = valor
	Global.aplicar_volume()

func _atualizar_visual_som():
	if Global.som_mutado:
		btn_som.text = "🔇"
		btn_som.tooltip_text = "Ativar Som"
	else:
		btn_som.text = "🔊"
		btn_som.tooltip_text = "Desativar Som"
