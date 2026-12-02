# Projeto P4 — Um problema, quatro paradigmas

**Disciplina:** Paradigmas de Linguagens de Programação
**Aluno:** Eduardo Alves Carvalho — 20241002803320

Resolução de um mesmo problema nos quatro paradigmas estudados na disciplina:
imperativo, orientado a objetos, funcional e lógico.

## O problema

**Fechamento de uma compra com promoções.** Dado um catálogo de produtos com
suas promoções e um carrinho de compras, calcular o valor a pagar e mostrar o
detalhamento por produto.

A especificação está em [`docs/problema.md`](docs/problema.md).

## Etapas entregues

- **[P4-ETAPA-01] Proposta do problema** — [`docs/problema.md`](docs/problema.md)
- **[P4-ETAPA-02] Contrato semântico e testes** — [`testes/casos.md`](testes/casos.md)
- **[P4-ETAPA-03] Implementação imperativa** — [`imperativo/`](imperativo/), decisões em [`docs/decisoes.md`](docs/decisoes.md)
- **[P4-ETAPA-04] Implementação orientada a objetos** — [`poo/`](poo/), reflexão em [`poo/reflexão.md`](poo/reflexão.md)
- **[P4-ETAPA-05] Comparação entre imperativo e POO** — [`docs/comparacao-imperativo-poo.md`](docs/comparacao-imperativo-poo.md)
- **[P4-ETAPA-06] Implementação funcional** — [`funcional/`](funcional/), reflexão em [`funcional/reflexão.md`](funcional/reflexão.md)
- **[P4-ETAPA-07] Implementação lógica** — [`logico/`](logico/), consultas em [`logico/consultas.md`](logico/consultas.md)

## Estrutura

```
projeto-p4-eduardo-alves-carvalho/
├── README.md
├── docs/
│   ├── problema.md          especificação do problema
│   ├── decisoes.md          decisões de implementação
│   └── comparacao-imperativo-poo.md   comparação da Etapa 05
├── testes/
│   └── casos.md             casos de teste
├── imperativo/
│   ├── caixa.py             solução
│   └── testes_casos.py      validação contra os casos da Etapa 02
├── poo/
│   ├── caixa.py             solução
│   ├── reflexão.md          reflexão exigida pela etapa
│   └── testes_casos.py      validação contra os casos da Etapa 02
├── funcional/
│   ├── caixa.py             solução
│   ├── reflexão.md          funções puras/impuras e reflexão da etapa
│   └── testes_casos.py      validação contra os casos da Etapa 02
├── logico/
│   ├── caixa.pl             base de conhecimento (fatos e regras, em Prolog)
│   ├── consultas.md         modelagem e as consultas da etapa
│   └── testes_casos.pl      validação contra os casos da Etapa 02
└── integrado/
```

## Linguagens

Python nos paradigmas imperativo, orientado a objetos e funcional, e Prolog
(SWI-Prolog) no paradigma lógico. A justificativa de cada escolha está na seção 11 de
[`docs/problema.md`](docs/problema.md).
