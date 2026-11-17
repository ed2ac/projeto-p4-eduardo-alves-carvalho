# Roda os 15 casos da Etapa 02 (testes/casos.md) na versao funcional.
# Execucao: python testes_casos.py

from caixa import apurar, formatar

# (id, carrinho, (subtotal, descontos, total)) ou "erro"
CASOS = (
    ("N01", (("FEIJAO", 2),), ("16,00", "0,00", "16,00")),
    ("N02", (("FEIJAO", 1),), ("8,00", "0,00", "8,00")),
    ("N03", (("CAFE", 3),), ("54,00", "18,00", "36,00")),
    ("N04", (("CAFE", 5),), ("90,00", "18,00", "72,00")),
    ("N05", (("CAFE", 6),), ("108,00", "36,00", "72,00")),
    ("N06", (("ARROZ", 4),), ("98,00", "9,80", "88,20")),
    ("N07", (("ARROZ", 6),), ("147,00", "14,70", "132,30")),
    ("N08", (("SABAO", 4),), ("48,00", "8,00", "40,00")),
    ("N09", (("SABAO", 5),), ("60,00", "8,00", "52,00")),
    ("N10", (("CAFE", 2), ("ARROZ", 4), ("FEIJAO", 1), ("CAFE", 1)), ("160,00", "27,80", "132,20")),
    ("F01", (), ("0,00", "0,00", "0,00")),
    ("F02", (("ARROZ", 3),), ("73,50", "0,00", "73,50")),
    ("F03", (("SUCO", 3),), ("23,97", "2,40", "21,57")),
    ("X01", (("CAFE", 2), ("BISCOITO", 1)), "erro"),
    ("X02", (("FEIJAO", 0),), "erro"),
)


def obtido(carrinho):
    a = apurar(carrinho)
    if a.erro is not None:
        return "erro"
    return (formatar(a.subtotal), formatar(a.descontos), formatar(a.total))


def main():
    resultados = tuple(map(lambda caso: (caso[0], caso[2], obtido(caso[1])), CASOS))
    for id_caso, esperado, valor in resultados:
        if valor == esperado:
            print("ok     ", id_caso)
        else:
            print("FALHOU ", id_caso, "esperado", esperado, "obtido", valor)
    aprovados = len(tuple(filter(lambda r: r[1] == r[2], resultados)))
    print("%d de %d casos aprovados" % (aprovados, len(CASOS)))


if __name__ == "__main__":
    main()
