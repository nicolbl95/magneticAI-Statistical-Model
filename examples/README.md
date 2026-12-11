# Démonstration reproductible — Elastic Net sur données synthétiques

[Retour au README du dépôt](../README.md)

Ce dossier contient une démonstration **entièrement exécutable** des choix
méthodologiques documentés dans le [README du dépôt](../README.md) : Feature
Engineering à partir de variables catégorielles, encodage one-hot avec
références explicites, termes d'interaction, régression Elastic Net régularisée,
validation croisée, évaluation hors échantillon et interprétation des
coefficients.

## Ce que c'est, ce que ce n'est pas

| | |
|---|---|
| **C'est** | une simulation pédagogique écrite pour ce dépôt, qui rejoue la chaîne statistique de bout en bout sur 500 photographies fictives |
| **Ce n'est pas** | le code de production de magneticAI, qui n'est pas publié |
| **C'est** | un jeu de données entièrement synthétique, sans aucune donnée réelle |
| **Ce n'est pas** | une reproduction des résultats historiques : les constantes qui fabriquent la cible sont arbitraires et sans rapport avec la table propriétaire des coefficients |
| **C'est** | une évaluation sur un jeu de test jamais vu par le modèle |
| **Ce n'est pas** | un score sur l'échelle d'affichage de 4 à 10, ni l'étape d'ajustement des coefficients selon les effectifs |

## Exécution

Dépendances : **R** (version 3.6 ou supérieure) et le package **glmnet**. Les
graphiques sont produits avec les fonctions graphiques de base de R : aucun
autre package n'est requis.

```sh
# une seule fois
Rscript -e 'install.packages("glmnet")'

# exécution, depuis la racine du dépôt
Rscript examples/elastic_net_demo.R
```

Le script est déterministe : une unique graine (`set.seed(20261210)`) est posée
en tête de fichier, et deux exécutions successives produisent des sorties
identiques.

**Environnement de test réel.** La démonstration a été exécutée ici avec
R 3.6.1 et glmnet 4.1.8. Elle n'a pas été testée sous R 4.x, mais elle n'utilise
aucune fonctionnalité postérieure à R 3.6 : pas de pipe natif, pas de
formule `\(x)`, pas d'opérateur `|` dans les formules.

**Sorties.** Les chiffres sont imprimés dans la console. Six figures PNG sont
écrites dans `examples/output/`, répertoire volontairement absent du
versionnement : il s'agit d'artefacts régénérables, pas des sources. Trois
d'entre elles sont en revanche versionnées dans `examples/figures/` et affichées
plus bas, pour qu'un lecteur puisse juger du travail sans installer R.

| Fichier | Contenu | Versionné |
|---|---|---|
| `01_exploration.png` | distribution de la cible, quinze modalités les plus rares | non |
| `02_correlations.png` | matrice de corrélation par blocs de familles, associations les plus fortes entre familles | non |
| `03_validation.png` | courbe de validation croisée selon lambda, lambda.min et lambda.1se | oui, sous `cross-validation-curve.png` |
| `04_chemin.png` | trajectoire des coefficients selon lambda, nombre de coefficients non nuls | oui, sous `regularization-path.png` |
| `05_performance.png` | prédit contre observé (entraînement et test), résidus du test | non |
| `06_interpretation.png` | coefficients extrêmes, décomposition complète d'une prédiction | oui, sous `coefficient-interpretation.png` |

## Le jeu de données synthétique

500 photographies fictives, décrites uniquement par des caractéristiques
catégorielles. Chaque famille a une modalité de référence, toujours placée en
première position de sa liste : c'est elle que le codage one-hot retire, et
c'est donc à elle que les coefficients s'interprètent comme des écarts.

| Famille | Référence | Modalités supplémentaires |
|---|---|---|
| Expression faciale | `sourire_ferme` | `neutre`, `sourire_dents`, `rire_intense`, `boudeur`, `visage_partiel` |
| Type de photographie | `selfie` | `portrait_pro`, `photo_candid`, `photo_groupe`, `paysage`, `miroir` |
| Cadrage | `buste` | `visage_et_cou`, `plan_moyen`, `plan_large`, `tres_serre` |
| Éclairage | `naturel` | `interieur_chaud`, `studio`, `contre_jour`, `tamise`, `flash_direct` |
| Orientation du visage | `face` | `trois_quart`, `profil`, `tourne` |
| Tenue vestimentaire | `casual` | `chemise`, `costume`, `sport`, `soiree`, `uniforme` |
| Arrière-plan | `interieur_neutre` | `exterieur_nature`, `ville`, `interieur_charge`, `fond_uni`, `miroir_sdb` |
| Animal | `sans` | `proche`, `dans_les_mains` |
| Format de fichier | `jpeg` | `png`, `webp` |

Trois propriétés sont construites volontairement, parce qu'elles sont celles
qu'un jeu réel comporte :

1. **Déséquilibre et modalités rares.** Les probabilités sont inégales dans
   chaque famille. Le tirage de cette simulation a produit 3 modalités sur 45
   avec un effectif inférieur à 25 photographies, la plus rare à 11.
2. **Associations entre familles.** Le type de photographie module le cadrage,
   l'éclairage, la tenue, l'arrière-plan et l'orientation ; l'expression module
   la présence d'un animal tenu en main. Ces dépendances créent la
   multicolinéarité que la pénalisation doit absorber. Ce sont des associations
   simulées, jamais des liens causaux.
3. **Une famille sans signal.** Le format de fichier n'intervient dans aucune
   équation de génération. Il sert à observer ce que la régularisation fait
   d'une variable inutile.

La cible n'est pas fabriquée directement. Une note latente continue est
d'abord calculée à partir de constantes arbitraires (`coefficients_simules`),
puis **35 à 45 évaluations individuelles entières sur l'échelle de 1 à 5** sont
simulées pour chaque photographie, et la cible est leur moyenne. La cible est
donc bien une note moyenne, avec son propre bruit d'échantillonnage.

## Ce que le script met en œuvre

| Étape | Choix pédagogique |
|---|---|
| Encodage | `model.matrix()` en contraste traitement, niveaux de l'entraînement imposés au jeu de test, schéma de colonnes aligné, colonnes de variance nulle écartées, `stopifnot(identical(...))` sur les noms de colonnes |
| Interactions | deux interactions guidées par un sens métier, plus une croisée complète `eclairage:orientation` incluse **sans effet simulé**, pour observer la réduction à zéro de colonnes sans signal |
| Séparation | 80 % / 20 %, tirage unique, le test est mis de côté avant l'encodage |
| Entraînement | `cv.glmnet` avec `alpha = 0.055`, `nfolds = 10`, `lambda.min.ratio = 1e-5`, `nlambda = 300`, sélection `lambda.min` — la configuration documentée en section 7 du README |
| Évaluation | ajustement, validation croisée et test séparés ; référence naïve (moyenne d'entraînement) en comparaison |
| Protocole | dix assertions sur la séparation, la validation croisée, le choix de lambda, l'encodage et la cible — le script échoue si l'une d'elles échoue |
| Bornage | démonstration secondaire `pmin(5, pmax(1, .))`, présentée à part des métriques principales |
| Interprétabilité | coefficients extrêmes, décomposition d'une prédiction, vérification numérique de la somme |

**Absence de fuite de données : ce qui est vérifié, et comment.** L'absence de
fuite ne se déduit pas des résultats. Un ordre de RMSE — ajustement, validation
croisée, test — est ce que produit en général un protocole sain, mais ce n'est
pas une preuve : un protocole fautif peut donner des courbes bien ordonnées, et
un protocole correct peut donner des courbes désordonnées par simple hasard
d'échantillonnage. La vérification porte donc sur le protocole et sur le code. Le
script en exécute dix, sous forme d'assertions : si l'une échoue, l'exécution
s'arrête.

| Point de contrôle | Vérification effective dans le code | Résultat |
|---|---|---|
| Séparation avant toute transformation apprise des données | jeux disjoints et exhaustifs (aucune `id` commune, 400 + 100 = 500) ; toutes les modalités du jeu de test existent dans les niveaux de facteurs figés sur l'entraînement | OK |
| Validation croisée exclusivement sur l'entraînement | l'appel enregistré par `cv.glmnet` porte sur `X_train`/`y_train` et ne mentionne ni `X_test` ni `y_test` | OK |
| Aucun choix d'hyperparamètre à partir du test | `lambda.min` est exactement l'argument de la grille qui minimise `fit$cvm`, courbe calculée sur les seuls plis internes ; `cvm`, `lambda` et `nzero` ont même longueur | OK |
| Encodage cohérent des variables | `stopifnot(identical(colnames(X_train), colnames(X_test)))` ; toutes les colonnes sont des indicatrices 0/1 | OK |
| Absence de contamination de la variable cible | ni `note` ni `n_evals` ne figurent parmi les 53 variables explicatives | OK |
| Aucune variable construite à partir des notes | chaque colonne explicative commence par le nom d'une des neuf familles de labels ou par l'un des deux termes d'interaction déclarés ; les deux interactions sont recalculées à partir des seuls labels et comparées colonne à colonne | OK |

La cible de cette démonstration est bien construite à partir des notes — c'est sa
définition. Ce qui ne doit pas l'être, ce sont les variables explicatives, et
c'est ce que contrôlent les deux dernières lignes.

## Trois figures de la démonstration

Ces trois figures sont produites par l'exécution réelle du script et versionnées
dans `examples/figures/`. Elles sont régénérables : `Rscript
examples/elastic_net_demo.R` écrit `03_validation.png`, `04_chemin.png` et
`06_interpretation.png` dans `examples/output/`, et les copies versionnées
ci-dessous sont identiques octet pour octet à cette sortie.

### Sélection de lambda par validation croisée

![Courbe de validation croisée : RMSE croisée selon log(lambda), avec lambda.min et lambda.1se](figures/cross-validation-curve.png)

L'ordonnée est le **RMSE croisé** : `glmnet` renvoie `cvm`, l'erreur quadratique
moyenne entre les plis, que le script racine-transforme pour la tracer. Les
barres matérialisent **± 1 erreur standard** de cette moyenne croisée — `cvsd`,
soit l'écart-type des erreurs **entre les 10 plis divisé par √10**, et non
l'écart-type des observations. Le creux marque `lambda.min = 0,048073`, au RMSE
croisé de **0,3887** ; la verticale pointillée marque `lambda.1se`, la valeur la
plus régularisée dont l'erreur croisée reste à moins d'une erreur standard du
minimum. À gauche du creux, la pénalité est trop faible et le modèle apprend du
bruit ; à droite, elle écrase les coefficients utiles.

### Chemin de régularisation

![Trajectoires des coefficients et nombre de coefficients non nuls selon lambda](figures/regularization-path.png)

Volet gauche : chaque courbe est un coefficient, de la grille la moins pénalisée
vers la plus pénalisée. Volet droit : lecture agrégée du même chemin, le nombre
de coefficients non nuls. C'est la tension documentée en [section 7 du
README](../README.md#7-modélisation-statistique--elastic-net) entre performance
et richesse informationnelle : un alpha proche de 0 retient beaucoup de
coefficients, et le modèle n'est parcimonieux que si on le force à l'être.

### Décomposition et coefficients extrêmes

![Huit coefficients positifs et huit négatifs, puis décomposition complète d'une prédiction](figures/coefficient-interpretation.png)

Panneau haut : les coefficients extrêmes, à lire comme des écarts à la modalité
de référence de leur famille. Panneau bas : la décomposition d'une photographie
de test, constante puis contribution de chaque variable active, dont la somme
reproduit `predict()` (vérifié par le script).

## Résultats obtenus

Les valeurs ci-dessous sont celles imprimées par l'exécution réelle du script,
sans retouche. Elles appartiennent à cette simulation.

### Structure du jeu

| Élément | Valeur |
|---|---|
| Photographies synthétiques | 500 |
| Évaluations individuelles simulées | 19 956 |
| Évaluations par photographie | 35 à 45 (médiane 40) |
| Cible — minimum, moyenne, maximum | 1,07 / 3,518 / 4,92 |
| Cible — écart-type | 0,733 |
| Entraînement / test | 400 / 100 |
| Variables indicatrices après encodage | 53 |
| Rapport variables / observations | 0,13 |

### Hyperparamètres retenus

| Élément | Valeur |
|---|---|
| Alpha | 0,055 |
| Validation croisée | 10 folds, sur l'entraînement seul |
| Grille de lambda | 184 valeurs retenues sur 300 demandées |
| lambda.min | 0,048073 |
| lambda.1se | 0,185007 |
| Coefficients non nuls | 49 |
| Coefficients mis à zéro | 4 |

### Métriques

| Métrique | Valeur | Nature |
|---|---|---|
| RMSE — ajustement | 0,3472 | in-sample, entraînement |
| RMSE — validation croisée | 0,3887 | erreur croisée interne à l'entraînement |
| **RMSE — test** | **0,4195** | **hors échantillon** |
| **MAE — test** | **0,3261** | **hors échantillon** |
| R² — ajustement | 0,7836 | in-sample, entraînement |
| **R² — test** | **0,6031** | **hors échantillon** |
| RMSE test, lambda.1se | 0,4242 | diagnostic secondaire |

### Comparaison avec la référence naïve

| Approche | RMSE test | MAE test | R² test |
|---|---|---|---|
| Moyenne du jeu d'entraînement | 0,6751 | 0,5531 | −0,0282 |
| Elastic Net, lambda.min | 0,4195 | 0,3261 | 0,6031 |

Le modèle réduit le RMSE hors échantillon de **37,9 %** par rapport à la
moyenne. Le R² de la référence naïve est négatif sur le test : le R² est
rapporté à la moyenne du jeu que l'on évalue, et la moyenne du test (3,6071)
diffère de celle de l'entraînement (3,4953). Une prédiction constante n'a donc
pas mécaniquement un R² de 0 hors échantillon.

### Prédictions bornées : démonstration secondaire

Une régression linéaire ne garantit pas que ses prédictions restent dans les
limites de la variable cible. Ici, sur 100 photographies de test, **aucune
prédiction ne descend sous 1 et deux dépassent 5** (plage : 1,69 à 5,18). Les
métriques principales du tableau ci-dessus sont calculées sur les valeurs
**brutes**, parce qu'elles caractérisent l'estimateur tel qu'il est ajusté.

Le script conduit ensuite une démonstration secondaire, présentée à part :

```r
prediction_bornee <- pmin(5, pmax(1, prediction_brute))
```

| Variante | RMSE test | MAE test | R² test |
|---|---|---|---|
| Prédictions brutes — métriques principales | 0,4195 | 0,3261 | 0,6031 |
| Prédictions écrêtées dans [1, 5] | 0,4174 | 0,3228 | 0,6069 |

L'écart est faible (−0,0020 de RMSE) parce que deux observations seulement sont
concernées. Ce bornage **ne remplace aucun chiffre principal** : un indicateur
mesuré après écrêtage ne caractérise plus le même estimateur, il caractérise une
règle de présentation.

> **À ne pas confondre.** Cet écrêtage sur [1, 5] n'a aucun rapport avec la
> transformation qui produit le score affiché dans l'application magneticAI sur
> l'échelle de 4 à 10. Cette transformation n'est pas publiée, et aucune
> équivalence n'est affirmée ou suggérée ici.

### Lecture des coefficients

Extrait des cinq coefficients positifs les plus élevés et des cinq coefficients
négatifs les plus marqués :

| Variable | Coefficient |
|---|---|
| `type:portrait_pro` | +0,4325 |
| `tenue:costume` | +0,4280 |
| `expr:sourire_dents` | +0,3006 |
| `eclair:studio` | +0,2768 |
| `cadre:plan_large` | +0,2591 |
| `expr:visage_partiel` | −0,5649 |
| `fond:miroir_sdb` | −0,5612 |
| `eclair:flash_direct` | −0,5545 |
| `cadre:tres_serre` | −0,4478 |
| `expr:boudeur` | −0,3853 |

Les colonnes sans effet simulé (format de fichier et interaction croisée) sont
au nombre de 17. La pénalité en annule 4 exactement ; les autres subsistent avec
de faibles valeurs, représentant 13,4 % de la masse totale des carrés des
coefficients. C'est le comportement attendu d'un Elastic Net fortement orienté
Ridge : il réduit fortement les variables inutiles, il ne les supprime pas
toutes.

### Décomposition d'une prédiction

Pour la photographie de test `PH364`, la prédiction est la somme de la constante
et des contributions individuelles :

```
constante                          +3,2411
type:portrait_pro                  +0,4325
eclair:studio                      +0,2768
anim:dans_les_mains                +0,2453
expr:rire_intense                  +0,2217
fond:fond_uni                      +0,2077
eclair:studio x orient:trois_quart +0,1940
orient:trois_quart                 +0,1284
tenue:chemise                      +0,1220
iat_portrait_studio                +0,1193
fmt:png                            −0,0307
-----------------------------------------
somme des contributions            +1,9169
constante + contributions           5,158040
predict()                           5,158040
écart absolu                        1,78e-15
```

La vérification est exécutée par le script lui-même (`stopifnot`) : si la
décomposition ne reproduisait pas `predict()`, le script échouerait.

## Limites de la démonstration

- **Un modèle linéaire n'est pas borné à l'intervalle 1–5.** Les prédictions
  sur le test s'étendent de 1,69 à 5,18, alors que la cible observée va de 1,92
  à 4,92 : rien n'interdit à une régression linéaire de sortir du support. Le
  script montre à part ce que donnerait un écrêtage, sans substituer ce
  deuxième jeu de chiffres au premier.
- **Les coefficients ne sont pas des tests statistiques.** Un coefficient non
  nul mesure un écart à une modalité de référence dans le modèle ; il n'affirme
  ni une significativité, ni un effet causal du fait de changer cette
  caractéristique sur la photographie.
- **La performance n'est pas transférable.** Le R² hors échantillon de 0,6031
  caractérise une simulation dont le bruit est connu et maîtrisé. Aucun
  rapprochement n'est possible avec les métriques de production de la section 7
  du README, qui sont calculées sur les données d'ajustement.
- **Deux étapes du modèle réel sont absentes.** L'ajustement des coefficients
  selon l'effectif de chaque label (section 8) n'est pas implémenté : sa formule
  n'est pas publiée, et aucune formule de substitution n'est proposée. La
  transformation vers le score affiché dans l'application n'est pas reproduite non plus : la
  démonstration s'arrête à la note moyenne sur l'échelle de collecte.
