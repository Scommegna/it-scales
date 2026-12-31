extends TesteTela
## Lista de capítulos, figuras e o diagrama de navegação.

const FASES_PRONTAS := [10, 9]
const FIGURAS := ["circulo", "hexagono", "paralelogramo", "triangulo", "copias", "partes", "losango", "octogono", "estrela"]


func abrir_mapa() -> Mapa:
	var mapa := Mapa.new()
	mapa.set_anchors_preset(Control.PRESET_FULL_RECT)
	arvore.root.add_child(mapa)
	await quadros(3)
	return mapa


func teste_cada_capitulo_tem_a_sua_figura() -> void:
	igual(Capitulos.LISTA.map(func(c: Dictionary) -> String: return c.figura), FIGURAS, "figuras")
	igual(QuadroCapitulos.LUGARES.size(), Capitulos.LISTA.size(), "um lugar por capítulo")


func teste_toda_fase_listada_existe() -> void:
	for c: Dictionary in Capitulos.LISTA:
		for arquivo_fase: String in c.fases:
			conferir(ResourceLoader.exists(arquivo_fase), "arquivo %s" % arquivo_fase)


func teste_figuras_e_nomes_cabem_sem_se_sobrepor() -> void:
	var mapa := await abrir_mapa()
	var q := mapa._quadro
	for i in Capitulos.LISTA.size():
		igual(q.capitulo_em(q.onde(i)), i, "clique na figura")
		igual(q.capitulo_em(q.onde(i) + Vector2(0, QuadroCapitulos.RAIO + 50)), i, "clique no nome")
		conferir(Rect2(Vector2.ZERO, q.size).encloses(q.area(i)),
				"capítulo %d dentro do quadro" % (i + 1))
	mapa.queue_free()


func teste_o_pedido_percorre_o_caminho_ate_o_capitulo() -> void:
	var mapa := await abrir_mapa()
	var q := mapa._quadro
	q.selecionar(3)
	q._process(0.1)
	conferir(q._pedido > 0.0 and q._pedido < 3.0, "o pedido deveria estar no caminho")
	for i in 100:
		q._process(0.1)
	igual(q._pedido, 3.0, "o pedido chega ao capítulo")
	mapa.queue_free()


func teste_setas_nao_passam_das_pontas() -> void:
	var mapa := await abrir_mapa()
	mapa._quadro.selecionar(-1)
	igual(mapa._quadro.selecionado, 0, "antes do primeiro")
	mapa._quadro.selecionar(99)
	igual(mapa._quadro.selecionado, 8, "depois do último")
	mapa.queue_free()


func teste_clique_duplo_abre_a_fase_do_capitulo_pronto() -> void:
	var mapa := await abrir_mapa()
	var abertas: Array[String] = []
	mapa.abriu_fase.connect(func(aberta: String) -> void: abertas.append(aberta))
	for i in [2, 0]:
		var pos: Vector2 = mapa._quadro.get_global_transform() * mapa._quadro.onde(i)
		arvore.root.push_input(Eventos.clique(pos, true, MOUSE_BUTTON_LEFT, true), true)
		await botao(pos, false)
	igual(abertas, ["res://scripts/fases/fase_1_1.gd"] as Array[String], "fases abertas")
	mapa.queue_free()


func teste_numero_e_fase_seguinte() -> void:
	igual(Capitulos.numero(FINAL), "1.10", "número da fase final")
	igual(Capitulos.proxima("res://scripts/fases/fase_1_1.gd"), "res://scripts/fases/fase_1_2.gd", "depois da primeira")
	igual(Capitulos.proxima(FINAL), "", "depois da última")


func teste_fases_cabem_na_ficha_do_capitulo() -> void:
	for idioma: Dictionary in Idiomas.LISTA:
		Idiomas.escolher(idioma.codigo)
		var mapa := await abrir_mapa()
		var area := arvore.root.get_visible_rect().grow(-Estilo.MARGEM)
		for i in FASES_PRONTAS.size():
			mapa._quadro.selecionar(i)
			await quadros()
			igual(mapa._fases.size(), FASES_PRONTAS[i], "fases do capítulo %d" % (i + 1))
			for b in mapa._fases + [mapa._voltar]:
				conferir(area.encloses(b.get_global_rect()), "%s: “%s” dentro da tela" % [idioma.codigo, b.text])
		mapa.queue_free()
