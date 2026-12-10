class_name CharacterDB
extends RefCounted
## Elenco original. "face": posicao da face na cabeca; "head_y": altura da cabeca.

const ABILITIES = {
	"abraco": {"name": "Abraço de Casca", "desc": "Recupera 1 de Seiva. Uma vez por partida.", "per": "match"},
	"descarte": {"name": "Descarte Real", "desc": "Descarta a próxima semente. Uma vez por carga.", "per": "reload"},
	"instinto": {"name": "Instinto", "desc": "Revela a próxima semente. Uma vez por carga.", "per": "reload"},
	"embaralhar": {"name": "Baralho Sujo", "desc": "Embaralha o cálice, apagando o que se sabe. Uma vez por carga.", "per": "reload"},
	"veu": {"name": "Véu de Breu", "desc": "Anula a próxima semente podre que te atingir. Uma vez por partida.", "per": "match"},
	"sorte": {"name": "Sorte Ardida", "desc": "Troca a próxima semente por uma nova ao acaso. Uma vez por carga.", "per": "reload"},
}

const CHARS = {
	"ameixa": {
		"name": "Ameixa Tardia", "fruit": "Ameixa", "species": "ameixa", "tag": "A Procurada",
		"personality": "Determinada e teimosa",
		"bio": "Cruzou o Pomar Esquecido atrás da irmã mais nova, vendida numa Safra clandestina. Fala pouco, observa muito.",
		"color": Color("5b2a6e"), "shirt": Color("c9c0a8"), "pitch": 1.2, "ability": "instinto",
		"ai": {"risk": 0.5, "aggression": 0.5, "item_use": 0.6, "chaos": 0.0, "adapt": 0.0, "pass_bias": 0.0},
		"face": Vector3(0, 0.02, 0.40), "eye_sep": 0.16, "head_y": 1.62,
		"lines": {
			"hurt": ["Argh...", "Ainda estou aqui.", "Não vou cair."],
			"win": ["Próximo.", "Eu disse que voltava."],
			"lose": ["Ameixinha... desculpa."],
			"smug": ["Sua vez."], "scared": ["Calma. Respira."], "pass": ["Passo."], "item": ["Vamos ver."], "intro": ["Onde ela está?"],
		},
	},
	"gil": {
		"name": "Melão Gil", "fruit": "Melão", "species": "melao", "tag": "O Anfitrião Amigável",
		"personality": "Amigável, caloroso... demais",
		"bio": "Garçom e mestre de cerimônias do Cesto Rachado. Sorri sempre, mesmo quando perde seiva. Sabe bem mais do que conta.",
		"color": Color("8fb85a"), "shirt": Color("e8d9b0"), "pitch": 0.7, "ability": "abraco",
		"ai": {"risk": 0.45, "aggression": 0.35, "item_use": 0.5, "chaos": 0.05, "adapt": 0.0, "pass_bias": 0.1},
		"face": Vector3(0, 0.02, 0.62), "eye_sep": 0.2, "head_y": 1.75,
		"lines": {
			"hurt": ["Ai, ai! Faz parte!", "Hehe... doeu de verdade.", "Eu avisei que era justo."],
			"win": ["Sem rancor, amigo!", "Foi uma ótima rodada!"],
			"lose": ["Parabéns... sinceramente.", "Cuidado onde pisa agora."],
			"smug": ["Que tensão, hein?"], "scared": ["Hm. Isso não estava no cardápio."], "pass": ["Um tempinho para pensar."], "item": ["Um mimo da casa."], "intro": ["Sente-se, sente-se! Regra é regra."],
		},
	},
	"mirtila": {
		"name": "Mirtila", "fruit": "Uva", "species": "uva", "tag": "A Trêmula",
		"personality": "Medrosa e desconfiada",
		"bio": "Cacho de uvas que perdeu o irmão na Prensa. Joga com pavor e age só quando tem certeza.",
		"color": Color("4a2a6a"), "shirt": Color("a8b0c0"), "pitch": 1.5, "ability": "instinto",
		"ai": {"risk": 0.15, "aggression": 0.2, "item_use": 0.9, "chaos": 0.05, "adapt": 0.2, "pass_bias": 0.35},
		"face": Vector3(0, 0.0, 0.50), "eye_sep": 0.17, "head_y": 1.72,
		"lines": {
			"hurt": ["Aaai! Não, não, não!", "Dói, dói, dói!", "Eu sabia, eu sabia..."],
			"win": ["Eu... ganhei? Perdão!", "Ufa."],
			"lose": ["Pelo menos acabou...", "Diga a ele que eu tentei."],
			"smug": ["Hehe... talvez."], "scared": ["E se for podre?!", "Eu não consigo olhar."], "pass": ["Não, não, passo!"], "item": ["Só por precaução."], "intro": ["V-você vai mesmo jogar comigo?"],
		},
	},
	"tiberio": {
		"name": "Tibério III", "fruit": "Pera", "species": "pera", "tag": "O Nobre Decadente",
		"personality": "Arrogante e provocador",
		"bio": "Pera de cartola e dívidas. Acredita que o destino o deve algo e aposta alto para cobrar.",
		"color": Color("c9b84a"), "shirt": Color("f1e6c8"), "pitch": 0.85, "ability": "descarte",
		"ai": {"risk": 0.9, "aggression": 0.85, "item_use": 0.35, "chaos": 0.08, "adapt": 0.0, "pass_bias": -0.4},
		"face": Vector3(0, -0.15, 0.50), "eye_sep": 0.18, "head_y": 1.7,
		"lines": {
			"hurt": ["Insolente!", "Um mero arranhão.", "Isso vai sair no seu cachê!"],
			"win": ["Previsível. Lixo de safra.", "Ajoelhe-se, plebeu."],
			"lose": ["Impossível! Eu sou nobre!", "Isso é... trapaça."],
			"smug": ["Tremendo, querida?", "Eu nasci para isso."], "scared": ["...Hm. Interessante."], "pass": ["Passar é para os fracos. Hoje, faço uma exceção."], "item": ["Dinheiro vence."], "intro": ["Uma ameixa? Que rústico."],
		},
	},
	"cravo": {
		"name": "Cravo", "fruit": "Abacaxi", "species": "abacaxi", "tag": "O Manipulador",
		"personality": "Charmoso, mente com o olhar",
		"bio": "Coroa de espinhos, voz de veludo. Vende segredos e compra lealdades — a preço de seiva.",
		"color": Color("d9a21b"), "shirt": Color("2d2a33"), "pitch": 1.0, "ability": "embaralhar",
		"ai": {"risk": 0.6, "aggression": 0.6, "item_use": 0.7, "chaos": 0.05, "adapt": 0.6, "pass_bias": 0.0},
		"face": Vector3(0, 0.0, 0.48), "eye_sep": 0.17, "head_y": 1.8,
		"lines": {
			"hurt": ["Que dramático da sua parte.", "Anotado. Pagará caro.", "Hm. Bem jogado."],
			"win": ["Eu avisei: tudo tem um preço.", "Obrigado pela seiva."],
			"lose": ["Uma dívida, então.", "Você me deve uma resposta agora."],
			"smug": ["Sei o que está na sua cabeça.", "Confie em mim."], "scared": ["...", "Não esperava por isso."], "pass": ["Gentileza minha."], "item": ["Presente. Nada é de graça."], "intro": ["Sente. Vamos conversar... e jogar."],
		},
	},
	"breu": {
		"name": "Dona Breu", "fruit": "Jabuticaba", "species": "jabuticaba", "tag": "A Vidente",
		"personality": "Misteriosa e adaptativa",
		"bio": "Pequena, escura, encapuzada. Observa como você joga e aprende a jogar contra você.",
		"color": Color("1d1024"), "shirt": Color("3b2f4d"), "pitch": 0.6, "ability": "veu",
		"ai": {"risk": 0.5, "aggression": 0.5, "item_use": 0.6, "chaos": 0.0, "adapt": 1.0, "pass_bias": 0.05},
		"face": Vector3(0, 0.0, 0.34), "eye_sep": 0.13, "head_y": 1.6,
		"lines": {
			"hurt": ["Eu vi isso... e ainda dói.", "Interessante.", "O Pomar lembra."],
			"win": ["Estava escrito.", "Durma, pequena."],
			"lose": ["Então a semente escolheu você.", "Vá. Antes que ele acorde."],
			"smug": ["Você repete padrões."], "scared": ["Isso eu não vi."], "pass": ["Eu espero."], "item": ["O Pomar provê."], "intro": ["Eu já te vi perder. Duas vezes."],
		},
	},
	"pimenta": {
		"name": "Pimenta Zé", "fruit": "Pimenta", "species": "pimenta", "tag": "O Imprevisível",
		"personality": "Caótico e explosivo",
		"bio": "Dá risada antes de cada semente. Joga como quem tem pressa de acabar logo — ou de recomeçar.",
		"color": Color("c1272d"), "shirt": Color("e3b93b"), "pitch": 1.35, "ability": "sorte",
		"ai": {"risk": 0.7, "aggression": 0.6, "item_use": 0.5, "chaos": 0.3, "adapt": 0.0, "pass_bias": 0.0},
		"face": Vector3(0, 0.25, 0.28), "eye_sep": 0.14, "head_y": 1.78,
		"lines": {
			"hurt": ["HAHAHA! Quente!", "Mais! Mais!", "Isso queima, adoro!"],
			"win": ["Ops! Era brincadeira! Era?", "BUM!"],
			"lose": ["Tá, tá, justo!", "De novo? De novo!"],
			"smug": ["Dado ou moeda?", "Hihi."], "scared": ["Ih."], "pass": ["Nah!"], "item": ["Surpresa!"], "intro": ["Ei, ameixinha! Quer ver um truque?"],
		},
	},
	"caroco": {
		"name": "Sr. Caroço", "fruit": "Semente-Mãe", "species": "caroco", "tag": "O Anfitrião",
		"personality": "Calmo, antigo, faminto",
		"bio": "A primeira semente do Pomar. Ninguém sabe há quanto tempo senta à cabeceira do Cesto, colhendo seiva.",
		"color": Color("4a2f1c"), "shirt": Color("1a1a22"), "pitch": 0.5, "ability": "veu",
		"ai": {"risk": 0.6, "aggression": 0.7, "item_use": 0.8, "chaos": 0.02, "adapt": 0.9, "pass_bias": 0.0},
		"face": Vector3(0, 0.15, 0.55), "eye_sep": 0.19, "head_y": 1.85,
		"lines": {
			"hurt": ["Pequena... raiz.", "Eu senti isso.", "Há quanto tempo não sangrava."],
			"win": ["A Árvore agradece.", "Mais uma semente para a terra."],
			"lose": ["Então a safra... acabou.", "Que silêncio."],
			"smug": ["Eu vi nascer cada pomar."], "scared": ["Impossível."], "pass": ["Tenho todo o tempo."], "item": ["A terra provê."], "intro": ["Ameixa Tardia. Sente. Você é a última."],
		},
	},
}

static func line(id: String, kind: String) -> String:
	var arr: Array = CHARS[id].lines.get(kind, [])
	if arr.is_empty():
		return ""
	return arr[randi() % arr.size()]
