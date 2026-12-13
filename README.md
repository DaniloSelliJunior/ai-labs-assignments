# ai-labs-assignments

Programming assignments for an Artificial Intelligence course: Python notebooks and Prolog.

| Assignment | Topic | Language |
|------------|-------|----------|
| [T1](t1-tsp-genetic-algorithm/) | Genetic algorithm for the Traveling Salesman Problem: permutation encoding, tournament selection, order crossover (OX), inversion mutation, elitism, and a brute-force check | Python (Jupyter) |
| [T2](t2-backward-chaining-prolog/) | Backward chaining in Prolog: a rule base that diagnoses the problems of a football team from an initial situation, with a meta-interpreter that prints the proof tree | Prolog (SWI-Prolog) |
| [T3](t3-decision-tree/) | Decision tree (entropy criterion) on the Car Evaluation dataset: one-hot encoding of nominal attributes, tree plot, and evaluation with confusion matrix, accuracy, precision, recall and F-measure | Python (Jupyter) |
| [T4](t4-kmeans-elbow/) | K-Means clustering with the elbow method on the Wine dataset: MinMax normalization, external validation with ARI and AMI, and choosing the number of clusters with inertia and silhouette | Python (Jupyter) |

Each assignment lives in its own folder, with the notebook (or Prolog file) and an `images/` folder with the figures used below. Every section here gives a short summary, the core of the code and the main results.

## Running the code

- **Python notebooks (T1, T3, T4):** Python 3 with `pandas`, `numpy`, `matplotlib` and `scikit-learn` (T1 only needs `matplotlib`). Open them in Jupyter or Google Colab and run all cells. T3 and T4 read their CSV from a public URL, so they need an internet connection.
- **Prolog (T2):** [SWI-Prolog](https://www.swi-prolog.org/). Run `swipl football_diagnosis.pl` from the `t2-backward-chaining-prolog/` folder.

## T1: Genetic algorithm for the TSP

[`tsp_genetic_algorithm.ipynb`](t1-tsp-genetic-algorithm/tsp_genetic_algorithm.ipynb)

A genetic algorithm that looks for a short round trip through 10 cities with random symmetric distances. City 0 is always the start and the end, so a solution is just a permutation of cities 1 to 9. The result is checked against a brute-force search over all 9! = 362,880 routes.

| Element | Choice |
|---|---|
| Individual | permutation of cities `1..n-1` (the route is `[0] + individual + [0]`) |
| Fitness | `1 / total distance` |
| Selection | tournament, k = 3 |
| Crossover | OX (order crossover), rate 90% |
| Mutation | inversion of a segment, rate 20% |
| Elitism | the 2 best individuals pass to the next generation |
| Run | population 100, 200 generations |

The two operators that keep every route valid (no repeated or missing cities):

```python
def cruzamento_ox(p1, p2):
    n = len(p1)
    a, b = sorted(random.sample(range(n), 2))
    filho = [None] * n
    filho[a:b + 1] = p1[a:b + 1]                    # 1) segment inherited from parent 1
    usados = set(filho[a:b + 1])
    restantes = [c for c in p2 if c not in usados]  # 2) remaining cities, in parent 2's order
    pos = 0
    for i in range(n):
        if filho[i] is None:
            filho[i] = restantes[pos]
            pos += 1
    return filho

def mutacao_inversao(ind):
    a, b = sorted(random.sample(range(len(ind)), 2))
    ind[a:b + 1] = reversed(ind[a:b + 1])
    return ind
```

**Results**

- With seed 42, the best route found is `0 -> 4 -> 1 -> 6 -> 3 -> 5 -> 9 -> 8 -> 7 -> 2 -> 0`, with total distance **170**, the same as the brute-force optimum. It evaluates at most 100 x 200 = 20,000 routes instead of 362,880.
- On an 8-city example matrix the algorithm also reaches the optimum (371).
- Over 30 runs with different seeds it found the optimum in 18 runs with elitism and 21 without. The difference is too small to conclude anything, so the algorithm does not guarantee the optimum, but it gets close fast. Losing diversity in the population is the main limit.

![Convergence of the genetic algorithm](t1-tsp-genetic-algorithm/images/convergence.png)

The average distance of the population drops quickly in the first generations and then stays close to the best, which never gets worse because the best individual found so far is kept.

![Best route found](t1-tsp-genetic-algorithm/images/best_route.png)

The cities are drawn on a circle only for display. The distances are random, not coordinates, so arrows may cross without the route being bad.

![Best distance in 30 runs, with and without elitism](t1-tsp-genetic-algorithm/images/elitism_boxplot.png)

## T2: Backward chaining in Prolog

[`football_diagnosis.pl`](t2-backward-chaining-prolog/football_diagnosis.pl)

A rule base (13 rules written as Prolog clauses) that diagnoses the problems of a football team from an initial situation: physical condition, tension between players and coaches, goals scored and conceded, late salaries and so on. Prolog answers a query by backward chaining: it reduces the goal to sub-goals until it reaches facts.

Some of the rules:

```prolog
% Constant friction and a bad psychological state -> problem with the coaching staff
problema(equipe_tecnica) :- atritos(constantes), situacao_psicologica(ruim).

% A player arguing with a coach, or two different players arguing -> constant friction
atritos(constantes) :- jogador(X), tecnico(Y), discute(X, Y).
atritos(constantes) :- jogador(X), jogador(Y), X \= Y, discute(X, Y).

% A red card means suspended, and a suspended player means a bad psychological state
suspenso(X) :- cartao_vermelho(X).
situacao_psicologica(ruim) :- jogador(X), suspenso(X).
```

The file also has a small meta-interpreter that builds a **proof tree**, so the program can show why each problem was derived:

```prolog
prova(true, true) :- !.
prova((A, B), (PA, PB)) :- !, prova(A, PA), prova(B, PB).
prova(\+ G, nao(G)) :- !, \+ G.
prova(G, nativo(G)) :- predicate_property(G, built_in), !, call(G).
prova(G, regra(G, Corpo)) :- clause(G, B), prova(B, Corpo).
```

**How to use**

```
$ swipl football_diagnosis.pl
?- diagnostico.     % lists the problems found
?- explica.         % prints a proof tree for each problem
?- problema(P).     % direct query (backward chaining)
```

The file has four initial situations; keep only one active (uncommented) at a time. The expected result of each one, as annotated in the source:

| Situation | Facts (summary) | Problems derived |
|---|---|---|
| 1 (active by default) | a player with a red card who argues with a coach, salaries late | `equipe_tecnica`, `insatisfacao_financeira` |
| 2 | a slow player, a red card, two players arguing | `preparo_fisico`, `equipe_tecnica` |
| 3 | good physical condition, rare friction, 4 goals conceded and 1 scored | `time` |
| 4 | good physical condition, 0 goals conceded and 2 scored, salaries on time | `nenhum` |
