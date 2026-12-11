# Segmentation et modèles statistiques spécialisés

[Retour au README du dépôt](../README.md) · [Section 7 — Modélisation statistique](../README.md#7-modélisation-statistique--elastic-net)

Le modèle documenté dans le
[README](../README.md#7-modélisation-statistique--elastic-net) est un modèle
**unique**, ajusté sur l'ensemble des 500 photographies et des 50 évaluatrices.
Quatre modèles **spécialisés** ont été ajustés en complément, sur des sous-
populations du même panel. Ce document explique **pourquoi** et **comment** ce
travail a été conduit, et ce que ses sorties autorisent — ou non.

Il porte sur la méthode. Les différences de coefficients entre groupes y sont
utilisées comme illustrations d'une démarche, **pas comme des conclusions sur des
groupes démographiques**.

---

## 1. Objectif

Deux questions, distinctes.

| Question | Ce qu'elle suppose | Ce qu'elle produit |
|---|---|---|
| **Hétérogénéité des préférences** | les mêmes labels ne pèsent pas pareil selon qui note | une comparaison de coefficients entre sous-échantillons |
| **Personnalisation du modèle** | un modèle calé sur un public cible prédit mieux pour ce public | une spécification de modèle adapté, à valider avant tout déploiement |

Le premier point est une observation : est-ce que la dispersion des préférences
entre sous-groupes est assez marquée pour qu'un modèle agrégé masque des
contrastes utiles ? Le second est une intention produit : si oui, un modèle
spécialisé par public cible devient envisageable.

**Aucun de ces modèles spécialisés n'a été déployé en production.** Le modèle de
production de la première version de l'application reste le modèle unique décrit
en section 7.

---

## 2. Les quatre modèles spécialisés

| Modèle | Population retenue | Effectif | Base de la cible |
|---|---|---:|---|
| Origine familiale — White | 17 femmes ayant leurs deux parents blancs | **17** | notes moyennes de ces seules évaluatrices |
| Origine familiale — Latina | 16 femmes ayant leurs deux parents latino-américains | **16** | idem |
| Âge 22–27 | évaluatrices dans cette bande d'âge | non publié | idem |
| Âge 35–45 | évaluatrices dans cette bande d'âge | non publié | idem |

Le panel complet compte 50 évaluatrices. Les deux modèles d'origine familiale
mobilisent donc 17 et 16 participantes, soit 33 des 50 : les 17 restantes n'entrent
dans aucun des deux groupes, la règle de classement exigeant les **deux** parents
dans le groupe retenu.

Aucun modèle équivalent n'a été conduit pour les autres origines familiales
représentées dans le panel : les effectifs de participantes appartenant à ces
groupes, notamment africaine ou asiatique, étaient **insuffisants pour permettre
l'ajustement** d'un modèle lisible. Ce constat d'exclusion fait partie du résultat
méthodologique, et il est aussi important que les contrastes observés ailleurs.

La classification d'origine utilisée lors de l'étude est conservée telle quelle :
les critères d'appartenance aux groupes n'ont pas été modifiés.

---

## 3. Comment les groupes d'âge ont été constitués

C'est le point méthodologique le plus instructif de ce travail.

**Distribution observée.** Âge moyen des 50 évaluatrices : **30,6 ans**. Âge
médian : **29 ans**.

Le réflexe classique aurait été un découpage médian : *moins de 29* / *29 et plus*.
Ce découpage a été écarté, pour une raison simple. Beaucoup de participantes sont
**regroupées autour de 29 ans**, de part et d'autre. Un partage à la médiane
placerait donc dans des groupes distincts des femmes séparées par un an
(28 et 29, par exemple), tout en réunissant dans le même groupe des femmes séparées
de quinze ans (31 et 45, ou 20 et 28). Un tel découpage ne produirait pas deux
populations comparables : il produirait deux populations **indistinctes à
l'intérieur**, ce qui rendrait la comparaison des coefficients ininterprétable.

Deux bandes plus contrastées ont donc été retenues, selon deux critères explicites :

1. **effectif suffisant** dans chaque bande ;
2. **écart d'âge net entre les bandes**, matérialisé par un intervalle non attribué.

D'où **22–27** et **35–45**, avec un creux volontaire entre 28 et 34 ans.

### Ce que ce choix coûte

| Effet | Conséquence |
|---|---|
| Réduction des effectifs | chaque modèle est ajusté sur une fraction des 50 évaluatrices, donc sur beaucoup moins de notes |
| Perte d'observations | les participantes des âges intermédiaires ne contribuent à aucun des deux modèles |
| Incertitude accrue | les coefficients deviennent moins stables : leur valeur peut bouger sensiblement quand de nouvelles participantes sont ajoutées |
| Frontière arbitraire | deux femmes de 27 et 28 ans se retrouvent dans des situations différentes, l'une dans un groupe, l'autre dans aucun |

Le creux 28–34 est un **compromis assumé** : il sacrifie des observations et de la
puissance statistique pour obtenir deux groupes réellement séparés. C'est un choix
de conception, pas une propriété des données.

---

## 4. Lecture exploratoire : deux contrastes

Les valeurs ci-dessous sont des **variations relatives** au score de référence du
modèle, calculées comme décrit dans
[statistical-interpretation.md](statistical-interpretation.md#2-du-coefficient-à-la-variation-relative).
Elles sont données pour montrer ce qu'une segmentation révèle, non pour établir un
fait sur les femmes de ces âges.

| Label | 22–27 ans | 35–45 ans |
|---|---:|---:|
| Rire | **+0,13 %** | **+14,71 %** |
| Sourire avec les dents | **+1,51 %** | **+8,36 %** |

Le contraste est net sur le rire : quasi nul dans le premier groupe, nettement
positif dans le second. Deux lectures sont possibles, et les données ne permettent
pas de les départager :

- une **différence de préférence** réelle entre ces tranches d'âge ;
- une **différence d'estimation**, due à la petite taille de chaque groupe, à la
  répartition inégale des photographies riantes entre les évaluatrices, ou aux
  deux.

C'est précisément pour cette raison que ces chiffres sont présentés comme
**exploratoires**. Un contraste de cette ampleur, estimé sur une fraction du panel
et sur des labels portés par une minorité de photographies, ne peut pas être
attribué à la population représentée sans hypothèse supplémentaire.

---

## 5. Limites propres à ce travail

- **Aucun test de significativité.** Aucun écart entre coefficients n'a été testé.
  Les écarts observés sont descriptifs.
- **Aucune généralisation.** Le panel de 50 évaluatrices, dont environ 80 %
  américaines et 20 % canadiennes, n'est pas représentatif des populations
  d'âges ou d'origines correspondantes. Rien ici ne s'étend à une population.
- **Aucun déploiement.** Ces modèles n'alimentent aucune interface de
  l'application.
- **Comparaisons multiples.** Chaque modèle compare des dizaines de labels deux à
  deux. Même en l'absence de différence réelle, quelques contrastes marqués
  apparaissent mécaniquement. Aucun contrôle du risque de première espèce n'a été
  appliqué.
- **Non-équilibrage du plan de collecte.** Les évaluatrices n'ont pas toutes noté
  les mêmes photographies
  ([section 4](../README.md#4-collecte-des-données-et-contrôle-qualité)). Deux
  sous-groupes peuvent donc différer moins par leurs préférences que par le
  **sous-ensemble de photographies** qu'ils ont en commun. Ce point n'a pas été
  corrigé.

---

## 6. Comment la même question aurait pu être traitée rigoureusement

La segmentation par ajustement de modèles séparés est la voie la plus intuitive,
et la moins économe en données. Trois approches alternatives, non mises en œuvre
dans ce projet, répondent mieux à la question posée.

| Approche | Principe | Ce qu'elle apporte |
|---|---|---|
| **Termes d'interaction** | un seul modèle, avec `label × groupe` comme variables | compare les pentes sans diviser l'échantillon ; les effectifs restent communs |
| **Modèle mixte** | effets fixes communs + pentes aléatoires par évaluatrice | laisse chaque évaluatrice avoir son niveau de base et sa sensibilité, sans exiger un effectif par groupe |
| **Rééchantillonnage** | intervalles bootstrap sur la différence de deux coefficients | remplace un test non conduit par une mesure explicite de l'incertitude |

Les modèles mixtes sont d'ailleurs déjà utilisés dans ce projet, mais pour un autre
objet : l'étude expérimentale comparant jugement humain et LLM
([section 3](../README.md#3-étude-expérimentale--comparaison-des-perceptions-humaines-et-des-évaluations-llm)) repose
sur une standardisation par scores Z et sur des modèles mixtes, précisément parce
que les évaluatrices ne notent pas toutes les mêmes photographies.

Le contraste est instructif : la bonne réponse méthodologique à l'hétérogénéité
des évaluateurs était déjà connue du projet. Elle n'a pas été appliquée à la
segmentation, dont l'objectif était alors **illustratif** — identifier des écarts
plausibles et dignes d'investigation — plutôt qu'**estimatif**.

---

## 7. Ce que ce travail a malgré tout apporté

1. **Une preuve de concept de faisabilité.** Ajuster un modèle sur un
   sous-échantillon de 16 ou 17 évaluatrices est techniquement possible avec la
   même chaîne `glmnet` : la procédure de personnalisation par public cible ne
   bute sur aucun obstacle d'implémentation.
2. **Une confirmation du coût statistique.** Réduire le panel à 16 ou 17
   participantes rend les coefficients moins stables et les contrastes plus
   difficiles à distinguer du bruit. Cette observation borne ce qu'une démarche de
   personnalisation peut promettre : il faut un volume de notes propre au public
   cible pour que la spécialisation signifie quelque chose. Aucun seuil
   d'effectif en dessous duquel la spécialisation deviendrait inutilisable n'est
   établi ici : une telle valeur dépendrait du nombre de labels, de leur
   fréquence et de la variance résiduelle, et ne se décrète pas.
3. **Une question laissée ouverte.** L'hétérogénéité observée sur certains labels
   est-elle réelle ? Y répondre suppose un panel plus large, un plan de collecte
   équilibré entre photographies, et l'une des trois approches de la section 6.

---

## Pour aller plus loin

- [Développement du modèle statistique](model-development.md)
- [Interprétation statistique des coefficients](statistical-interpretation.md)
- [Démonstration reproductible en R](../examples/README.md)
