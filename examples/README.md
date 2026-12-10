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
| **Ce n'est pas** | un score sur l'échelle d'affichage de 1 à 10, ni l'étape d'ajustement des coefficients selon les effectifs |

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
formule `\(x)`, pas de opérateur `|` dans les formules.

**Sorties.** Les chiffres sont imprimés dans la console. Cinq figures PNG sont
écrites dans `examples/output/`, répertoire volontairement absent du
versionnement : il s'agit d'artefacts régénérables, pas des sources.

| Fichier | Contenu |
|---|---|
| `01_exploration.png` | distribution de la cible, quinze modalités les plus rares |
| `02_correlations.png` | matrice de corrélation par blocs de familles, associations les plus fortes entre familles |
| `03_regularisation.png` | courbe de validation croisée, trajectoire des coefficients selon lambda |
| `04_performance.png` | prédit contre observé (entraînement et test), résidus du test |
| `05_interpretation.png` | coefficients extrêmes, décomposition complète d'une prédiction |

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
| Entraînement | `cv.glmnet` avec `alpha = 0.055`, `nfolds = 10`, `lambda.min.ratio = 1e-5`, `nlambda = 300`, sélection `lambda.min` — la configuration documentée en section 8 du README |
| Évaluation | ajustement, validation croisée et test séparés ; référence naïve (moyenne d'entraînement) en comparaison |
| Interprétabilité | coefficients extrêmes, décomposition d'une prédiction, vérification numérique de la somme |

**Aucune fuite de données.** Le jeu de test n'intervient ni dans la définition
des niveaux, ni dans le choix de lambda, ni dans l'ajustement. La validation
croisée est interne au seul jeu d'entraînement. Les hyperparamètres ne sont pas
réglés sur le test.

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

### Lecture des coefficients

Extrait des dix coefficients les plus élevés et des dix plus faibles :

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
  à 4,92 : rien n'interdit à une régression linéaire de sortir du support.
- **Les coefficients ne sont pas des tests statistiques.** Un coefficient non
  nul mesure un écart à une modalité de référence dans le modèle ; il n'affirme
  ni une significativité, ni un effet causal du fait de changer cette
  caractéristique sur la photographie.
- **La performance n'est pas transférable.** Le R² hors échantillon de 0,6031
  caractérise une simulation dont le bruit est connu et maîtrisé. Aucun
  rapprochement n'est possible avec les métriques de production de la section 8
  du README, qui sont calculées sur les données d'ajustement.
- **Deux étapes du modèle réel sont absentes.** L'ajustement des coefficients
  selon l'effectif de chaque label (section 9) n'est pas implémenté : sa formule
  n'est pas publiée, et aucune formule de substitution n'est proposée. La
  transformation vers le score affiché sur 10 n'est pas reproduite non plus : la
  démonstration s'arrête à la note moyenne sur l'échelle de collecte.
