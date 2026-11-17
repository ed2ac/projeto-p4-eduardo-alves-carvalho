# [P4-ETAPA-06] Implementação funcional

**Aluno:** Eduardo Alves Carvalho — 20241002803320

Reimplementação do problema no paradigma funcional, em Python. A implementação
está em [`caixa.py`](caixa.py) e os testes em [`testes_casos.py`](testes_casos.py).

## Funções puras

Todas as funções do núcleo: `validar`, `erro_do_item`, `somar_item`, `agrupar`,
`criar_linha`, `mapear_linhas`, `totalizar`, `apurar`, `relatorio`, `formatar`
e as promoções. Recebem dados, devolvem um resultado novo e não alteram nada
fora delas. Para a mesma entrada, devolvem sempre a mesma saída.

## Funções impuras

Só `main`, que escreve o relatório na tela com `print`. A função `relatorio`
monta o texto mas não imprime, por isso continua pura.

## Dados imutáveis

- `Produto`, `Linha` e `Apuracao` são `NamedTuple`: depois de criados, não
  podem ser alterados.
- O carrinho e as linhas são tuplas, não listas.
- O catálogo é um `MappingProxyType`, um dicionário somente leitura.

## Transformações de dados

A apuração é uma sequência de transformações:

```
carrinho  --agrupar-->  grupos (codigo, quantidade)
grupos    --map(linha)-->  linhas
linhas    --totalizar-->  Apuracao
```

Nenhuma etapa altera a anterior; cada uma gera um dado novo.

## Funções de alta ordem

- `leve_pague`, `percentual_acima_de` e `pacote` **devolvem funções**: cada
  promoção é uma função `(quantidade, preco) -> desconto`, guardada no produto.
- `criar_linha` recebe o catálogo e devolve a função usada no `map`.
- `reduce` (em `agrupar` e `compor`) e `map` (em `mapear_linhas`,
  `totalizar` e `relatorio`) recebem funções como argumento e são usados no
  lugar dos laços com acumuladores.

## Composição funcional

A função `compor` junta funções em uma só. Em `apurar`:

```python
calcular = compor(totalizar, mapear_linhas(catalogo), agrupar)
```

## Recursão

`validar` é recursiva: o erro do carrinho é o erro do primeiro item ou, se ele
estiver certo, o erro do resto do carrinho.

## Interação com o mundo externo

Só em `main`: o carrinho de exemplo entra ali e o resultado sai na tela. Nos
testes, `apurar` é chamada diretamente, sem nenhuma entrada ou saída.

## Reflexão: de "que estado modificar" para "que transformação aplicar"

Na versão imperativa, eu pensava em variáveis que mudam: `subtotal` e
`descontos` começam em zero e vão sendo somados a cada volta do laço, e
`agrupar` vai preenchendo um dicionário. Para entender o resultado era preciso
acompanhar o laço passo a passo. Na versão orientada a objetos, o estado foi
distribuído entre os objetos, mas continuava existindo (o `Carrinho` guarda
itens que mudam a cada `adicionar`).

Na versão funcional a pergunta passou a ser "o que entra e o que sai de cada
etapa". Agrupar é uma função de itens para grupos; uma linha é uma função de um
grupo; o total é uma função das linhas. Os acumuladores desapareceram: o
subtotal é a soma dos brutos, calculada de uma vez, e não algo que vai sendo
atualizado.

A promoção também mudou de forma. No imperativo ela era uma tupla com o tipo,
escolhida por `if`; na POO era um objeto de uma subclasse. Agora ela é uma
função, e o produto simplesmente guarda essa função. Para criar um novo tipo de
promoção basta escrever outra função que devolva uma função.

O que ficou mais trabalhoso foi o agrupamento (R1 e R2): sem poder alterar um
dicionário, cada item gera uma nova tupla de grupos. Em compensação, como
nenhuma função depende de estado escondido, cada uma pode ser testada sozinha
só olhando para a entrada e a saída.

## Validação

```
$ python testes_casos.py
...
15 de 15 casos aprovados
```
