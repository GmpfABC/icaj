extends CanvasLayer

@onready var status = $Status
@onready var tempo = $Tempo
@onready var mensagem = $Mensagem
@onready var stamina = $Stamina

func mostrar_status(texto):
	status.text = texto

func mostrar_tempo(texto, acabando):
	tempo.text = texto
	tempo.modulate = Color(1, 0.3, 0.3) if acabando else Color.WHITE

func mostrar_stamina(valor, maximo, cansado):
	stamina.max_value = maximo
	stamina.value = valor
	stamina.modulate = Color(1, 0.3, 0.3) if cansado else Color(0.4, 0.8, 1)

func mostrar_mensagem(texto):
	mensagem.text = texto
	mensagem.visible = true
