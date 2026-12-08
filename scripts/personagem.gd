extends CharacterBody2D

@export var sprite : AnimatedSprite2D
@export var velocidade_andando = 40.0
@export var velocidade_correndo = 80.0
@export var raio_maximo_barulho = 110.0
@export var intervalo_barulho = 0.2
@export var stamina_maxima = 100.0
@export var gasto_correndo = 40.0
@export var recuperacao = 20.0
@export var minimo_para_voltar = 30.0

var raio_barulho = 0.0
var tempo_barulho = 0.0
var stamina = 0.0
var cansado = false

func _ready():
	stamina = stamina_maxima

func _physics_process(delta):
	var direcao = Input.get_vector("left", "right", "up", "down")
	var correndo = Input.is_action_pressed("run") and direcao != Vector2.ZERO and not cansado
	velocity = direcao * (velocidade_correndo if correndo else velocidade_andando)
	move_and_slide()
	atualizar_stamina(correndo, delta)
	fazer_barulho(delta)
	animar()

func atualizar_stamina(correndo, delta):
	stamina = nova_stamina(stamina, correndo, delta, gasto_correndo, recuperacao, stamina_maxima)
	if stamina == 0:
		cansado = true
	elif cansado and stamina >= minimo_para_voltar:
		cansado = false

func fazer_barulho(delta):
	raio_barulho = raio_do_barulho(get_real_velocity().length(), velocidade_andando, velocidade_correndo, raio_maximo_barulho)
	tempo_barulho = max(tempo_barulho - delta, 0.0)
	if raio_barulho > 0 and tempo_barulho == 0:
		tempo_barulho = intervalo_barulho
		SignalBus.barulho.emit(global_position, raio_barulho)

func animar():
	if abs(velocity.x) > 2:
		sprite.flip_h = velocity.x < 0
	sprite.speed_scale = velocity.length() / velocidade_andando
	sprite.play("andando" if velocity.length() > 2 else "parado")

func nova_stamina(atual, correndo, delta, gasto, recupera, maximo):
	if correndo:
		return max(atual - gasto * delta, 0.0)
	return min(atual + recupera * delta, maximo)

func raio_do_barulho(velocidade, devagar, rapido, raio_maximo):
	if velocidade <= devagar + 1.0:
		return 0.0
	return clamp((velocidade - devagar) / (rapido - devagar), 0.0, 1.0) * raio_maximo
