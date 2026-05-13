extends Node

# --- Estado Global do Jogo ---
var dificuldade: int = 0  # 0=Fácil, 1=Médio, 2=Difícil
var som_mutado: bool = false
var volume_musica: float = 0.8

# Estatísticas da partida
var palavras_acertadas: int = 0
var palavras_erradas: int = 0

# Velocidade por nível (wait_time do timer em segundos)
var velocidades = [0.5, 0.4, 0.3]

# Vidas por nível
var vidas_por_nivel = [5, 4, 3]

# Anti-repetição: histórico de índices usados recentemente por banco
var historico_palavras = []
const MAX_HISTORICO = 3

# Músicas de fundo (sorteada ao iniciar o jogo)
var musicas_fundo = [
	"res://audio/fundo1.ogg",
	"res://audio/fundo2.ogg",
	"res://audio/fundo3.ogg"
]
var musica_atual_path: String = ""

# --- Banco de Palavras ---
# Fácil: 2 sílabas, foco em "A"
var banco_facil = [
	{"palavra": "GATO", "silabas": ["GA", "TO"], "erradas": ["BA", "CA", "MA", "PA", "DA", "FA"], "imagem": "res://imagens/gato.png"},
	{"palavra": "BALA", "silabas": ["BA", "LA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/bala.png"},
	{"palavra": "VACA", "silabas": ["VA", "CA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/vaca.png"},
	{"palavra": "PATO", "silabas": ["PA", "TO"], "erradas": ["BA", "CA", "GA", "DA", "FA", "MA"], "imagem": "res://imagens/pato.png"},
	{"palavra": "MALA", "silabas": ["MA", "LA"], "erradas": ["BA", "GA", "DA", "FA", "VA", "CA"], "imagem": "res://imagens/mala.png"},
	{"palavra": "FADA", "silabas": ["FA", "DA"], "erradas": ["BA", "GA", "CA", "MA", "PA", "VA"], "imagem": "res://imagens/fada.png"},
	{"palavra": "CASA", "silabas": ["CA", "SA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/casa.png"},
	{"palavra": "DADO", "silabas": ["DA", "DO"], "erradas": ["BA", "GA", "CA", "FA", "MA", "PA"], "imagem": "res://imagens/dado.png"},
	{"palavra": "JACA", "silabas": ["JA", "CA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/jaca.png"},
	{"palavra": "MAPA", "silabas": ["MA", "PA"], "erradas": ["BA", "GA", "DA", "FA", "CA", "VA"], "imagem": "res://imagens/mapa.png"},
	{"palavra": "CAPA", "silabas": ["CA", "PA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "VA"], "imagem": "res://imagens/capa.png"},
	{"palavra": "LATA", "silabas": ["LA", "TA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "CA"], "imagem": "res://imagens/lata.png"},
	{"palavra": "CAMA", "silabas": ["CA", "MA"], "erradas": ["BA", "GA", "DA", "FA", "PA", "VA"], "imagem": "res://imagens/cama.png"},
	{"palavra": "CANA", "silabas": ["CA", "NA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/cana.png"},
	{"palavra": "LAMA", "silabas": ["LA", "MA"], "erradas": ["BA", "GA", "DA", "FA", "CA", "PA"], "imagem": "res://imagens/lama.png"},
]

# Médio: 2–3 sílabas
var banco_medio = [
	{"palavra": "MACACO", "silabas": ["MA", "CA", "CO"], "erradas": ["BA", "LA", "JA", "TA", "DA", "FA"], "imagem": "res://imagens/macaco.png"},
	{"palavra": "BARATA", "silabas": ["BA", "RA", "TA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/barata.png"},
	{"palavra": "BANANA", "silabas": ["BA", "NA", "NA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/banana.png"},
	{"palavra": "CAVALO", "silabas": ["CA", "VA", "LO"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/cavalo.png"},
	{"palavra": "SALADA", "silabas": ["SA", "LA", "DA"], "erradas": ["BA", "GA", "CA", "FA", "MA", "PA"], "imagem": "res://imagens/salada.png"},
	{"palavra": "GALINHA", "silabas": ["GA", "LI", "NHA"], "erradas": ["BA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/galinha.png"},
	{"palavra": "BATATA", "silabas": ["BA", "TA", "TA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/batata.png"},
	{"palavra": "CABANA", "silabas": ["CA", "BA", "NA"], "erradas": ["GA", "DA", "FA", "VA", "MA", "PA"], "imagem": "res://imagens/cabana.png"},

	{"palavra": "ARARA", "silabas": ["A", "RA", "RA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "CA"], "imagem": "res://imagens/arara.png"},
	{"palavra": "GATO", "silabas": ["GA", "TO"], "erradas": ["BA", "CA", "MA", "PA", "DA", "FA"], "imagem": "res://imagens/gato.png"},
	{"palavra": "BALA", "silabas": ["BA", "LA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/bala.png"},
	{"palavra": "VACA", "silabas": ["VA", "CA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/vaca.png"},
	{"palavra": "CASA", "silabas": ["CA", "SA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/casa.png"},
]

# Difícil: palavra inteira em ordem
var banco_dificil = [
	{"palavra": "MACACO", "silabas": ["MA", "CA", "CO"], "erradas": ["BA", "LA", "JA", "TA", "DA", "FA"], "imagem": "res://imagens/macaco.png"},
	{"palavra": "BARATA", "silabas": ["BA", "RA", "TA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/barata.png"},
	{"palavra": "BANANA", "silabas": ["BA", "NA", "NA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/banana.png"},
	{"palavra": "CAVALO", "silabas": ["CA", "VA", "LO"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/cavalo.png"},
	{"palavra": "SALADA", "silabas": ["SA", "LA", "DA"], "erradas": ["BA", "GA", "CA", "FA", "MA", "PA"], "imagem": "res://imagens/salada.png"},
	{"palavra": "GALINHA", "silabas": ["GA", "LI", "NHA"], "erradas": ["BA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/galinha.png"},
	{"palavra": "BATATA", "silabas": ["BA", "TA", "TA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/batata.png"},
	{"palavra": "CABANA", "silabas": ["CA", "BA", "NA"], "erradas": ["GA", "DA", "FA", "VA", "MA", "PA"], "imagem": "res://imagens/cabana.png"},

	{"palavra": "ARARA", "silabas": ["A", "RA", "RA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "CA"], "imagem": "res://imagens/arara.png"},
	{"palavra": "GATO", "silabas": ["GA", "TO"], "erradas": ["BA", "CA", "MA", "PA", "DA", "FA"], "imagem": "res://imagens/gato.png"},
	{"palavra": "BALA", "silabas": ["BA", "LA"], "erradas": ["GA", "DA", "FA", "VA", "CA", "MA"], "imagem": "res://imagens/bala.png"},
	{"palavra": "VACA", "silabas": ["VA", "CA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/vaca.png"},
	{"palavra": "CASA", "silabas": ["CA", "SA"], "erradas": ["BA", "GA", "DA", "FA", "MA", "PA"], "imagem": "res://imagens/casa.png"},
]

func get_banco_atual() -> Array:
	match dificuldade:
		0: return banco_facil
		1: return banco_medio
		2: return banco_dificil
		_: return banco_facil

func get_velocidade_atual() -> float:
	return velocidades[dificuldade]

func get_vidas_iniciais() -> int:
	return vidas_por_nivel[dificuldade]

func get_qtd_silabas_grade() -> int:
	if dificuldade == 0:
		return 3
	else:
		return 4

func pode_atravessar_paredes() -> bool:
	return dificuldade < 2

func tem_auto_colisao() -> bool:
	return dificuldade > 0

func precisa_completar_palavra() -> bool:
	return dificuldade == 2

func sortear_palavra() -> Dictionary:
	var banco = get_banco_atual()
	# Filtrar palavras que não estão no histórico recente
	var disponiveis = []
	for i in range(banco.size()):
		if i not in historico_palavras:
			disponiveis.append(i)
	# Se todas foram usadas recentemente, limpar histórico
	if disponiveis.is_empty():
		historico_palavras.clear()
		for i in range(banco.size()):
			disponiveis.append(i)
	# Sortear
	var idx = disponiveis[randi() % disponiveis.size()]
	historico_palavras.append(idx)
	if historico_palavras.size() > MAX_HISTORICO:
		historico_palavras.pop_front()
	return banco[idx]

func resetar_estatisticas():
	palavras_acertadas = 0
	palavras_erradas = 0
	historico_palavras.clear()

func sortear_musica_fundo() -> String:
	var idx = randi() % musicas_fundo.size()
	musica_atual_path = musicas_fundo[idx]
	return musica_atual_path

func aplicar_volume():
	if som_mutado:
		AudioServer.set_bus_mute(0, true)
	else:
		AudioServer.set_bus_mute(0, false)
		AudioServer.set_bus_volume_db(0, linear_to_db(volume_musica))
