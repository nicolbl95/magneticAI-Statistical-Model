# Interprétation statistique des coefficients

[Retour au README du dépôt](../README.md) · [Section 10 — Résultats statistiques et interprétabilité](../README.md#10-résultats-statistiques-et-interprétabilité)

Le [README](../README.md) explique comment lire un coefficient
([section 10](../README.md#10-résultats-statistiques-et-interprétabilité)) et
comment les effectifs interviennent dans leur ajustement
([section 9](../README.md#9-ajustement-des-coefficients-selon-les-effectifs)).
Ce document prolonge cette lecture sur quatre points : les transformations
d'échelle, la conversion des coefficients en variations relatives, la différence
entre importance individuelle et importance cumulée, et le biais de granularité
qui pèse sur la représentation des variables.

Les valeurs numériques citées proviennent des documents internes du projet. Elles
ne sont pas issues de la [démonstration R](../examples/README.md), dont les
résultats appartiennent à un jeu synthétique.

---

## 1. Trois opérations, trois objets distincts

Le projet manipule plusieurs mises à l'échelle. Elles sont souvent confondues,
alors qu'elles n'opèrent pas au même moment et pas sur le même objet.

| Opération | Formule | S'applique à | Publié ? |
|---|---|---|---|
| **Normalisation 1–5 → 0–5** | $y_{\text{trans}} = \dfrac{y - 1}{4} \times 5$ | une note moyenne | oui, documentée ci-dessous |
| **Centrage des notes** | non reproduite | les notes moyennes | **formule non disponible** |
| **Coefficient applicatif** | coefficient ajusté × 5 | un coefficient | principe documenté, [section 9](../README.md#9-ajustement-des-coefficients-selon-les-effectifs) |
| **Score affiché 1–10** | non reproduite | la prédiction du modèle | **formule non publiée** |

### La normalisation 1–5 → 0–5

La plateforme de collecte imposait une note minimale de **1**, non de **0**. Un
score de 1 est donc un plancher gratuit : une photographie obtient 1 point sans
mérite. Pour ramener la note sur une échelle partant vraiment de zéro, le rapport
de résultats procède en trois temps.

| Étape | Calcul | Valeur pour la moyenne globale |
|---|---|---|
| 1. Retirer le plancher | $2{,}67 - 1$ | **1,67** point gagné sur 4 possibles |
| 2. Position dans l'intervalle | $1{,}67 / 4$ | **41,75 %** |
| 3. Reporter sur 5 points | $5 \times 0{,}4175$ | **2,0875**, arrondi à **2,09** |

Le rapport documente cette moyenne globale de **2,67 / 5** sur les 19 516
évaluations, avec une photographie la mieux notée à **4,18** et la moins bien
notée à **1,24**. Sur l'échelle normalisée, la moyenne de 2,67 devient donc
**2,09 / 5**, sous le point neutre de 2,5.

> **Le mot « percentile » n'est pas un percentile.** L'étape 2 est nommée
> *Determine Percentile* dans le rapport. Il s'agit d'un **ratio de position dans
> un intervalle** : $1{,}67 / 4$, soit la part de la plage effectivement obtenue.
> Un percentile statistique compare une valeur à une distribution
> d'observations ; ce calcul ne compare rien de tel et ne doit pas être lu comme
> « 41,75 % des photographies sont en dessous ».

### Le centrage des notes

Les documents internes décrivent les données utilisées comme des
*« mean-centered average ratings »* — des notes moyennes centrées. **La formule
exacte de ce centrage n'est pas disponible** : ni la grandeur centrée (moyenne
par évaluatrice, par photographie, globale), ni la valeur retranchée, ni le
moment où l'opération est appliquée. Aucune formule de substitution n'est
proposée ici, et aucune des valeurs de ce document ne prétend la reproduire.

### Le score affiché sur 10

Le passage de la sortie du modèle à l'échelle d'affichage 1–10 relève de
l'implémentation produit ; sa formule complète n'est pas publiée
([section 12](../README.md#12-présentation-des-applications)). Il ne doit être
confondu **ni** avec la normalisation 1–5 → 0–5, qui s'applique aux notes
humaines, **ni** avec le facteur 5 appliqué aux coefficients applicatifs.

---

## 2. Du coefficient à la variation relative

Les rapports internes n'affichent pas les seuls coefficients : chaque coefficient
est accompagné d'un pourcentage.

$$\text{Variation relative}_j = \frac{\beta_j}{\beta_0} \times 100$$

$\beta_0$ désigne la **valeur de référence du score dans le modèle**, soit
**2,5 sur l'échelle normalisée de 0 à 5** — le point neutre de cette échelle. Le
pourcentage mesure donc l'ampleur d'un coefficient **relativement à ce niveau de
base**.

Le tableau ci-dessous reproduit cinq lignes documentées ; la colonne de droite
vérifie la formule.

| Label | Coefficient $\beta_j$ | Variation publiée | $\beta_j / 2{,}5 \times 100$ |
|---|---:|---:|---:|
| Rire | +0,21 | +8,4 % | +8,4 % |
| Sourire avec les dents | +0,1379 | +5,5 % | +5,52 % |
| Photo professionnelle | +0,1292 | +5,2 % | +5,17 % |
| Veste habillée | +0,2021 | +8,1 % | +8,08 % |
| Expression menaçante | −0,54 | −21,6 % | −21,6 % |

Les coefficients publiés dans les rapports internes sont arrondis à deux
décimales ; les pourcentages correspondent au rapport exact.

> **Ce que ces pourcentages ne sont pas.** Ils ne représentent **aucune variation
> de probabilité de like ou de swipe**. Aucun comportement réel n'a été mesuré
> dans ce projet ([section 2](../README.md#2-problématique-scientifique)). Un
> pourcentage de variation relative est un **rapport de grandeurs dans le
> modèle** : il dit de combien la prédiction bouge par rapport à la référence, pas
> de combien une probabilité change dans la réalité.

---

## 3. Importance individuelle et importance cumulée des caractéristiques

### Quatre grandeurs à distinguer

| Grandeur | Définition | Ce qu'elle mesure |
|---|---|---|
| **Coefficient individuel** $\beta_j$ | sortie de l'étape d'estimation, puis d'ajustement | l'écart de note associé au label, toutes choses égales par ailleurs |
| **Fréquence du label** $n_j$ | nombre de photographies du jeu portant ce label | à quel point le trait est rencontré |
| **Importance cumulée** $I_j$ | $\lvert \beta_j \rvert \times n_j$ | le poids **total** du label dans le corpus |
| **Coefficient ajusté** | coefficient atténué selon l'effectif ([section 9](../README.md#9-ajustement-des-coefficients-selon-les-effectifs)) | le coefficient retenu pour le scoring, après correction de rareté |

Un coefficient élevé répond à la question « si ce label apparaît, de combien la
note bouge ? ». Une importance cumulée répond à une autre question : « sur
l'ensemble des photographies, combien de poids ce label représente-t-il ? ». Un
label rare à fort coefficient et un label courant à coefficient modéré peuvent
peser très différemment selon la question posée.

### Cinq exemples

| Label | $\beta_j$ | $n_j$ | $I_j = \lvert \beta_j \rvert \times n_j$ |
|---|---:|---:|---:|
| Sourire avec les dents | 0,1379 | 92 | **12,69** |
| Photo professionnelle | 0,1292 | 54 | **6,98** |
| Veste habillée | 0,2021 | 15 | **3,03** |
| Présence d'un chien | 0,2465 | 7 | **1,73** |
| Indice de profession de pilote | 0,6864 | 2 | **1,37** |

Les produits sont vérifiables : $0{,}1379 \times 92 = 12{,}6868$ ;
$0{,}1292 \times 54 = 6{,}9768$ ; $0{,}2021 \times 15 = 3{,}0315$ ;
$0{,}2465 \times 7 = 1{,}7255$ ; $0{,}6864 \times 2 = 1{,}3728$.

**Ce que la table montre.** L'indice de profession de pilote porte le
coefficient le plus élevé des cinq — **5 fois celui du sourire avec les dents** —
et il arrive **dernier** en importance cumulée, parce que deux photographies
seulement le portent. Inversement, le sourire avec les dents, dont le coefficient
est le plus faible, domine largement le classement parce que 92 photographies le
présentent. Un trait fréquent à effet modèle peut donc dépasser un trait rare à
effet fort : **l'ordre des coefficients n'est pas l'ordre des impacts observés
dans le corpus**.

C'est cette lecture qui a servi, dans les rapports internes, à hiérarchiser les
conseils produits : privilégier ce qui est à la fois bénéfique et communément
absent plutôt que spectaculaire et rare.

### Portée et limites de l'indicateur

$I_j$ est un **indicateur descriptif**, pas une décomposition formelle de la
variance expliquée. Quatre réserves :

- **Il n'est pas additif.** La somme des $I_j$ ne reconstitue pas la variance de
  la cible. Les variables sont corrélées entre elles, et la variance expliquée
  n'est pas répartissable terme à terme dans un modèle pénalisé.
- **Il mélange deux objets.** Un coefficient est une grandeur estimée sur
  l'échelle de la note ; un effectif est un décompte dans le corpus. Leur produit
  n'a pas d'unité statistique standard.
- **Il dépend du jeu.** Les $n_j$ sont des propriétés du corpus de 500
  photographies. Un label rare ici peut être courant dans un autre échantillon,
  et son importance cumulée changerait sans que son coefficient change.
- **Il ignore l'incertitude.** Un $I_j$ élevé ne dit rien de la stabilité de
  l'estimation, et un $I_j$ faible ne dit pas qu'un label est sans effet — un
  label rare peut être décisif dans les cas où il apparaît.

La table ci-dessus reste, comme le graphique de la
[section 10](../README.md#10-résultats-statistiques-et-interprétabilité), un
**extrait** : cinq labels choisis pour illustrer la distinction, pas un
classement exhaustif des variables les plus influentes.

---

## 4. Biais de granularité et représentation des variables

### L'asymétrie de la découverte des labels

La construction du vocabulaire de labels n'a pas été menée avec la même
attention pour toutes les familles. Les variables **changeables** — arrière-plan,
tenue, pose, expression, cadrage — ont reçu un travail de découpage plus fin que
les variables **fixes**, pour une raison pratique : ce sont les seules sur
lesquelles un utilisateur peut agir, donc les seules dont la finesse se traduit en
recommandation. Le nombre de variables par famille résulte de cette
orientation, et non d'une mesure de leur importance.

Cette asymétrie a une conséquence directe sur les indicateurs de la section 3. Un
bloc découpé en beaucoup de modalités produit davantage de termes, donc
davantage d'occasions de capter de la variance ; un bloc décrit par deux ou trois
modalités larges concentre sa signal sur peu de termes. **Comparer l'importance
cumulée agrégée par famille reviendrait donc à comparer aussi le nombre de cases
créées pour chaque famille** — ce n'est pas une comparaison de ce que les
évaluatrices ont perçu.

### Perte d'information d'une variable continue rendue binaire

Certaines caractéristiques sont naturellement graduées — l'attractivité du
visage, la musculature, l'âge apparent. Les rendre binaires, c'est remplacer une
échelle par un drapeau. Trois effets :

1. **Écrasement des différences internes.** Les photographies situées des deux
   côtés de la frontière reçoivent la même valeur, alors qu'elles étaient notées
   différemment : la variance existante sous le seuil devient invisible pour
   l'estimateur.
2. **Affaiblissement de l'association mesurée.** Une variable binaire issue d'une
   grandeur continue corrèle mécaniquement moins bien avec la cible que la grandeur
   continue elle-même. Le coefficient estimé sous-estime donc l'effet réel de la
   caractéristique, sans que le modèle puisse être corrigé après coup.
3. **Report de l'effet perdu sur d'autres variables.** La variance non capturée
   par le label binaire ne disparaît pas : elle est partiellement absorbée par les
   variables corrélées, souvent des variables changeables. C'est le mécanisme
   précis qui gonfle la part attribuée à ces dernières.

### Les deux estimations successives

| Version | Fixe | Changeable | Statut |
|---|---:|---:|---|
| Première estimation | 41 % | 59 % | calcul initial sur les contributions du modèle |
| Estimation révisée | ≈ 55 % | ≈ 45 % | **correction heuristique**, tenant compte des deux biais ci-dessus |

La révision ne provient pas d'un nouveau calcul sur de nouvelles données : elle
provient du constat que la granularité asymétrique des labels et la binarisation
des traits continus ont **surestimé** la part changeable. Avec 500 observations,
aucun de ces deux pourcentages n'est mesurable avec précision.

> **À ne pas présenter comme un résultat.** 41 / 59 et 55 / 45 sont des
> **indications méthodologiques**, pas des résultats scientifiques validés. Ils
> ne sont pas testés, pas intervalés, et ne portent sur aucune grandeur observée
> directement. La seule conclusion solide de ce point est qualitative : la
> répartition entre ce qui est donné et ce qui se travaille penche
> significativement vers le second, et la part du premier est très probablement
> sous-estimée par la construction des variables.

---

## 5. Synthèse des précautions de lecture

| Indicateur | Ce qu'il autorise | Ce qu'il n'autorise pas |
|---|---|---|
| Coefficient $\beta_j$ | un écart à une modalité de référence, dans le modèle estimé | causalité, significativité, prédiction d'un comportement |
| Variation relative $\beta_j / \beta_0$ | une ampleur comparée au niveau de base du score | une variation de probabilité de like ou de swipe |
| Importance cumulée $I_j$ | un classement descriptif du poids observé dans le corpus | une décomposition de la variance expliquée |
| Parts fixes / changeables | un ordre de grandeur, avec sa marge d'erreur méthodologique | un résultat chiffré à citer |
| Normalisation 1–5 → 0–5 | une remise à zéro du plancher de collecte | un percentile, un classement, une note produit |

Ces précautions rejoignent celles de la
[section 13 du README](../README.md#13-limites-scientifiques-et-perspectives-damélioration),
qui documente le caractère observationnel des données et l'absence de métriques
hors échantillon sur le modèle de production.

---

## Pour aller plus loin

- [Développement du modèle statistique](model-development.md)
- [Segmentation et modèles spécialisés](statistical-segmentation.md)
- [Démonstration reproductible en R](../examples/README.md)
