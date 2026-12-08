extends RefCounted

static func separacao(posicao, vizinhos, raio):
	var empurrao = Vector2.ZERO
	for outro in vizinhos:
		var diferenca = posicao - outro
		var distancia = diferenca.length()
		if distancia > 0 and distancia < raio:
			empurrao += diferenca / distancia * (1.0 - distancia / raio)
	return empurrao

static func alinhamento(velocidades_vizinhos):
	if velocidades_vizinhos.is_empty():
		return Vector2.ZERO
	var soma = Vector2.ZERO
	for v in velocidades_vizinhos:
		soma += v
	return soma / velocidades_vizinhos.size()

static func coesao(posicao, vizinhos):
	if vizinhos.is_empty():
		return Vector2.ZERO
	var centro = Vector2.ZERO
	for outro in vizinhos:
		centro += outro
	return centro / vizinhos.size() - posicao

static func direcionar(velocidade, direcao, velocidade_maxima, forca_maxima):
	if direcao.is_zero_approx():
		return Vector2.ZERO
	return (direcao.normalized() * velocidade_maxima - velocidade).limit_length(forca_maxima)

static func chegar(posicao, velocidade, alvo, velocidade_maxima, raio_freio, forca_maxima):
	var ate_alvo = alvo - posicao
	var distancia = ate_alvo.length()
	if distancia < 0.001:
		return (-velocidade).limit_length(forca_maxima)
	var vel = velocidade_maxima * min(distancia / raio_freio, 1.0)
	return (ate_alvo / distancia * vel - velocidade).limit_length(forca_maxima)
