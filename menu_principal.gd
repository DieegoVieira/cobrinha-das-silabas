extends Control

# Menu Principal — Tela inicial com botão Jogar, seleção de níveis e animações

@onready var btn_jogar: Button = $CentroMenu/BtnJogar
@onready var btn_facil: Button = $CentroMenu/HBoxNiveis/BtnFacil
@onready var btn_medio: Button = $CentroMenu/HBoxNiveis/BtnMedio
@onready var btn_dificil: Button = $CentroMenu/HBoxNiveis/BtnDificil
@onready var cobra_mascote: TextureRect = $CobraMascote
@onready var titulo: Label = $CentroMenu/Titulo
@onready var hud: VBoxContainer = $HUDAcessibilidade
@onready var som_botao: AudioStreamPlayer = $SomBotao

# Referências para esferas decorativas
@onready var esfera1: Label = $EsferaDeco1
@onready var esfera2: Label = $EsferaDeco2
@onready var esfera3: Label = $EsferaDeco3

var tempo_animacao: float = 0.0

# Cores dos botões de nível
var cor_facil_ativo = Color("#4CAF50")
var cor_facil_inativo = Color("#81C784")
var cor_medio_ativo = Color("#FF9800")
var cor_medio_inativo = Color("#FFB74D")
var cor_dificil_ativo = Color("#F44336")
var cor_dificil_inativo = Color("#E57373")

func _ready():
	# Conectar botões
	btn_jogar.pressed.connect(_on_jogar)
	btn_facil.pressed.connect(_on_facil)
	btn_medio.pressed.connect(_on_medio)
	btn_dificil.pressed.connect(_on_dificil)
	hud.sair_pressionado.connect(_on_sair)
	
	# Estado inicial: Fácil selecionado
	_atualizar_botoes_nivel()
	
	# Animação de entrada do título
	_animar_entrada()

func _process(delta):
	tempo_animacao += delta
	
	# Animação de balanço da cobra mascote (idle)
	if cobra_mascote:
		cobra_mascote.rotation = sin(tempo_animacao * 1.5) * 0.05
	
	# Animação flutuante das esferas decorativas
	if esfera1:
		esfera1.position.y = esfera1.get_meta("base_y", esfera1.position.y) + sin(tempo_animacao * 2.0) * 8.0
		if not esfera1.has_meta("base_y"):
			esfera1.set_meta("base_y", esfera1.position.y)
	if esfera2:
		esfera2.position.y = esfera2.get_meta("base_y", esfera2.position.y) + sin(tempo_animacao * 2.5 + 1.0) * 10.0
		if not esfera2.has_meta("base_y"):
			esfera2.set_meta("base_y", esfera2.position.y)
	if esfera3:
		esfera3.position.y = esfera3.get_meta("base_y", esfera3.position.y) + sin(tempo_animacao * 1.8 + 2.0) * 6.0
		if not esfera3.has_meta("base_y"):
			esfera3.set_meta("base_y", esfera3.position.y)
	
	# Animação de pulsar do botão Jogar
	if btn_jogar:
		var escala = 1.0 + sin(tempo_animacao * 3.0) * 0.03
		btn_jogar.scale = Vector2(escala, escala)

func _animar_entrada():
	# Fade in do título
	if titulo:
		titulo.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(titulo, "modulate:a", 1.0, 0.8).set_ease(Tween.EASE_OUT)
	
	# Slide in da cobra mascote
	if cobra_mascote:
		var pos_final = cobra_mascote.position
		cobra_mascote.position.x -= 200
		cobra_mascote.modulate.a = 0.0
		var tween2 = create_tween()
		tween2.set_parallel(true)
		tween2.tween_property(cobra_mascote, "position:x", pos_final.x, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween2.tween_property(cobra_mascote, "modulate:a", 1.0, 0.6)
	
	# Fade in dos botões
	if btn_jogar:
		btn_jogar.modulate.a = 0.0
		var tween3 = create_tween()
		tween3.tween_interval(0.3)
		tween3.tween_property(btn_jogar, "modulate:a", 1.0, 0.5)

func _on_jogar():
	som_botao.play()
	Global.resetar_estatisticas()
	get_tree().change_scene_to_file("res://principal.tscn")

func _on_facil():
	som_botao.play()
	Global.dificuldade = 0
	_atualizar_botoes_nivel()

func _on_medio():
	som_botao.play()
	Global.dificuldade = 1
	_atualizar_botoes_nivel()

func _on_dificil():
	som_botao.play()
	Global.dificuldade = 2
	_atualizar_botoes_nivel()

func _on_sair():
	get_tree().quit()

func _atualizar_botoes_nivel():
	# Reset todos para estilo inativo
	_estilizar_botao(btn_facil, cor_facil_inativo, false)
	_estilizar_botao(btn_medio, cor_medio_inativo, false)
	_estilizar_botao(btn_dificil, cor_dificil_inativo, false)
	
	# Destacar o selecionado
	match Global.dificuldade:
		0: _estilizar_botao(btn_facil, cor_facil_ativo, true)
		1: _estilizar_botao(btn_medio, cor_medio_ativo, true)
		2: _estilizar_botao(btn_dificil, cor_dificil_ativo, true)

func _estilizar_botao(btn: Button, cor: Color, ativo: bool):
	var style = StyleBoxFlat.new()
	style.bg_color = cor
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_right = 14
	style.corner_radius_bottom_left = 14
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	
	if ativo:
		style.border_width_bottom = 4
		style.border_width_top = 4
		style.border_width_left = 4
		style.border_width_right = 4
		style.border_color = Color.WHITE
		btn.scale = Vector2(1.15, 1.15)
	else:
		btn.scale = Vector2(1.0, 1.0)
	
	btn.add_theme_stylebox_override("normal", style)
	
	# Hover style
	var style_hover = style.duplicate()
	style_hover.bg_color = cor.lightened(0.15)
	btn.add_theme_stylebox_override("hover", style_hover)
	
	# Pressed style
	var style_pressed = style.duplicate()
	style_pressed.bg_color = cor.darkened(0.1)
	btn.add_theme_stylebox_override("pressed", style_pressed)
