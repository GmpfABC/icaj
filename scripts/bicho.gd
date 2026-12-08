extends CharacterBody2D

@export var sprite : AnimatedSprite2D

func mover(forca, velocidade_maxima, delta):
	velocity = (velocity + forca * delta).limit_length(velocidade_maxima)
	move_and_slide()
	animar()

func animar():
	if abs(velocity.x) > 2:
		sprite.flip_h = velocity.x < 0
	sprite.play("andando" if velocity.length() > 2 else "parado")

func mudar_cor(cor):
	sprite.modulate = cor

func _on_mordida_body_entered(body):
	if body.is_in_group("Personagem"):
		SignalBus.personagem_pego.emit()
