extends Node2D

const CENA_HORDA = preload("res://cenas/horda.tscn")

@export var quantidade_hordas = 25
@export var tempo_para_vencer = 60.0
@export var area = Rect2(20, 20, 440, 230)
@export var personagem : CharacterBody2D
@export var hordas : Node2D
@export var hud : CanvasLayer

var tempo = 0.0
var acabou = false

func _ready():
	for i in quantidade_hordas:
		soltar_horda()
	SignalBus.personagem_pego.connect(fim_de_jogo.bind("A HORDA TE PEGOU!"))

func _process(delta):
	if acabou:
		return
	tempo += delta
	var restante = max(tempo_para_vencer - tempo, 0.0)
	hud.mostrar_tempo("%d" % ceil(restante), restante <= 10)
	hud.mostrar_stamina(personagem.stamina, personagem.stamina_maxima, personagem.cansado)

	if restante == 0:
		fim_de_jogo("VOCÊ SOBREVIVEU!")

func soltar_horda():
	var horda = CENA_HORDA.instantiate()
	horda.personagem = personagem
	horda.area = area
	horda.posicao_inicial = ponto_longe_do_personagem()
	hordas.add_child(horda)

func ponto_longe_do_personagem():
	while true:
		var ponto = Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		if ponto.distance_to(personagem.position) > 150:
			return ponto

func fim_de_jogo(texto):
	if acabou:
		return
	acabou = true
	hud.mostrar_mensagem(texto + "\nR para jogar de novo")
	get_tree().paused = true
