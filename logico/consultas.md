# [P4-ETAPA-07] Implementação lógica

**Aluno:** Eduardo Alves Carvalho — 20241002803320

Reimplementação do problema em **Prolog** (SWI-Prolog). A base de conhecimento
está em [`caixa.pl`](caixa.pl) e os 15 casos da Etapa 02 em
[`testes_casos.pl`](testes_casos.pl).

```
swipl caixa.pl              # carrega a base e abre o interpretador para as consultas
swipl -q testes_casos.pl    # roda os 15 casos da Etapa 02
```

## Como o problema foi modelado

| Elemento | No programa |
|---|---|
| Fatos | `produto(Codigo, Descricao, Preco)` e `promocao(Codigo, Promocao)`: o catálogo de referência |
| Regras | `desconto_promocao/4` (R5 a R8), `desconto/3`, `item_invalido/2`, `erro/2`, `quantidade/3`, `linha/6`, `apuracao/4` |
| Relações | cada regra é uma relação entre valores; `desconto(Codigo, Qtd, Desconto)` responde tanto "qual o desconto de 5 cafés?" quanto "quais produtos têm desconto com 4 unidades?" |
| Variáveis lógicas | as incógnitas das consultas (`C`, `Q`, `D`…), preenchidas por unificação |
| Unificação | `promocao(cafe, leve_pague(Leve, Pague))` extrai os parâmetros da promoção sem nenhum `if` |
| Recursão | `quantidade/3` e `codigos/3` percorrem a lista do carrinho; `soma_pares/3` soma as linhas |
| Busca e backtracking | `linha/6` gera uma linha por código; consultas com `between/3` testam quantidades até achar as que satisfazem a relação |
| Corte | `erro/2` para no primeiro problema do carrinho (R10) |
| Negação por falha | produto sem promoção não tem fato: `\+ promocao(Codigo, _)` dá desconto zero (R4); carrinho válido é aquele para o qual `erro/2` falha |

## Mudança de raciocínio

Nas versões anteriores, a pergunta era "que passos executar?" (imperativo) ou
"que transformação aplicar?" (funcional). Aqui a pergunta passou a ser **"que
relações precisam ser verdadeiras?"**. Uma linha da apuração não é calculada
num laço: ela *é* um código que aparece no carrinho, com a quantidade somada,
o bruto igual à quantidade vezes o preço e o desconto dado pela promoção do
produto. O Prolog procura os valores que tornam tudo isso verdade.

A consequência mais visível é que as mesmas regras respondem perguntas que
nenhuma das outras versões responde sem código novo, como as consultas 7, 13
e 14 abaixo: a relação é usada "ao contrário", com a incógnita no lugar da
entrada.

## Consultas

O carrinho de exemplo das outras versões é chamado de **N10** abaixo:
`[item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)]`.
Os valores estão em centavos. Onde há `;`, o interpretador mostra a próxima
solução (backtracking).

**1. Produtos com preço abaixo de R$ 10,00**
```prolog
?- produto(C, _, Preco), Preco < 1000.
```
Resultado esperado: `C = feijao, Preco = 800 ; C = suco, Preco = 799.`
Consulta direta aos fatos; o backtracking percorre o catálogo e devolve todos os que satisfazem a condição.

**2. Produtos sem promoção**
```prolog
?- produto(C, _, _), \+ promocao(C, _).
```
Resultado esperado: `C = feijao.`
Negação por falha: como não existe o fato `promocao(feijao, _)`, a negação é verdadeira só para ele.

**3. Desconto de 5 cafés (leve 3 pague 2)**
```prolog
?- desconto(cafe, 5, D).
```
Resultado esperado: `D = 1800.`
Um grupo completo de 3 unidades dá uma unidade grátis (R$ 18,00); as duas que sobram pagam normalmente (R5).

**4. Desconto do arroz abaixo e a partir do mínimo**
```prolog
?- desconto(arroz, 3, D3), desconto(arroz, 4, D4).
```
Resultado esperado: `D3 = 0, D4 = 980.`
Com 3 unidades vale a cláusula do "abaixo do mínimo"; com 4, 10% de R$ 98,00 (R6).

**5. Quantidades de café de 1 a 6 que dão desconto**
```prolog
?- between(1, 6, Q), desconto(cafe, Q, D), D > 0.
```
Resultado esperado: `Q = 3, D = 1800 ; Q = 4, D = 1800 ; Q = 5, D = 1800 ; Q = 6, D = 3600.`
Busca: o `between/3` gera as quantidades e o backtracking guarda só as que satisfazem `D > 0`.

**6. Menor quantidade de suco que já tem desconto**
```prolog
?- between(1, 10, Q), desconto(suco, Q, D), D > 0, !.
```
Resultado esperado: `Q = 3, D = 240.`
O corte interrompe a busca na primeira solução: a menor quantidade. 10% de 3 × R$ 7,99 = R$ 2,397, arredondado para R$ 2,40 (R8).

**7. Desconto de cada produto levando 4 unidades**
```prolog
?- desconto(C, 4, D).
```
Resultado esperado: `C = cafe, D = 1800 ; C = arroz, D = 980 ; C = sabao, D = 800 ; C = suco, D = 320 ; C = feijao, D = 0.`
A mesma relação da consulta 3, agora com o produto como incógnita. O feijão aparece por último porque vem da segunda cláusula de `desconto/3` (sem promoção).

**8. Quantidade total de café no carrinho N10**
```prolog
?- quantidade([item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)], cafe, Q).
```
Resultado esperado: `Q = 3.`
Recursão sobre a lista, somando as quantidades do mesmo código (R1).

**9. Linhas da apuração do carrinho N10**
```prolog
?- linha([item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)], C, Q, B, D, L).
```
Resultado esperado: `C = cafe, Q = 3, B = 5400, D = 1800, L = 3600 ; C = arroz, Q = 4, B = 9800, D = 980, L = 8820 ; C = feijao, Q = 1, B = 800, D = 0, L = 800.`
Cada solução é uma linha, na ordem em que o código apareceu pela primeira vez (R2).

**10. Apuração completa do carrinho N10**
```prolog
?- apuracao([item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)], S, D, T).
```
Resultado esperado: `S = 16000, D = 2780, T = 13220.`
Subtotal R$ 160,00, descontos R$ 27,80 e total R$ 132,20, os mesmos das outras três versões.

**11. Primeiro erro de um carrinho com código inexistente**
```prolog
?- erro([item(cafe, 2), item(biscoito, 1)], M).
```
Resultado esperado: `M = 'codigo BISCOITO nao existe no catalogo'.`
O `member/2` percorre os itens em ordem e o corte fica com o primeiro problema (R10).

**12. Carrinho com quantidade zero não tem apuração**
```prolog
?- apuracao([item(feijao, 0)], S, D, T).
```
Resultado esperado: `false.`
`apuracao/4` exige `carrinho_valido/1`, que falha porque existe um erro; por isso não há valores que tornem a consulta verdadeira.

**13. Quantidades de café em que levar mais uma unidade não custa nada**
```prolog
?- between(1, 12, Q), Q1 is Q + 1,
   apuracao([item(cafe, Q)], _, _, T), apuracao([item(cafe, Q1)], _, _, T).
```
Resultado esperado: `Q = 2 ; Q = 5 ; Q = 8 ; Q = 11.`
A unificação faz o trabalho: o mesmo `T` aparece nas duas apurações, então só passam as quantidades em que os totais são iguais. É a unidade grátis do leve 3 pague 2.

**14. Quantos cafés dá para levar com R$ 100,00**
```prolog
?- aggregate_all(max(Q), (between(1, 30, Q), apuracao([item(cafe, Q)], _, _, T), T =< 10000), Max).
```
Resultado esperado: `Max = 7.`
A relação usada ao contrário: em vez de calcular o total de uma quantidade, procura a maior quantidade cujo total cabe no valor. Sete cafés custam R$ 90,00; oito já custam R$ 108,00.

## Validação

```
$ swipl -q testes_casos.pl
...
15 de 15 casos aprovados
```
