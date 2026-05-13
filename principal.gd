extends Node2D

const TAMANHO_CELULA = 40
var largura_tela = 18
var altura_tela = 14
var offset_x = 70
var offset_y = 10

# Cobra
var corpo_cobra = []
var direcao = Vector2.RIGHT
var proxima_direcao = Vector2.RIGHT

# Interpolação suave
var posicoes_anteriores = []
var lerp_progress: float = 1.0

# Jogo
var pontos = 0
var vidas = 5
var palavra_atual = {}
var silaba_atual_index = 0
var posicoes_comida = []
var textos_comida = []
var jogo_ativo = true
var jogo_pausado = false

# Animação
var tempo_animacao: float = 0.0
var lingua_visivel: bool = true
var confete_ativo: bool = false
var confete_timer: float = 0.0
var particulas_confete = []

# Cores
var cor_fundo1 = Color("#E8F5E9")
var cor_fundo2 = Color("#C8E6C9")
var cor_grade = Color("#A5D6A7")
var cor_cabeca = Color("#388E3C")
var cor_corpo = Color("#4CAF50")
var cor_corpo_claro = Color("#81C784")
var cor_olho = Color.WHITE
var cor_pupila = Color("#333333")
var cor_lingua = Color("#E91E63")
var cor_esfera1 = Color("#FFC107")
var cor_esfera_brilho = Color("#FFF9C4")
var cor_texto_esfera = Color("#3E2723")

var cores_confete = [
	Color("#E91E63"), Color("#2196F3"), Color("#FFEB3B"),
	Color("#4CAF50"), Color("#9C27B0"), Color("#FF5722"),
	Color("#00BCD4"), Color("#FF9800")
]

# Nós
@onready var timer = $TickMovimento
@onready var label_palavra = $PainelLateral/TextoPalavra
@onready var imagem_palavra = $PainelLateral/ImagemPalavra
@onready var label_pontos = $PainelLateral/TextoPontos
@onready var label_nivel = $PainelLateral/TextoNivel
@onready var label_vidas = $PainelLateral/TextoVidas
@onready var tela_correcao = $TelaCorrecao
@onready var texto_correcao = $TelaCorrecao/PainelCorrecao/TextoCorrecao
@onready var btn_continuar = $TelaCorrecao/PainelCorrecao/BotaoContinuar
@onready var tela_gameover = $TelaGameOver
@onready var texto_gameover_stats = $TelaGameOver/PainelGameOver/TextoStats
@onready var btn_recomecar = $TelaGameOver/PainelGameOver/BotaoRecomecar
@onready var btn_menu = $TelaGameOver/PainelGameOver/BotaoMenu
@onready var timer_lingua = $TimerLingua
@onready var hud = $HUDAcessibilidade
@onready var btn_pause = $BotaoPause
@onready var tela_pausa = $TelaPausa
@onready var texto_stats_pausa = $TelaPausa/PainelPausa/TextoStatsPausa
@onready var btn_retomar = $TelaPausa/PainelPausa/BotaoRetomar
@onready var btn_menu_pausa = $TelaPausa/PainelPausa/BotaoMenuPausa

# Áudio
@onready var musica_fundo = $MusicaFundo
@onready var som_acerto = $SomAcerto
@onready var som_erro = $SomErro
@onready var som_gameover = $SomGameOver
@onready var som_botao = $SomBotao

func _ready():
	corpo_cobra = [Vector2(5, 5), Vector2(4, 5)]
	posicoes_anteriores = corpo_cobra.duplicate()
	pontos = 0
	vidas = Global.get_vidas_iniciais()
	silaba_atual_index = 0
	jogo_ativo = true
	
	timer.wait_time = Global.get_velocidade_atual()
	timer.timeout.connect(_andar_cobra)
	timer_lingua.wait_time = 0.8
	timer_lingua.timeout.connect(func(): lingua_visivel = !lingua_visivel)
	timer_lingua.start()
	
	btn_continuar.pressed.connect(_continuar_jogo)
	btn_recomecar.pressed.connect(_recomecar_jogo)
	btn_menu.pressed.connect(_voltar_menu)
	hud.sair_pressionado.connect(_voltar_menu)
	btn_pause.pressed.connect(_pausar_jogo)
	btn_retomar.pressed.connect(_retomar_jogo)
	btn_menu_pausa.pressed.connect(_voltar_menu)
	
	var qtd = Global.get_qtd_silabas_grade()
	posicoes_comida.resize(qtd)
	textos_comida.resize(qtd)
	for i in range(qtd):
		posicoes_comida[i] = Vector2.ZERO
		textos_comida[i] = ""
	
	var nomes_nivel = ["Fácil", "Médio", "Difícil"]
	label_nivel.text = nomes_nivel[Global.dificuldade]
	
	tela_correcao.hide()
	tela_gameover.hide()
	tela_pausa.hide()
	
	# Iniciar música de fundo aleatória (em loop)
	var caminho_musica = Global.sortear_musica_fundo()
	musica_fundo.stream = load(caminho_musica)
	musica_fundo.finished.connect(func(): musica_fundo.play())
	musica_fundo.play()
	
	nova_rodada()
	_atualizar_vidas_ui()
	queue_redraw()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if jogo_pausado:
			_retomar_jogo()
		elif jogo_ativo:
			_pausar_jogo()

func _process(delta):
	if jogo_pausado:
		return
	
	tempo_animacao += delta
	
	if jogo_ativo:
		if Input.is_action_pressed("ui_up") and direcao != Vector2.DOWN:
			proxima_direcao = Vector2.UP
		elif Input.is_action_pressed("ui_down") and direcao != Vector2.UP:
			proxima_direcao = Vector2.DOWN
		elif Input.is_action_pressed("ui_left") and direcao != Vector2.RIGHT:
			proxima_direcao = Vector2.LEFT
		elif Input.is_action_pressed("ui_right") and direcao != Vector2.LEFT:
			proxima_direcao = Vector2.RIGHT
	
	# Avançar interpolação
	if lerp_progress < 1.0:
		lerp_progress += delta / timer.wait_time
		lerp_progress = min(lerp_progress, 1.0)
	
	if confete_ativo:
		confete_timer -= delta
		if confete_timer <= 0:
			confete_ativo = false
			particulas_confete.clear()
		else:
			for p in particulas_confete:
				p["pos"] += p["vel"] * delta
				p["vel"].x += sin(tempo_animacao * 3) * 20 * delta
				p["rot"] += p["rot_vel"] * delta
	
	queue_redraw()

func nova_rodada():
	palavra_atual = Global.sortear_palavra()
	silaba_atual_index = 0
	_atualizar_ui_palavra()
	_gerar_comidas()

func _atualizar_ui_palavra():
	label_pontos.text = "Pontos: " + str(pontos)
	imagem_palavra.texture = load(palavra_atual["imagem"])
	
	if Global.precisa_completar_palavra():
		# Difícil: mostra cada letra, underscores para as não descobertas
		var palavra_completa = palavra_atual["palavra"]
		var letras_reveladas = 0
		for i in range(silaba_atual_index):
			letras_reveladas += palavra_atual["silabas"][i].length()
		var texto = ""
		for i in range(palavra_completa.length()):
			if i < letras_reveladas:
				texto += palavra_completa[i] + " "
			else:
				texto += "_ "
		label_palavra.text = texto.strip_edges()
	else:
		var resto = ""
		for i in range(1, palavra_atual["silabas"].size()):
			resto += palavra_atual["silabas"][i]
		label_palavra.text = "_ _ " + resto

func _atualizar_vidas_ui():
	var texto = ""
	for i in range(Global.get_vidas_iniciais()):
		if i < vidas:
			texto += "❤️"
		else:
			texto += "🖤"
	label_vidas.text = texto

func _gerar_comidas():
	var qtd = Global.get_qtd_silabas_grade()
	posicoes_comida.resize(qtd)
	textos_comida.resize(qtd)
	
	var posicoes_usadas = corpo_cobra.duplicate()
	for i in range(qtd):
		var pos = _pos_livre(posicoes_usadas)
		posicoes_comida[i] = pos
		posicoes_usadas.append(pos)
	
	var silaba_certa = ""
	if Global.precisa_completar_palavra():
		silaba_certa = palavra_atual["silabas"][silaba_atual_index]
	else:
		silaba_certa = palavra_atual["silabas"][0]
	
	var index_correto = randi() % qtd
	var erradas = palavra_atual["erradas"].duplicate()
	erradas.shuffle()
	
	var idx_e = 0
	for i in range(qtd):
		if i == index_correto:
			textos_comida[i] = silaba_certa
		else:
			textos_comida[i] = erradas[idx_e % erradas.size()]
			idx_e += 1

func _pos_livre(usadas: Array) -> Vector2:
	for _t in range(100):
		var pos = Vector2(randi() % largura_tela, randi() % altura_tela)
		if pos not in usadas:
			return pos
	return Vector2(randi() % largura_tela, randi() % altura_tela)

func _andar_cobra():
	if not jogo_ativo:
		return
	
	# Salvar posições anteriores para interpolação
	posicoes_anteriores = corpo_cobra.duplicate()
	lerp_progress = 0.0
	
	direcao = proxima_direcao
	var nova_cabeca = corpo_cobra[0] + direcao
	
	if Global.pode_atravessar_paredes():
		if nova_cabeca.x >= largura_tela: nova_cabeca.x = 0
		elif nova_cabeca.x < 0: nova_cabeca.x = largura_tela - 1
		if nova_cabeca.y >= altura_tela: nova_cabeca.y = 0
		elif nova_cabeca.y < 0: nova_cabeca.y = altura_tela - 1
	else:
		if nova_cabeca.x >= largura_tela or nova_cabeca.x < 0 or nova_cabeca.y >= altura_tela or nova_cabeca.y < 0:
			_game_over()
			return
	
	if Global.tem_auto_colisao():
		if nova_cabeca in corpo_cobra:
			_game_over()
			return
	
	corpo_cobra.insert(0, nova_cabeca)
	
	var comeu = false
	for i in range(posicoes_comida.size()):
		if nova_cabeca == posicoes_comida[i]:
			comeu = true
			var silaba_certa = ""
			if Global.precisa_completar_palavra():
				silaba_certa = palavra_atual["silabas"][silaba_atual_index]
			else:
				silaba_certa = palavra_atual["silabas"][0]
			
			if textos_comida[i] == silaba_certa:
				_acertou()
			else:
				_errou()
			break
	
	if not comeu:
		corpo_cobra.pop_back()
	
	# Sincronizar posicoes_anteriores com o novo tamanho
	while posicoes_anteriores.size() < corpo_cobra.size():
		posicoes_anteriores.append(corpo_cobra[posicoes_anteriores.size()])
	while posicoes_anteriores.size() > corpo_cobra.size():
		posicoes_anteriores.pop_back()
	
	queue_redraw()

func _acertou():
	Global.palavras_acertadas += 1
	som_acerto.play()
	# A cobra já cresceu 1 (head inserido, tail não removido) — correto para acerto
	
	if Global.precisa_completar_palavra():
		silaba_atual_index += 1
		if silaba_atual_index >= palavra_atual["silabas"].size():
			pontos += 1
			_iniciar_confete()
			nova_rodada()
		else:
			_iniciar_confete()
			_atualizar_ui_palavra()
			_gerar_comidas()
	else:
		pontos += 1
		_iniciar_confete()
		nova_rodada()
	
	label_pontos.text = "Pontos: " + str(pontos)

func _errou():
	Global.palavras_erradas += 1
	som_erro.play()
	vidas -= 1
	_atualizar_vidas_ui()
	
	# Desfazer o crescimento da comida errada (pop 1)
	if corpo_cobra.size() > 2:
		corpo_cobra.pop_back()
	# Penalidade: encolher mais 1 (pop 2)
	if corpo_cobra.size() > 2:
		corpo_cobra.pop_back()
	
	# Sincronizar pontos
	pontos = max(0, corpo_cobra.size() - 2)
	label_pontos.text = "Pontos: " + str(pontos)
	
	# Checar se acabaram as vidas
	if vidas <= 0:
		_game_over()
		return
	
	# Mostrar tela de correção
	timer.stop()
	jogo_ativo = false
	btn_pause.hide()
	
	var silaba_certa = ""
	if Global.precisa_completar_palavra():
		silaba_certa = palavra_atual["silabas"][silaba_atual_index]
	else:
		silaba_certa = palavra_atual["silabas"][0]
	
	texto_correcao.text = "Quase lá! A sílaba certa era:\n" + silaba_certa
	tela_correcao.show()
	
	var painel = $TelaCorrecao/PainelCorrecao
	painel.scale = Vector2(0.5, 0.5)
	painel.modulate.a = 0.0
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(painel, "scale", Vector2(1, 1), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(painel, "modulate:a", 1.0, 0.3)

func _continuar_jogo():
	som_botao.play()
	tela_correcao.hide()
	btn_pause.show()
	jogo_ativo = true
	nova_rodada()
	timer.start()

func _game_over():
	timer.stop()
	jogo_ativo = false
	btn_pause.hide()
	musica_fundo.stop()
	som_gameover.play()
	texto_gameover_stats.text = "Acertos: " + str(Global.palavras_acertadas) + "\nErros: " + str(Global.palavras_erradas) + "\nPontos: " + str(pontos)
	tela_gameover.show()
	var painel = $TelaGameOver/PainelGameOver
	painel.scale = Vector2(0.5, 0.5)
	painel.modulate.a = 0.0
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(painel, "scale", Vector2(1, 1), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(painel, "modulate:a", 1.0, 0.3)

func _recomecar_jogo():
	som_botao.play()
	Global.resetar_estatisticas()
	get_tree().reload_current_scene()

func _pausar_jogo():
	if not jogo_ativo or jogo_pausado:
		return
	som_botao.play()
	jogo_pausado = true
	timer.stop()
	musica_fundo.stream_paused = true
	
	# Atualizar estatísticas na tela de pausa
	texto_stats_pausa.text = "Acertos: " + str(Global.palavras_acertadas) + "\nErros: " + str(Global.palavras_erradas) + "\nPontos: " + str(pontos)
	tela_pausa.show()
	
	# Animação de entrada
	var painel = $TelaPausa/PainelPausa
	painel.scale = Vector2(0.5, 0.5)
	painel.modulate.a = 0.0
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(painel, "scale", Vector2(1, 1), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(painel, "modulate:a", 1.0, 0.3)

func _retomar_jogo():
	if not jogo_pausado:
		return
	som_botao.play()
	jogo_pausado = false
	tela_pausa.hide()
	musica_fundo.stream_paused = false
	timer.start()

func _voltar_menu():
	som_botao.play()
	get_tree().change_scene_to_file("res://menu_principal.tscn")

func _iniciar_confete():
	confete_ativo = true
	confete_timer = 2.5
	particulas_confete.clear()
	for i in range(80):
		particulas_confete.append({
			"pos": Vector2(randf_range(0, 1152), randf_range(-50, -10)),
			"vel": Vector2(randf_range(-60, 60), randf_range(100, 300)),
			"cor": cores_confete[randi() % cores_confete.size()],
			"rot": randf_range(0, TAU),
			"rot_vel": randf_range(-5, 5),
			"tamanho": randf_range(4, 10)
		})

# --- DESENHO ---
func _draw():
	_desenhar_fundo()
	_desenhar_grade()
	_desenhar_comidas()
	_desenhar_cobra()
	if confete_ativo:
		_desenhar_confete()

func _desenhar_fundo():
	for y in range(altura_tela * TAMANHO_CELULA / 4):
		var t = float(y) / (altura_tela * TAMANHO_CELULA / 4)
		var cor = cor_fundo1.lerp(cor_fundo2, t)
		draw_line(Vector2(offset_x, offset_y + y * 4), Vector2(offset_x + largura_tela * TAMANHO_CELULA, offset_y + y * 4), cor, 4.0)

func _desenhar_grade():
	for x in range(largura_tela + 1):
		draw_line(Vector2(offset_x + x * TAMANHO_CELULA, offset_y), Vector2(offset_x + x * TAMANHO_CELULA, offset_y + altura_tela * TAMANHO_CELULA), cor_grade, 1.0)
	for y in range(altura_tela + 1):
		draw_line(Vector2(offset_x, offset_y + y * TAMANHO_CELULA), Vector2(offset_x + largura_tela * TAMANHO_CELULA, offset_y + y * TAMANHO_CELULA), cor_grade, 1.0)
	if not Global.pode_atravessar_paredes():
		draw_rect(Rect2(Vector2(offset_x, offset_y), Vector2(largura_tela * TAMANHO_CELULA, altura_tela * TAMANHO_CELULA)), Color("#F44336"), false, 3.0)

func _desenhar_comidas():
	for i in range(posicoes_comida.size()):
		var pos = posicoes_comida[i]
		var centro = Vector2(offset_x + pos.x * TAMANHO_CELULA + TAMANHO_CELULA / 2.0, offset_y + pos.y * TAMANHO_CELULA + TAMANHO_CELULA / 2.0)
		var hover_offset = sin(tempo_animacao * 2.5 + i * 1.5) * 2.0
		centro.y += hover_offset
		var escala = 1.0 + sin(tempo_animacao * 3.0 + i * 0.8) * 0.08
		var raio = (TAMANHO_CELULA / 2.0 - 2) * escala
		draw_circle(centro + Vector2(2, 2), raio, Color(0, 0, 0, 0.2))
		draw_circle(centro, raio, cor_esfera1)
		draw_circle(centro + Vector2(-3, -3), raio * 0.6, cor_esfera_brilho.lerp(cor_esfera1, 0.5))
		draw_circle(centro + Vector2(-4, -5), raio * 0.2, Color(1, 1, 1, 0.7))
		if i < textos_comida.size() and textos_comida[i] != "":
			_desenhar_texto(textos_comida[i], centro, 14, cor_texto_esfera)

func _desenhar_texto(texto: String, pos: Vector2, tamanho: int, cor: Color):
	var font = ThemeDB.fallback_font
	var text_size = font.get_string_size(texto, HORIZONTAL_ALIGNMENT_CENTER, -1, tamanho)
	draw_string(font, Vector2(pos.x - text_size.x / 2.0, pos.y + text_size.y / 4.0), texto, HORIZONTAL_ALIGNMENT_CENTER, -1, tamanho, cor)

func _pos_visual(index: int) -> Vector2:
	# Retorna posição interpolada entre anterior e atual
	var pos_atual = corpo_cobra[index]
	var pos_ant = posicoes_anteriores[index] if index < posicoes_anteriores.size() else pos_atual
	
	# Se a distância é > 1 (wrap), não interpolar
	var diff = pos_atual - pos_ant
	if abs(diff.x) > 1 or abs(diff.y) > 1:
		pos_ant = pos_atual
	
	var t = lerp_progress * lerp_progress * (3.0 - 2.0 * lerp_progress)  # smoothstep
	var pos_interp = pos_ant.lerp(pos_atual, t)
	
	return Vector2(
		offset_x + pos_interp.x * TAMANHO_CELULA + TAMANHO_CELULA / 2.0,
		offset_y + pos_interp.y * TAMANHO_CELULA + TAMANHO_CELULA / 2.0
	)

func _desenhar_cobra():
	if corpo_cobra.size() == 0:
		return
	for i in range(corpo_cobra.size() - 1, -1, -1):
		var centro = _pos_visual(i)
		if i == 0:
			_desenhar_cabeca(centro)
		elif i == corpo_cobra.size() - 1:
			_desenhar_cauda(centro)
		else:
			_desenhar_segmento(centro, i)

func _desenhar_segmento(centro: Vector2, index: int):
	var t = float(index) / max(corpo_cobra.size() - 1, 1)
	var cor = cor_corpo.lerp(cor_corpo_claro, t)
	var raio = TAMANHO_CELULA / 2.0 - 2
	draw_circle(centro + Vector2(1, 2), raio, Color(0, 0, 0, 0.15))
	draw_circle(centro, raio, cor)
	draw_circle(centro, raio * 0.7, cor.lightened(0.1))
	draw_circle(centro + Vector2(-2, -3), raio * 0.3, Color(1, 1, 1, 0.15))

func _desenhar_cauda(centro: Vector2):
	var raio = TAMANHO_CELULA / 2.0 - 6
	draw_circle(centro + Vector2(1, 2), raio, Color(0, 0, 0, 0.1))
	draw_circle(centro, raio, cor_corpo_claro)

func _desenhar_cabeca(centro: Vector2):
	var raio = TAMANHO_CELULA / 2.0 - 1
	draw_circle(centro + Vector2(1, 2), raio, Color(0, 0, 0, 0.2))
	draw_circle(centro, raio, cor_cabeca)
	draw_circle(centro + Vector2(-3, -4), raio * 0.4, cor_cabeca.lightened(0.2))
	
	var od = 6.0
	var of = 4.0
	var o1 = Vector2.ZERO
	var o2 = Vector2.ZERO
	match direcao:
		Vector2.RIGHT: o1 = Vector2(of, -od); o2 = Vector2(of, od)
		Vector2.LEFT:  o1 = Vector2(-of, -od); o2 = Vector2(-of, od)
		Vector2.UP:    o1 = Vector2(-od, -of); o2 = Vector2(od, -of)
		Vector2.DOWN:  o1 = Vector2(-od, of); o2 = Vector2(od, of)
	
	draw_circle(centro + o1, 5.0, cor_olho)
	draw_circle(centro + o2, 5.0, cor_olho)
	var pd = direcao * 1.5
	draw_circle(centro + o1 + pd, 2.5, cor_pupila)
	draw_circle(centro + o2 + pd, 2.5, cor_pupila)
	
	if lingua_visivel:
		var lb = centro + direcao * raio
		var lp = lb + direcao * 10
		draw_line(lb, lp, cor_lingua, 2.0)
		draw_line(lp, lp + direcao.rotated(0.4) * 5, cor_lingua, 1.5)
		draw_line(lp, lp + direcao.rotated(-0.4) * 5, cor_lingua, 1.5)

func _desenhar_confete():
	for p in particulas_confete:
		var rect = Rect2(-p["tamanho"]/2, -p["tamanho"]/4, p["tamanho"], p["tamanho"]/2)
		draw_set_transform(p["pos"], p["rot"], Vector2.ONE)
		draw_rect(rect, p["cor"])
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
