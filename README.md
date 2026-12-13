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
