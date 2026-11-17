# [P4-ETAPA-06] Implementação funcional
# Fechamento de compra com promoções, conforme docs/problema.md.
# Valores em centavos (inteiros), como nas outras versões.
#
# Todo o núcleo é feito de funções puras sobre dados imutáveis.
# A única função impura é main, que escreve na tela.

from functools import reduce
from types import MappingProxyType
from typing import Callable, NamedTuple, Optional


# ---------- dados imutáveis ----------

class Produto(NamedTuple):
    codigo: str
    descricao: str
    preco: int
    promocao: Callable[[int, int], int]   # (quantidade, preco) -> desconto


class Linha(NamedTuple):
    codigo: str
    descricao: str
    quantidade: int
    bruto: int
    desconto: int
    liquido: int


class Apuracao(NamedTuple):
    erro: Optional[str]
    linhas: tuple
    subtotal: int
    descontos: int
    total: int


# ---------- promoções: funções que devolvem funções ----------

def sem_promocao(quantidade, preco):
    return 0


def leve_pague(leve, pague):
    def desconto(quantidade, preco):
        grupos = quantidade // leve
        return grupos * (leve - pague) * preco
    return desconto


def percentual_acima_de(minimo, percentual):
    def desconto(quantidade, preco):
        if quantidade < minimo:
            return 0
        return (quantidade * preco * percentual + 50) // 100   # R8
    return desconto


def pacote(unidades, valor):
    def desconto(quantidade, preco):
        pacotes = quantidade // unidades
        return pacotes * (unidades * preco - valor)
    return desconto


CATALOGO = MappingProxyType({p.codigo: p for p in (
    Produto("CAFE", "Cafe torrado 500 g", 1800, leve_pague(3, 2)),
    Produto("ARROZ", "Arroz tipo 1, 5 kg", 2450, percentual_acima_de(4, 10)),
    Produto("FEIJAO", "Feijao carioca 1 kg", 800, sem_promocao),
    Produto("SABAO", "Sabao em po 1 kg", 1200, pacote(2, 2000)),
    Produto("SUCO", "Suco de uva 1 L", 799, percentual_acima_de(3, 10)),
)})


# ---------- funções auxiliares ----------

def compor(*funcoes):
    """compor(f, g, h)(x) == f(g(h(x)))"""
    return reduce(lambda f, g: lambda x: f(g(x)), funcoes)


def formatar(centavos):
    return "%d,%02d" % (centavos // 100, centavos % 100)


# ---------- núcleo (funções puras) ----------

def erro_do_item(catalogo, item):
    codigo, quantidade = item
    if codigo not in catalogo:
        return "codigo %s nao existe no catalogo" % codigo
    if not isinstance(quantidade, int) or quantidade <= 0:
        return "quantidade de %s deve ser um inteiro maior que zero" % codigo
    return None


def validar(catalogo, carrinho):
    # recursão: o erro do primeiro item ou, se não houver, o erro do resto
    if not carrinho:
        return None
    return erro_do_item(catalogo, carrinho[0]) or validar(catalogo, carrinho[1:])


def somar_item(grupos, item):
    # devolve uma NOVA tupla de grupos; a anterior não é alterada (R1 e R2)
    codigo, quantidade = item
    if any(c == codigo for c, _ in grupos):
        return tuple((c, q + quantidade) if c == codigo else (c, q) for c, q in grupos)
    return grupos + ((codigo, quantidade),)


def agrupar(carrinho):
    return reduce(somar_item, carrinho, ())


def criar_linha(catalogo):
    # função de alta ordem: recebe o catálogo e devolve a função usada no map
    def linha(grupo):
        codigo, quantidade = grupo
        produto = catalogo[codigo]
        bruto = quantidade * produto.preco
        desconto = produto.promocao(quantidade, produto.preco)
        return Linha(codigo, produto.descricao, quantidade, bruto, desconto, bruto - desconto)
    return linha


def mapear_linhas(catalogo):
    return lambda grupos: tuple(map(criar_linha(catalogo), grupos))


def totalizar(linhas):
    subtotal = sum(map(lambda l: l.bruto, linhas))
    descontos = sum(map(lambda l: l.desconto, linhas))
    return Apuracao(None, linhas, subtotal, descontos, subtotal - descontos)


def apurar(carrinho, catalogo=CATALOGO):
    erro = validar(catalogo, tuple(carrinho))
    if erro is not None:
        return Apuracao(erro, (), 0, 0, 0)
    # agrupar -> transformar cada grupo em linha -> somar os totais
    calcular = compor(totalizar, mapear_linhas(catalogo), agrupar)
    return calcular(tuple(carrinho))


def relatorio(apuracao):
    # monta o texto, mas não imprime: continua pura
    if apuracao.erro is not None:
        return "Carrinho recusado: " + apuracao.erro
    linhas = map(lambda l: "%-7s %-20s %3d  bruto %8s  desconto %7s  liquido %8s"
                 % (l.codigo, l.descricao, l.quantidade, formatar(l.bruto),
                    formatar(l.desconto), formatar(l.liquido)), apuracao.linhas)
    totais = ("Subtotal:  " + formatar(apuracao.subtotal),
              "Descontos: " + formatar(apuracao.descontos),
              "Total:     " + formatar(apuracao.total))
    return "\n".join(tuple(linhas) + totais)


# ---------- borda com o mundo externo (impura) ----------

def main():
    carrinho = (("CAFE", 2), ("ARROZ", 4), ("FEIJAO", 1), ("CAFE", 1))
    print(relatorio(apurar(carrinho)))


if __name__ == "__main__":
    main()
