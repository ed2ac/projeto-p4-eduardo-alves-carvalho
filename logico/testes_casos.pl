% Roda os 15 casos da Etapa 02 (testes/casos.md) na versão lógica.
% Execução: swipl -q testes_casos.pl

:- initialization(main, main).
:- consult(caixa).

% caso(Id, Carrinho, Esperado): Esperado é valores(Subtotal, Descontos, Total) ou erro.
caso(n01, [item(feijao, 2)], valores('16,00', '0,00', '16,00')).
caso(n02, [item(feijao, 1)], valores('8,00', '0,00', '8,00')).
caso(n03, [item(cafe, 3)], valores('54,00', '18,00', '36,00')).
caso(n04, [item(cafe, 5)], valores('90,00', '18,00', '72,00')).
caso(n05, [item(cafe, 6)], valores('108,00', '36,00', '72,00')).
caso(n06, [item(arroz, 4)], valores('98,00', '9,80', '88,20')).
caso(n07, [item(arroz, 6)], valores('147,00', '14,70', '132,30')).
caso(n08, [item(sabao, 4)], valores('48,00', '8,00', '40,00')).
caso(n09, [item(sabao, 5)], valores('60,00', '8,00', '52,00')).
caso(n10, [item(cafe, 2), item(arroz, 4), item(feijao, 1), item(cafe, 1)], valores('160,00', '27,80', '132,20')).
caso(f01, [], valores('0,00', '0,00', '0,00')).
caso(f02, [item(arroz, 3)], valores('73,50', '0,00', '73,50')).
caso(f03, [item(suco, 3)], valores('23,97', '2,40', '21,57')).
caso(x01, [item(cafe, 2), item(biscoito, 1)], erro).
caso(x02, [item(feijao, 0)], erro).

% obtido(Carrinho, Resultado): o que a implementação devolve para o carrinho.
obtido(Itens, valores(TS, TD, TT)) :-
    apuracao(Itens, S, D, T),
    !,
    formatar(S, TS), formatar(D, TD), formatar(T, TT).
obtido(Itens, erro) :-
    erro(Itens, _).

aprovado(Id) :-
    caso(Id, Itens, Esperado),
    obtido(Itens, Esperado).

main :-
    forall(caso(Id, _, _),
           (   aprovado(Id)
           ->  format('ok      ~w~n', [Id])
           ;   format('FALHOU  ~w~n', [Id])
           )),
    aggregate_all(count, caso(_, _, _), Total),
    aggregate_all(count, aprovado(_), Aprovados),
    format('~d de ~d casos aprovados~n', [Aprovados, Total]).
