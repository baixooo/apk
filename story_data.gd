class_name StoryData
extends RefCounted
## Historia: Pomar Esquecido, taverna "Cesto Rachado".

const CHAPTERS = [
	{
		"title": "Capítulo 1 — O Cesto Rachado", "opp": "gil", "diff": 0, "hints": true,
		"cfg": {"hp": 3, "seeds": 6, "items": 1, "modifiers": false},
		"intro": [
			["", "O Pomar Esquecido. Sob raízes secas, uma taverna acende uma única lâmpada verde."],
			["ameixa", "Ameixinha esteve aqui. O recibo da Safra tem este endereço."],
			["gil", "Uma ameixa! Bem-vinda ao Cesto Rachado. Aqui tudo é justo, e tudo é regra."],
			["gil", "Cada carga leva sementes sãs e sementes podres. Você morde, oferece, ou passa. A Seiva é sua vida."],
			["gil", "Se quiser perguntar por alguém, primeiro vença. Esta casa só conversa com sobreviventes."],
		],
		"win": [["gil", "Hehe... sem rancor! A porta dos fundos dá para o salão do Cravo, mas é a Mirtila quem guarda a chave."]],
		"lose": [["gil", "Quase! Descanse, a mesa não vai a lugar nenhum."]],
		"clues": ["recibo", "quadro_regras"],
	},
	{
		"title": "Capítulo 2 — O Cacho que Treme", "opp": "mirtila", "diff": 0,
		"cfg": {"hp": 3, "seeds": 6, "items": 2, "modifiers": true},
		"intro": [
			["mirtila", "Não olhe pra mim assim! Eu não sou como o Gil, eu não sorrio no fim."],
			["ameixa", "Só quero a chave. E saber para onde levam quem perde."],
			["mirtila", "Para baixo. Para a Prensa. Meu irmão desceu... e o barulho subiu a noite inteira."],
		],
		"win": [["mirtila", "Pegue. A chave abre o corredor. Por favor, não conte que fui eu."]],
		"lose": [["mirtila", "Perdão, perdão! Tente de novo, por favor!"]],
		"clues": ["diario_uva", "cesto_vazio"],
	},
	{
		"title": "Capítulo 3 — A Cartola e a Dívida", "opp": "tiberio", "diff": 1,
		"cfg": {"hp": 3, "seeds": 7, "items": 2, "modifiers": true},
		"intro": [
			["tiberio", "A rústica quer atravessar meu salão? Aposte a Seiva, ou volte pro mato."],
			["ameixa", "Você é o sétimo da fila de dívidas do Anfitrião, não é?"],
			["tiberio", "...Jogue. E guarde seus palpites para a Prensa."],
		],
		"win": [["tiberio", "Tch. Leve. O cheiro do porão é ruim — dizem que é sumo de gente."]],
		"lose": [["tiberio", "Ha! Previsível. Outra ficha, plebeia?"]],
		"clues": ["carta_pera", "chave_prensa"],
	},
	{
		"title": "Capítulo 4 — O Contrato", "opp": "cravo", "diff": 1,
		"cfg": {"hp": 4, "seeds": 8, "items": 2, "modifiers": true},
		"intro": [
			["cravo", "Sente. Café? Não? Então um contrato. Eu cuido dos papéis do Anfitrião."],
			["ameixa", "Eu não assino nada."],
			["cravo", "Você já assinou. No dia em que entrou aqui. Agora jogue — é o único jeito de rasgar a página."],
		],
		"win": [["cravo", "Hm. Uma ameixa que rasga contratos. O porão está à direita. Não me deve nada... ainda."]],
		"lose": [["cravo", "Tudo tem um preço. O seu continua em aberto."]],
		"clues": ["contrato", "mapa_porao"],
	},
	{
		"title": "Capítulo 5 — A Vidente", "opp": "breu", "diff": 2,
		"cfg": {"hp": 4, "seeds": 8, "items": 2, "modifiers": true},
		"intro": [
			["breu", "Você chega devagar. Todas chegam devagar."],
			["ameixa", "Você sabe onde ela está."],
			["breu", "Eu sei onde todas estão. A pergunta é quantas rodadas você aguenta até ele te chamar."],
		],
		"win": [["breu", "O Pomar sussurra seu nome. Ele já está te esperando, na cabeceira."]],
		"lose": [["breu", "Eu já tinha visto isso, pequena."]],
		"clues": ["retrato", "fruto_marcado"],
	},
	{
		"title": "Capítulo 6 — A Cabeceira", "opp": "caroco", "diff": 2,
		"cfg": {"hp": 5, "seeds": 9, "items": 3, "modifiers": true},
		"intro": [
			["caroco", "Ameixa Tardia. Sente. Você é a última da Safra."],
			["ameixa", "Onde está minha irmã?"],
			["caroco", "Comigo. Toda seiva volta para mim. A Árvore-Mãe precisa de mil sementes para brotar de novo."],
			["caroco", "Jogue. E decida, depois, o que fazer com o que sobrar."],
		],
		"win": [],
		"lose": [],
		"clues": ["semente_primeira", "foto_ameixinha"],
	},
]

const CLUES = {
	"recibo": {"title": "Recibo de Safra", "text": "RECEBIDO: 1 ameixinha, lote 14. Destino: PRENSA (andar inferior). Comissão paga ao Cesto Rachado.", "spot": 0},
	"quadro_regras": {"title": "Regras do Cesto", "text": "1) Morda ou ofereça, nunca ambos.\n2) O cálice não mente.\n3) Quem zerar a Seiva vai para baixo.\n4) Ninguém sobe.", "spot": 1},
	"diario_uva": {"title": "Diário de Mirtila", "text": "Hoje ouvi meu irmão rir lá embaixo. Rir! Mas o riso parou no meio da frase, como se tivessem apertado.", "spot": 2},
	"cesto_vazio": {"title": "Cesto sem fundo", "text": "No fundo do cesto, só cascas secas. Elas ainda estão quentes.", "spot": 0},
	"carta_pera": {"title": "Carta de Tibério", "text": "Anfitrião: pago a dívida com mais três hóspedes. Prometa que minha cartola será devolvida. — T.", "spot": 1},
	"chave_prensa": {"title": "Chave enferrujada", "text": "Etiqueta: PRENSA — SÓ PARA O CARREGADOR. Está manchada de algo doce.", "spot": 3},
	"contrato": {"title": "Contrato do Anfitrião", "text": "Cláusula 9: toda seiva coletada alimenta a Árvore-Mãe. Quando mil sementes forem entregues, o Pomar florescerá. Assinado: Sr. Caroço.", "spot": 2},
	"mapa_porao": {"title": "Mapa do Porão", "text": "Um desenho tosco: o salão, a Prensa, e uma raiz imensa subindo até a cabeceira da mesa.", "spot": 3},
	"retrato": {"title": "Retrato Esquecido", "text": "Uma jabuticaba pequena de mãos dadas com um caroço jovem. No verso: 'Antes de ele esquecer o próprio nome.'", "spot": 0},
	"fruto_marcado": {"title": "Fruto Marcado", "text": "Uma semente com a marca do Cesto. Ao se partir, solta um som baixo, como um choro de raiz.", "spot": 1},
	"semente_primeira": {"title": "A Primeira Semente", "text": "O Sr. Caroço não é um dono. É o que restou da Árvore-Mãe depois que o Pomar secou. Ele só sabe pedir mais.", "spot": 2},
	"foto_ameixinha": {"title": "Foto de Ameixinha", "text": "Ameixinha sorrindo, sem medo, sentada numa mesa que não é esta. Atrás, uma porta que não existia.", "spot": 3},
}

const ENDINGS = {
	"pomar": {"title": "FINAL — Raízes Livres", "text": "Você derruba a primeira semente em vez de matá-la. A Prensa se desfaz e a Árvore-Mãe brota sozinha, sem sacrifício. As frutas voltam para casa — inclusive Ameixinha. O Cesto Rachado vira apenas uma lembrança com cheiro de pomar."},
	"anfitria": {"title": "FINAL — A Nova Cabeceira", "text": "Você se senta onde ele se sentava. A lâmpada verde acende de novo. Ameixinha está em segurança... e uma nova ameixa chega à porta, procurando alguém."},
	"fuga": {"title": "FINAL — Só Nós Duas", "text": "Você corre. Ameixinha nos braços, a taverna ruindo atrás. Vocês escapam, mas o Pomar continua com fome — e o som da Prensa te acompanha em todas as noites."},
	"colheita": {"title": "FINAL — Colhida", "text": "O cálice se esvazia e o Pomar se cala. A lâmpada verde apaga. Em algum lugar, mil sementes pesam a mais: a Árvore floresce — sobre você."},
}

const CHALLENGES = [
	{"id": "sem_itens", "name": "Mãos Vazias", "desc": "Sem itens e sem habilidades. Só você e as sementes.", "opp": "tiberio", "diff": 1, "cfg": {"hp": 3, "seeds": 7, "items": 0, "allow_items": false, "allow_ability": false, "modifiers": false}},
	{"id": "uma_vida", "name": "Uma Só Seiva", "desc": "Ambos com 1 de Seiva. Uma semente podre decide.", "opp": "cravo", "diff": 1, "cfg": {"hp": 1, "seeds": 8, "items": 2, "modifiers": false}},
	{"id": "pesada", "name": "Podridão Pesada", "desc": "Sementes podres sempre causam dano extra.", "opp": "mirtila", "diff": 1, "cfg": {"hp": 5, "seeds": 8, "items": 2, "forced_modifier": "pesada"}},
	{"id": "mao_atada", "name": "Mão Atada", "desc": "Você não pode passar a vez.", "opp": "breu", "diff": 2, "cfg": {"hp": 4, "seeds": 8, "items": 2, "allow_pass": false, "modifiers": true}},
	{"id": "calice_cheio", "name": "Cálice Transbordante", "desc": "12 sementes, quase todas podres.", "opp": "pimenta", "diff": 2, "cfg": {"hp": 5, "seeds": 12, "rotten_pct": 0.65, "items": 3, "modifiers": true}},
	{"id": "maratona", "name": "Maratona do Pomar", "desc": "Três oponentes em sequência. A Seiva não volta.", "chain": ["gil", "tiberio", "cravo"], "opp": "gil", "diff": 1, "cfg": {"hp": 4, "seeds": 7, "items": 2, "modifiers": true}},
]
