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

## T3: Decision tree on Car Evaluation

[`decision_tree_car_evaluation.ipynb`](t3-decision-tree/decision_tree_car_evaluation.ipynb)

A decision tree (supervised classification) on the [Car Evaluation](https://archive.ics.uci.edu/dataset/19/car+evaluation) dataset from UCI: 1,728 cars described by 6 nominal attributes (`buying`, `maint`, `doors`, `persons`, `lug_boot`, `safety`), with 4 classes: `unacc` (1,210), `acc` (384), `good` (69) and `vgood` (65). The classes are unbalanced, so the evaluation looks at each class and not only at accuracy.

Steps: read the CSV with `pandas`, split `X` and `y`, turn the nominal attributes into binary columns, split into train and test, train the tree with `criterion='entropy'`, plot it, predict the test set and evaluate with the metrics computed one by one.

```python
X_bin = pd.get_dummies(X).astype(int)            # 6 nominal columns -> 21 binary columns

X_train, X_test, y_train, y_test = train_test_split(
    X_bin, y, test_size=0.30, random_state=42, stratify=y)   # 1,209 train / 519 test

arvore = DecisionTreeClassifier(criterion='entropy', random_state=42)
arvore.fit(X_train, y_train)                     # depth 13, 68 leaves

prec = precision_score(y_test, y_pred, labels=classes, average=None, zero_division=0)
rec  = recall_score(y_test, y_pred, labels=classes, average=None, zero_division=0)
f1   = f1_score(y_test, y_pred, labels=classes, average=None, zero_division=0)
```

**Results** (test set, 519 cars): accuracy **98.46%** (511 correct, 8 errors). All 8 errors involve the `acc` class.

| Class | Precision | Recall | F-measure | Cars in the test set |
|---|---|---|---|---|
| unacc | 0.9972 | 0.9862 | 0.9917 | 363 |
| acc | 0.9573 | 0.9739 | 0.9655 | 115 |
| good | 0.9130 | 1.0000 | 0.9545 | 21 |
| vgood | 1.0000 | 1.0000 | 1.0000 | 20 |
| macro average | 0.9669 | 0.9900 | 0.9779 | |

![First levels of the decision tree](t3-decision-tree/images/tree_top_levels.png)

The full tree is too large to read, so the figure shows the first 3 levels. The root tests `safety_low`: cars with low safety (409 in the training set) are always `unacc`. Each box shows the test, the entropy, the number of cars and how many there are of each class. Columns are binary, so `<= 0.5` means the car does not have that value.

![Confusion matrix on the test set](t3-decision-tree/images/confusion_matrix.png)

Rows are the real class and columns the predicted class. The 8 errors are 5 `unacc` predicted as `acc`, 1 `acc` predicted as `unacc` and 2 `acc` predicted as `good`.

## T4: K-Means and the elbow method on Wine

[`kmeans_elbow_wine.ipynb`](t4-kmeans-elbow/kmeans_elbow_wine.ipynb)

K-Means clustering on the [Wine](https://archive.ics.uci.edu/dataset/109/wine) dataset from UCI: 178 wines from 3 cultivars, described by 13 chemical measurements. The class column is removed before clustering and only used afterwards, to check the result (external validation). The attributes are scaled to [0, 1] with `MinMaxScaler`, because K-Means uses distances and `proline` (hundreds to thousands) would otherwise dominate `hue` (about 1). `get_dummies` is applied too, but Wine has no nominal attributes, so it changes nothing.

1. K-Means with k = 3 (the number of classes), validated with **ARI** and **AMI**.
2. K-Means for every k from 2 to 15.
3. For each k, the sum of squared distances (`inertia_`) and the **silhouette**.
4. Pick k with the elbow of the inertia curve and the peak of the silhouette.

```python
kmeans = KMeans(n_clusters=3, n_init=50, random_state=42).fit(X_norm)
ari = adjusted_rand_score(y, kmeans.labels_)
ami = adjusted_mutual_info_score(y, kmeans.labels_)

modelos = {}
for k in range(2, 16):
    modelos[k] = KMeans(n_clusters=k, n_init=50, random_state=42).fit(X_norm)

inertias  = [modelos[k].inertia_ for k in modelos]
silhuetas = [silhouette_score(X_norm, modelos[k].labels_) for k in modelos]
```

**Results**

- With k = 3: **ARI = 0.8685** and **AMI = 0.8514**, so the clusters are close to the real cultivars (1 is identical, about 0 is random).
- Real class (rows) against the cluster found (columns): classes 1 and 3 each fall into a single cluster, and 8 of the 71 wines of class 2 end up in other clusters.

| Class | Cluster 0 | Cluster 1 | Cluster 2 |
|---|---|---|---|
| 1 | 0 | 0 | 59 |
| 2 | 63 | 6 | 2 |
| 3 | 0 | 48 | 0 |

- **Elbow at k = 3:** the inertia falls by 15.58 from k = 2 to k = 3 and only by 4.18 from k = 3 to k = 4.
- **Silhouette peak at k = 3** (0.3013). k = 2 is almost tied (0.2987), and the values are low overall, so the clusters overlap somewhat.

![Elbow method: inertia for each k](t4-kmeans-elbow/images/elbow.png)

![Silhouette for each k](t4-kmeans-elbow/images/silhouette.png)
