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
