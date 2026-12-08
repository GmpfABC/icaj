extends Node2D

enum Estado { VAGANDO, INVESTIGANDO, PERSEGUINDO }

const NOMES = { Estado.VAGANDO: "vagando", Estado.INVESTIGANDO: "investigando", Estado.PERSEGUINDO: "perseguindo" }
const CORES = {
	Estado.VAGANDO: Color(0.45, 0.85, 0.45),
	Estado.INVESTIGANDO: Color(1.0, 0.8, 0.2),
	Estado.PERSEGUINDO: Color(1.0, 0.3, 0.3),
}

const Flocking = preload("res://scripts/flocking.gd")
const CENA_BICHO = preload("res://cenas/bicho.tscn")

@export_group("Velocidades")
@export var velocidade_vagando = 20.0
@export var velocidade_investigando = 40.0
@export var velocidade_perseguindo = 70.0
@export_group("Percepção")
@export var alcance_visao = 50.0
@export var tempo_procurando = 2.0
@export var tempo_ate_desistir = 2.0
@export_group("Flocking")
@export var quantidade_bichos = 10
@export var raio_vizinhanca = 18.0
@export var raio_separacao = 7.0
@export var peso_separacao = 2.2
@export var peso_alinhamento = 0.7
@export var peso_coesao = 0.9
@export var peso_alvo = 1.2
@export var forca_maxima = 90.0

var personagem
var area = Rect2()
var posicao_inicial = Vector2.ZERO

var estado = Estado.VAGANDO
var alvo = Vector2.ZERO
var velocidade = 0.0
var ultima_pista = Vector2.ZERO
var cronometro = 0.0
var bichos = []

func _ready():
	for i in quantidade_bichos:
		var bicho = CENA_BICHO.instantiate()
		bicho.position = posicao_inicial + Vector2.from_angle(randf() * TAU) * randf_range(0, 10)
		add_child(bicho)
		bichos.append(bicho)
	SignalBus.barulho.connect(ouvir_barulho)
	mudar_estado(Estado.VAGANDO)

func _physics_process(delta):
	atualizar_estado(delta)
	mover_bichos(delta)
	queue_redraw()

func mudar_estado(novo):
	estado = novo
	match estado:
		Estado.VAGANDO:
			velocidade = velocidade_vagando
			alvo = ponto_aleatorio()
		Estado.INVESTIGANDO:
			velocidade = velocidade_investigando
			alvo = ultima_pista
			cronometro = tempo_procurando
		Estado.PERSEGUINDO:
			velocidade = velocidade_perseguindo
			alvo = ultima_pista
			cronometro = tempo_ate_desistir
	for bicho in bichos:
		bicho.mudar_cor(CORES[estado])

func atualizar_estado(delta):
	var viu = pode_ver_personagem()
	if viu:
		ultima_pista = posicao_personagem()

	match estado:
		Estado.VAGANDO:
			if viu:
				mudar_estado(Estado.PERSEGUINDO)
			elif chegou():
				alvo = ponto_aleatorio()

		Estado.INVESTIGANDO:
			if viu:
				mudar_estado(Estado.PERSEGUINDO)
			elif chegou():
				cronometro -= delta
				if cronometro <= 0:
					mudar_estado(Estado.VAGANDO)

		Estado.PERSEGUINDO:
			alvo = ultima_pista
			if viu:
				cronometro = tempo_ate_desistir
			else:
				cronometro -= delta
			if cronometro <= 0:
				mudar_estado(Estado.INVESTIGANDO)

func ouvir_barulho(origem, raio):
	if centro().distance_to(origem) > raio:
		return
	ultima_pista = origem
	match estado:
		Estado.VAGANDO:
			mudar_estado(Estado.INVESTIGANDO)
		Estado.INVESTIGANDO:
			mudar_estado(Estado.PERSEGUINDO)
		Estado.PERSEGUINDO:
			cronometro = tempo_ate_desistir

func pode_ver_personagem():
	return centro().distance_to(posicao_personagem()) <= alcance_visao

func posicao_personagem():
	return personagem.global_position

func chegou():
	return centro().distance_to(alvo) < 12

func ponto_aleatorio():
	return Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))

func centro():
	if bichos.is_empty():
		return posicao_inicial
	var soma = Vector2.ZERO
	for bicho in bichos:
		soma += bicho.global_position
	return soma / bichos.size()

func mover_bichos(delta):
	var vel_maxima = velocidade * 1.2
	for bicho in bichos:
		var vizinhos = []
		var velocidades = []
		for outro in bichos:
			if outro != bicho and bicho.position.distance_to(outro.position) <= raio_vizinhanca:
				vizinhos.append(outro.position)
				velocidades.append(outro.velocity)
		var pos = bicho.position
		var vel = bicho.velocity
		var forca = Vector2.ZERO
		forca += Flocking.direcionar(vel, Flocking.separacao(pos, vizinhos, raio_separacao), vel_maxima, forca_maxima) * peso_separacao
		forca += Flocking.direcionar(vel, Flocking.alinhamento(velocidades), vel_maxima, forca_maxima) * peso_alinhamento
		forca += Flocking.direcionar(vel, Flocking.coesao(pos, vizinhos), vel_maxima, forca_maxima) * peso_coesao
		forca += Flocking.chegar(pos, vel, alvo, vel_maxima, 10.0, forca_maxima) * peso_alvo
		bicho.mover(forca, vel_maxima, delta)

func _draw():
	if not Global.debug:
		return
	var cor = CORES[estado]
	draw_line(centro(), alvo, Color(cor, 0.5), 1.0)
	draw_circle(alvo, 2.0, cor)
	draw_arc(centro(), alcance_visao, 0, TAU, 32, Color(cor, 0.25), 1.0)
	draw_string(ThemeDB.fallback_font, centro() + Vector2(-16, -8), NOMES[estado], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, cor)
