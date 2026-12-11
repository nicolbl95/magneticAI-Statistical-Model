# Développement du modèle statistique — de l'estimation séquentielle à l'estimation conjointe

[Retour au README du dépôt](../README.md) · [Section 8 — Modélisation statistique](../README.md#8-modélisation-statistique--elastic-net)

Ce document détaille une évolution de l'architecture statistique que le
[README](../README.md) ne fait qu'évoquer : le passage d'une **estimation
séquentielle en deux modèles** à une **estimation conjointe en un seul modèle**.
Il explique le principe de la résidualisation, ce qui distingue les deux
approches, et pourquoi la seconde a été retenue.

**Périmètre.** Les chiffres de production du modèle retenu — V1 — restent ceux
de la [section 8 du README](../README.md#8-modélisation-statistique--elastic-net).
Ce document ne publie **aucun résultat comparatif** entre les deux architectures :
les sorties de l'architecture séquentielle ne sont pas diffusables, et aucune
valeur de RMSE, de R² ou de coefficient ne lui est attribuée ici.

---

## 1. Les deux architectures

![Évolution de l'architecture statistique](../assets/diagrams/model-architecture-evolution.svg)

| | Architecture séquentielle (expérimentale) | Architecture conjointe (retenue) |
|---|---|---|
| Nombre de modèles | 2, entraînés l'un après l'autre | 1 |
| Cible du modèle | Notes agrégées, puis résidus | Notes agrégées |
| Variables | Liste fixe au modèle 1, liste changeable au modèle 2 | Toutes les variables ensemble |
| `alpha` | 0,5 pour les deux modèles | 0,055 |
| Sortie | Somme des deux prédictions | Prédiction unique |
| Statut | Expérimentation, non déployée | Modèle de production de la première version de l'application |

**Origine des effectifs cités.** Les deux listes de variables — **34 variables
catégorielles** dans la première liste, **61 variables d'entrée** dans la version
finale, **avant encodage one-hot** — ainsi que le `alpha = 0,5` des deux étapes
sont issus du code historique R de cette expérimentation. Ce code n'est pas
publié dans ce dépôt et n'était pas disponible dans l'environnement où ce
document a été rédigé : ces trois valeurs sont rapportées telles quelles, **sans
avoir pu être revérifiées ici**. Le chiffre de 61 variables est cohérent avec la
mention d'« une soixantaine de variables catégorielles issues de la
labellisation » présente dans les documents internes du projet, mais cette
cohérence ne vaut pas vérification.

Pour mémoire, l'encodage one-hot de ces variables produit les **344 variables
candidates** de la V1 documentées en section 8.

---

## 2. Le principe de la résidualisation

La résidualisation consiste à faire estimer par un second modèle ce que le
premier n'a pas expliqué. Notons $y_i$ la note moyenne de la photographie $i$,
$X_i^{f}$ le bloc de variables fixes et $X_i^{c}$ le bloc de variables
changeables.

**Étape 1 — modèle sur les variables fixes.**

$$\hat{y}^{(1)}_i = \hat{\beta}^{f}_0 + X_i^{f}\hat{\beta}^{f}$$

**Étape 2 — calcul des résidus.**

$$r_i = y_i - \hat{y}^{(1)}_i$$

Le résidu $r_i$ est la part de la note que les variables fixes n'expliquent pas.

**Étape 3 — modèle sur les variables changeables, avec les résidus pour cible.**

$$\hat{r}_i = \hat{\beta}^{c}_0 + X_i^{c}\hat{\beta}^{c}$$

**Reconstruction de la prédiction.**

$$\hat{y}_i = \hat{y}^{(1)}_i + \hat{r}_i$$

L'intention est claire : isoler d'abord ce qui dépend de l'apparence immuable du
sujet, puis mesurer ce que la mise en scène — cadrage, lumière, tenue,
arrière-plan — ajoute à ce niveau de base. Le message produit associé est direct :
« voici ce que la photographie peut gagner, toutes choses par ailleurs ».

---

## 3. Ce que l'estimation séquentielle change réellement

Les deux architectures utilisent le même estimateur, le même type de variables et
un même objectif de prédiction. Elles diffèrent sur trois points structurels.

| Dimension | Séquentiel | Conjoint |
|---|---|---|
| **Cible du second modèle** | une grandeur estimée, non observée | la note moyenne observée |
| **Séparation fixes / changeables** | une contrainte d'estimation | conservée, mais comme couche de **restitution produit** |
| **Lecture des contributions** | répartie sur deux modèles, donc sur deux constantes et deux régularisations | une seule somme, lisible ligne à ligne |
| **Choix de lambda** | deux sélections indépendantes, la seconde sur les résidus | une sélection unique sur la cible |

Le dernier point est le plus subtil. Dans une estimation conjointe, la validation
croisée arbitre **entre** les blocs : un label changeable n'est conservé que s'il
apporte quelque chose une fois les variables fixes déjà en place. Dans une
estimation séquentielle, cet arbitrage est remplacé par une décision
d'architecture prise avant l'estimation : le bloc changeable n'a pas le droit
d'expliquer une part de la note que le bloc fixe a déjà captée, même si cette
part lui revenait statistiquement.

---

## 4. Limites de la première approche

Cinq limites, de portée inégale.

1. **Biais de variables omises.** Les variables fixes et changeables ne sont pas
   indépendantes : un portrait professionnel est plus souvent cadré d'une certaine
   manière, éclairé d'une certaine façon, porté par un certain type de tenue.
   Quand le modèle 1 ajuste les seules variables fixes, il attribue à celles-ci la
   part de variance que les variables changeables corrélées expliqueraient aussi.
   Les résidus sont donc **déjà amputés** d'une fraction de l'effet changeable, et
   le modèle 2 estime une cible déformée. C'est le problème central, pas un détail.
2. **L'erreur de l'étape 1 se propage.** $\hat{y}^{(1)}$ n'est pas $y$ : le résidu
   $r_i$ mélange la part non expliquée de la note et l'erreur d'estimation du
   premier modèle. Le second modèle apprend sur un signal bruité par un autre
   estimateur.
3. **L'incertitude n'est pas reportée.** Les statistiques du second modèle — et
   a fortiori toute lecture de ses coefficients — ignorent que sa cible est elle-même
   estimée. Un intervalle construit au second étage ne couvre pas l'incertitude du
   premier. Ce point est aggravé par la régularisation, dont le biais n'est jamais
   corrigé par les sorties de `glmnet`.
4. **Double réduction des coefficients.** Avec `alpha = 0,5` à chaque étape, la
   pénalité est
   appliquée deux fois, sur deux cibles différentes. La réduction des coefficients
   ne correspond plus à un seul compromis biais / variance identifié par une seule
   validation croisée.
5. **Complexification de l'interprétation des contributions.** L'application affiche
   des facteurs favorables et défavorables, c'est-à-dire une décomposition de la
   prédiction.
   Avec deux constantes, deux jeux de coefficients et deux régularisations, cette
   décomposition devient plus difficile à justifier : la contribution d'un label
   changeable dépend de ce que le modèle 1 a retenu, et non plus seulement de son
   propre coefficient.

La limite n° 1 est celle qui a motivé le changement. Les autres en sont des
conséquences.

---

## 5. Pourquoi l'estimation conjointe a été retenue

Une seule régression pénalisée sur l'ensemble des variables encodées répond
directement aux points ci-dessus : la cible reste la note observée, l'arbitrage
entre variables fixes et changeables est fait par l'estimateur et la validation
croisée plutôt que par l'architecture, une seule sélection de lambda gouverne tout
le modèle, et la prédiction reste une somme unique dont chaque terme est
affichable.

Le **coût** de ce choix est la perte de la garantie structurelle initiale : rien
n'interdit plus à un label fixe de capter une part importante de la variance, et
la part « marge contrôlable » ne se lit plus dans la construction du modèle. Elle
se lit dans la restitution, en distinguant les variables que l'utilisateur peut
modifier de celles qu'il ne peut pas — distinction qui existait déjà dans la
taxonomie des labels (voir
[section 5 du README](../README.md#5-découverte-et-construction-des-labels--feature-engineering)).

Le passage de l'une à l'autre n'est donc pas un réglage : c'est un changement de
ce que la séparation fixes / changeables est censée garantir. Elle cesse d'être
une **contrainte d'estimation** pour devenir une **couche de lecture**.

---

## 6. Ce que la démonstration R reproduit

La [démonstration reproductible](../examples/README.md) met en œuvre
l'architecture **conjointe** : un seul `cv.glmnet`, `alpha = 0,055`, toutes les
variables indicatrices — y compris deux termes d'interaction — dans la même
matrice, avec la cible observée pour seule grandeur à expliquer. L'architecture
séquentielle n'y est pas implémentée, et aucune simulation comparative n'est
proposée : elle aurait ajouté une comparaison que les données historiques ne
permettent pas de documenter.

---

## 7. Ce qui n'est pas publié ici

- le code historique de l'architecture séquentielle ;
- ses métriques d'ajustement, ses valeurs de lambda et ses coefficients ;
- toute comparaison chiffrée entre les deux architectures ;
- la liste complète des 34 et 61 variables.

Les formules de la section 2 sont des écritures générales de la résidualisation ;
les analyses des sections 3 et 4 relèvent des propriétés statistiques des
estimateurs pénalisés. **Aucune valeur chiffrée de ce document ne provient d'un
calcul sur les données du projet.**

---

## Pour aller plus loin

- [Interprétation statistique des coefficients](statistical-interpretation.md)
- [Segmentation et modèles spécialisés](statistical-segmentation.md)
- [Démonstration reproductible en R](../examples/README.md)
