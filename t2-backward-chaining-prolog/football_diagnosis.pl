:- encoding(utf8).

%% ============================================================================
%% Inteligência Artificial - 2026/2 - Profa. Heloisa
%% Segundo Trabalho - Encadeamento para trás em Prolog (SWI-Prolog)
%% Problemas de um time de futebol
%%
%% Aluno: Danilo Djovano Selli Junior - RA 842868
%%
%% COMO USAR
%%   1) Deixe ATIVA (sem '%' no começo) apenas UMA das situações iniciais da
%%      seção 3. As demais ficam comentadas.
%%   2) swipl football_diagnosis.pl
%%   3) ?- diagnostico.     % lista os problemas identificados
%%      ?- explica.         % mostra a árvore de prova de cada problema
%%      ?- problema(P).     % consulta direta (encadeamento para trás)
%% ============================================================================

%% ----------------------------------------------------------------------------
%% 1. DECLARAÇÕES
%% Predicados que dependem da situação inicial são declarados como dynamic para
%% que, ao comentar os fatos de uma situação, a consulta falhe silenciosamente
%% em vez de dar "Unknown procedure" (erro de predicado não definido).
%% ----------------------------------------------------------------------------
:- dynamic jogador/1, tecnico/1, cartao_vermelho/1, faltou_do_treino/1,
           lento/1, discute/2, gols_sofridos/1, gols_feitos/1,
           salarios/1, atritos/1, preparo_fisico/1.
:- discontiguous jogador/1, tecnico/1, cartao_vermelho/1, lento/1,
                 discute/2, gols_sofridos/1, gols_feitos/1, salarios/1,
                 atritos/1, preparo_fisico/1.

%% ----------------------------------------------------------------------------
%% 2. BASE DE CONHECIMENTO (regras 1 a 13, já em forma de cláusula)
%% Constantes da lógica (Ruim, Bom, Raros, ...) viram átomos em minúsculas.
%% ----------------------------------------------------------------------------

% 1) Preparo_fisico(Ruim) -> Problema(Preparo_fisico)
problema(preparo_fisico) :- preparo_fisico(ruim).

% 2) Atritos(Constantes) ^ Situacao_psicologica(Ruim) -> Problema(Equipe_tecnica)
problema(equipe_tecnica) :- atritos(constantes), situacao_psicologica(ruim).

% 3) Preparo_fisico(Bom) ^ Atritos(Raros) ^ Situacao_de_gols(Ruim) -> Problema(Time)
problema(time) :- preparo_fisico(bom), atritos(raros), situacao_de_gols(ruim).

% 4) Atritos(Constantes) ^ Salarios(Atrasados) -> Problema(Insatisfacao_financeira)
problema(insatisfacao_financeira) :- atritos(constantes), salarios(atrasados).

% 5) Preparo_fisico(Bom) ^ Situacao_de_gols(Boa) ^ Salarios(Em_dia) -> Problema(Nenhum)
problema(nenhum) :- preparo_fisico(bom), situacao_de_gols(boa), salarios(em_dia).

% 6) Jogador(x) ^ Tecnico(y) ^ Discute(x,y) -> Atritos(Constantes)
atritos(constantes) :- jogador(X), tecnico(Y), discute(X, Y).

% 7) Jogador(x) ^ Jogador(y) ^ Discute(x,y) -> Atritos(Constantes)
%    (com a condição extra: x e y são jogadores DIFERENTES)
atritos(constantes) :- jogador(X), jogador(Y), X \= Y, discute(X, Y).

% 8) Jogador(x) ^ Suspenso(x) -> Situacao_psicologica(Ruim)
situacao_psicologica(ruim) :- jogador(X), suspenso(X).

% 9) Gols_sofridos(x) ^ Gols_feitos(y) ^ Maior(x,y) -> Situacao_de_gols(Ruim)
situacao_de_gols(ruim) :- gols_sofridos(X), gols_feitos(Y), maior(X, Y).

% 10) Gols_sofridos(x) ^ Gols_feitos(y) ^ ~Maior(x,y) -> Situacao_de_gols(Boa)
%     (negação por falha: \+ Maior(x,y))
situacao_de_gols(boa) :- gols_sofridos(X), gols_feitos(Y), \+ maior(X, Y).

% 11) Cartao_vermelho(x) -> Suspenso(x)
suspenso(X) :- cartao_vermelho(X).

% 12) Jogador(x) ^ Faltou_do_treino(x) -> Preparo_fisico(Ruim)
preparo_fisico(ruim) :- jogador(X), faltou_do_treino(X).

% 13) Jogador(x) ^ Lento(x) -> Preparo_fisico(Ruim)
preparo_fisico(ruim) :- jogador(X), lento(X).

% Predicado auxiliar: Maior(x,y) significa x > y (numérico)
maior(X, Y) :- X > Y.

%% ----------------------------------------------------------------------------
%% 3. SITUAÇÕES INICIAIS ESPECÍFICAS
%% Deixe ativa só UMA por execução. Constantes de Skolem: sk1, sk2, sk3
%% (substituem as variáveis existenciais).
%% ----------------------------------------------------------------------------

%% >>> SITUACAO 1  (esperado: equipe_tecnica e insatisfacao_financeira)
%% Preparo_fisico(Bom), Jogador(Jorge), Cartao_vermelho(Jorge),
%% EXISTE x (Tecnico(x) ^ Discute(Jorge,x)), Gols_sofridos(1), Gols_feitos(2),
%% Salarios(Atrasados)
preparo_fisico(bom).
jogador(jorge).
cartao_vermelho(jorge).
tecnico(sk1).
discute(jorge, sk1).
gols_sofridos(1).
gols_feitos(2).
salarios(atrasados).
%% <<< FIM SITUACAO 1

%% >>> SITUACAO 2  (esperado: preparo_fisico e equipe_tecnica)
%% Jogador(Lucas), Lento(Lucas), EXISTE x (Jogador(x) ^ Cartao_vermelho(x)),
%% EXISTE x,y (Jogador(x) ^ Jogador(y) ^ Discute(x,y)), Gols_sofridos(3), Gols_feitos(5)
% jogador(lucas).
% lento(lucas).
% jogador(sk1).
% cartao_vermelho(sk1).
% jogador(sk2).
% jogador(sk3).
% discute(sk2, sk3).
% gols_sofridos(3).
% gols_feitos(5).
%% <<< FIM SITUACAO 2

%% >>> SITUACAO 3  (esperado: time)
%% Preparo_fisico(Bom), Atritos(Raros), Gols_sofridos(4), Gols_feitos(1)
% preparo_fisico(bom).
% atritos(raros).
% gols_sofridos(4).
% gols_feitos(1).
%% <<< FIM SITUACAO 3

%% >>> SITUACAO 4  (esperado: nenhum)
%% Preparo_fisico(Bom), Gols_sofridos(0), Gols_feitos(2), Salarios(Em_dia)
% preparo_fisico(bom).
% gols_sofridos(0).
% gols_feitos(2).
% salarios(em_dia).
%% <<< FIM SITUACAO 4

%% ----------------------------------------------------------------------------
%% 4. INTERFACE
%% ----------------------------------------------------------------------------

% diagnostico/0: lista (sem repetições) todos os problemas deriváveis.
diagnostico :-
    findall(P, problema(P), Ps0),
    sort(Ps0, Ps),
    (   Ps == []
    ->  writeln('Nenhum problema pode ser derivado da situacao inicial.')
    ;   writeln('Problemas identificados:'),
        forall(member(P, Ps), format('  - ~w~n', [P]))
    ).

% explica/0: para cada problema, mostra UMA árvore de prova (encadeamento
% para trás: o objetivo é reduzido a subobjetivos até chegar nos fatos).
explica :-
    findall(P, problema(P), Ps0),
    sort(Ps0, Ps),
    forall(member(P, Ps),
           (   once(prova(problema(P), Arv)),
               format('~nProva de problema(~w):~n', [P]),
               mostra(Arv, 2)
           )).

% Meta-interpretador simples que devolve a árvore de prova.
prova(true, true) :- !.
prova((A, B), (PA, PB)) :- !, prova(A, PA), prova(B, PB).
prova(\+ G, nao(G)) :- !, \+ G.
prova(G, nativo(G)) :- predicate_property(G, built_in), !, call(G).
prova(G, regra(G, Corpo)) :- clause(G, B), prova(B, Corpo).

mostra(true, _) :- !.
mostra((A, B), N) :- !, mostra(A, N), mostra(B, N).
mostra(regra(G, true), N) :- !, tab(N), format('~w   [fato]~n', [G]).
mostra(regra(G, C), N)    :- !, tab(N), format('~w   [regra]~n', [G]),
                             N1 is N + 4, mostra(C, N1).
mostra(nao(G), N)         :- !, tab(N), format('nao(~w)   [negacao por falha]~n', [G]).
mostra(nativo(G), N)      :- tab(N), format('~w   [predicado embutido]~n', [G]).
