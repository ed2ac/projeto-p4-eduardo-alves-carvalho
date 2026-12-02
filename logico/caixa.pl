% [P4-ETAPA-07] Implementação lógica
% Fechamento de compra com promoções, conforme docs/problema.md.
% Valores em centavos (inteiros), como nas outras versões.
%
% O programa não descreve passos: descreve o que é verdade sobre o catálogo,
% as promoções e as compras. As respostas saem das consultas, pelo mecanismo
% de inferência do Prolog (unificação e backtracking).
%
% Uso:  swipl caixa.pl   e depois as consultas de consultas.md

% ---------------------------------------------------------------------------
% Fatos: o catálogo de referência
% produto(Codigo, Descricao, PrecoEmCentavos)
% ---------------------------------------------------------------------------
produto(cafe,   'Cafe torrado 500 g',  1800).
produto(arroz,  'Arroz tipo 1, 5 kg',  2450).
produto(feijao, 'Feijao carioca 1 kg',  800).
produto(sabao,  'Sabao em po 1 kg',    1200).
produto(suco,   'Suco de uva 1 L',      799).

% promocao(Codigo, Promocao). Produto sem promoção simplesmente não tem fato (R4).
promocao(cafe,  leve_pague(3, 2)).          % leve 3, pague 2
promocao(arroz, percentual(4, 10)).         % 10% a partir de 4 unidades
promocao(sabao, pacote(2, 2000)).           % 2 unidades por 20,00
promocao(suco,  percentual(3, 10)).         % 10% a partir de 3 unidades

% ---------------------------------------------------------------------------
% Regras: o desconto de cada tipo de promoção (R5, R6, R7, R8)
% desconto_promocao(Promocao, Quantidade, Preco, Desconto)
% ---------------------------------------------------------------------------
desconto_promocao(leve_pague(Leve, Pague), Qtd, Preco, Desconto) :-
    Grupos is Qtd // Leve,
    Desconto is Grupos * (Leve - Pague) * Preco.
desconto_promocao(percentual(Minimo, Pct), Qtd, Preco, Desconto) :-
    Qtd >= Minimo,
    Desconto is (Qtd * Preco * Pct + 50) // 100.        % arredonda meio para cima (R8)
desconto_promocao(percentual(Minimo, _), Qtd, _, 0) :-
    Qtd < Minimo.
desconto_promocao(pacote(Unidades, Valor), Qtd, Preco, Desconto) :-
    Pacotes is Qtd // Unidades,
    Desconto is Pacotes * (Unidades * Preco - Valor).

% desconto(Codigo, Quantidade, Desconto): se há promoção, ela decide;
% se não há (negação por falha), o desconto é zero (R4).
desconto(Codigo, Qtd, Desconto) :-
    produto(Codigo, _, Preco),
    promocao(Codigo, Promocao),
    desconto_promocao(Promocao, Qtd, Preco, Desconto).
desconto(Codigo, _, 0) :-
    produto(Codigo, _, _),
    \+ promocao(Codigo, _).

% ---------------------------------------------------------------------------
% Regras sobre um carrinho (lista de item(Codigo, Quantidade))
% ---------------------------------------------------------------------------

% Um item é inválido se o código não existe ou a quantidade não é um inteiro positivo (R10).
item_invalido(item(Codigo, _), Mensagem) :-
    \+ produto(Codigo, _, _),
    upcase_atom(Codigo, C),
    format(atom(Mensagem), 'codigo ~w nao existe no catalogo', [C]).
item_invalido(item(Codigo, Qtd), Mensagem) :-
    produto(Codigo, _, _),
    \+ (integer(Qtd), Qtd > 0),
    upcase_atom(Codigo, C),
    format(atom(Mensagem), 'quantidade de ~w deve ser um inteiro maior que zero', [C]).

% erro(Itens, Mensagem): o PRIMEIRO problema do carrinho. O member/2 percorre
% os itens em ordem e o corte (!) para na primeira solução.
erro(Itens, Mensagem) :-
    member(Item, Itens),
    item_invalido(Item, Mensagem),
    !.

carrinho_valido(Itens) :- \+ erro(Itens, _).

% codigos(Itens, Codigos): códigos sem repetição, na ordem da primeira aparição (R2).
codigos(Itens, Codigos) :- codigos(Itens, [], Codigos).
codigos([], _, []).
codigos([item(C, _) | Resto], Vistos, Codigos) :-
    (   memberchk(C, Vistos)
    ->  codigos(Resto, Vistos, Codigos)
    ;   Codigos = [C | Outros],
        codigos(Resto, [C | Vistos], Outros)
    ).

% quantidade(Itens, Codigo, Total): soma das quantidades do mesmo código (R1), por recursão.
quantidade([], _, 0).
quantidade([item(C, Q) | Resto], C, Total) :-
    !,
    quantidade(Resto, C, Parcial),
    Total is Parcial + Q.
quantidade([_ | Resto], C, Total) :-
    quantidade(Resto, C, Total).

% linha(Itens, Codigo, Qtd, Bruto, Desconto, Liquido): uma linha da apuração (R3).
% Por backtracking, gera uma linha para cada código do carrinho.
linha(Itens, Codigo, Qtd, Bruto, Desconto, Liquido) :-
    codigos(Itens, Codigos),
    member(Codigo, Codigos),
    quantidade(Itens, Codigo, Qtd),
    produto(Codigo, _, Preco),
    Bruto is Qtd * Preco,
    desconto(Codigo, Qtd, Desconto),
    Liquido is Bruto - Desconto.

% apuracao(Itens, Subtotal, Descontos, Total): só existe para carrinho válido (R9, R10).
apuracao(Itens, Subtotal, Descontos, Total) :-
    carrinho_valido(Itens),
    findall(B-D, linha(Itens, _, _, B, D, _), Pares),
    soma_pares(Pares, Subtotal, Descontos),
    Total is Subtotal - Descontos.

soma_pares([], 0, 0).
soma_pares([B-D | Resto], SB, SD) :-
    soma_pares(Resto, SB0, SD0),
    SB is SB0 + B,
    SD is SD0 + D.

% ---------------------------------------------------------------------------
% Exibição (a única parte com efeito colateral)
% ---------------------------------------------------------------------------
formatar(Centavos, Texto) :-
    Reais is Centavos // 100,
    Resto is Centavos mod 100,
    (   Resto < 10
    ->  format(atom(Texto), '~d,0~d', [Reais, Resto])
    ;   format(atom(Texto), '~d,~d', [Reais, Resto])
    ).

relatorio(Itens) :-
    erro(Itens, Mensagem),
    !,
    format('Carrinho recusado: ~w~n', [Mensagem]).
relatorio(Itens) :-
    forall(linha(Itens, C, Q, B, D, L),
           ( produto(C, Desc, _),
             formatar(B, TB), formatar(D, TD), formatar(L, TL),
             upcase_atom(C, CU),
             format('~w  ~w  ~d  bruto ~w  desconto ~w  liquido ~w~n',
                    [CU, Desc, Q, TB, TD, TL]) )),
    apuracao(Itens, S, D, T),
    formatar(S, TS), formatar(D, TD), formatar(T, TT),
    format('Subtotal:  ~w~nDescontos: ~w~nTotal:     ~w~n', [TS, TD, TT]).

% Carrinho de exemplo (o mesmo das outras versões): ?- exemplo.
exemplo :-
    relatorio([item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)]).
