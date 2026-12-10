<img src="assets/banner.png" alt="magneticAI — Des préférences humaines à la prédiction statistique : données humaines, labellisation LLM, modélisation Elastic Net, score applicatif" width="100%">

# magneticAI — Modélisation statistique des préférences visuelles et labellisation automatisée par LLM

**Outils et technologies**

![R](https://img.shields.io/badge/R-276DC3?style=for-the-badge&logo=r&logoColor=white)
![VS Code](https://img.shields.io/badge/VS_Code-007ACC?style=for-the-badge)
![Claude Code](https://img.shields.io/badge/Claude_Code-D97757?style=for-the-badge&logo=claudecode&logoColor=white)
![Gemini API](https://img.shields.io/badge/Gemini_API-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)

**Intelligence artificielle et LLM Engineering**

![Multimodal AI](https://img.shields.io/badge/Multimodal_AI-6E40C9?style=for-the-badge)
![Prompt Engineering](https://img.shields.io/badge/Prompt_Engineering-0F766E?style=for-the-badge)
![Structured Outputs](https://img.shields.io/badge/Structured_Outputs-1D4ED8?style=for-the-badge)

**Statistiques et Machine Learning**

![Elastic Net](https://img.shields.io/badge/Elastic_Net-0B6E8C?style=for-the-badge)
![Feature Engineering](https://img.shields.io/badge/Feature_Engineering-B45309?style=for-the-badge)
![Cross-Validation](https://img.shields.io/badge/Cross--Validation-15803D?style=for-the-badge)

---

**Le LLM décrit la photographie. Le modèle statistique, entraîné sur des évaluations humaines, détermine le score.**

magneticAI traite un problème pour lequel aucun jeu de données de variables n'existait : mesurer ce qui, dans une photographie de profil masculine, est associé à une évaluation féminine plus favorable. Un LLM **décrit** l'image dans un vocabulaire contrôlé ; une régression Elastic Net entraînée sous R sur des évaluations humaines **décide** de la contribution de chaque caractéristique. Le modèle alimente des applications web, iOS et Android.

| Évaluations humaines | Photographies | Évaluatrices | Variables candidates | Coefficients non nuls | Participants à l'étude |
|:---:|:---:|:---:|:---:|:---:|:---:|
| **19 516** | **500** | **50** | **344** | **203** | **184** |

**Compétences mobilisées** — R et glmnet, régression pénalisée et validation croisée, feature engineering sans dataset préexistant, prompt engineering multimodal et sorties JSON structurées, évaluation expérimentale de LLM face à des jugements humains.

---

## Table des matières

1. [Présentation du projet](#1-présentation-du-projet)
2. [Problématique scientifique](#2-problématique-scientifique)
3. [Étude expérimentale : jugement humain et LLM](#3-étude-expérimentale--jugement-humain-et-llm)
4. [Collecte des données et contrôle qualité](#4-collecte-des-données-et-contrôle-qualité)
5. [Découverte et construction des labels — Feature Engineering](#5-découverte-et-construction-des-labels--feature-engineering)
6. [Labellisation automatisée par LLM — Prompt Engineering](#6-labellisation-automatisée-par-llm--prompt-engineering)
7. [Analyse exploratoire des données](#7-analyse-exploratoire-des-données)
8. [Modélisation statistique — Elastic Net](#8-modélisation-statistique--elastic-net)
9. [Ajustement des coefficients selon les effectifs](#9-ajustement-des-coefficients-selon-les-effectifs)
10. [Résultats statistiques et interprétabilité](#10-résultats-statistiques-et-interprétabilité)
11. [Architecture du système et scoring applicatif](#11-architecture-du-système-et-scoring-applicatif)
12. [Présentation des applications](#12-présentation-des-applications)
13. [Limites scientifiques et perspectives d'amélioration](#13-limites-scientifiques-et-perspectives-damélioration)
14. [Contributions personnelles et compétences techniques](#14-contributions-personnelles-et-compétences-techniques)
15. [Démonstration reproductible en R](#15-démonstration-reproductible-en-r)
16. [Documentation statistique approfondie](#16-documentation-statistique-approfondie)

---

## 1. Présentation du projet

magneticAI est une application d'analyse et de notation des photographies de profil, développée entre 2023 et 2026. J'y ai occupé le rôle de cofondateur et Chief Data Officer, avec la responsabilité de la méthodologie statistique, du système de labellisation et des prompts LLM.

Séparer la description de la photographie et la décision du score n'est pas une commodité d'implémentation : cette architecture découle directement de l'étude expérimentale présentée en [section 3](#3-étude-expérimentale--jugement-humain-et-llm).

**Périmètre de ce dépôt.** Ce dépôt documente la conception scientifique et technique du projet. Il ne contient ni le code de production de l'application, ni les données individuelles, ni l'intégralité des coefficients du modèle, ni les documents internes. Le script `examples/elastic_net_demo.R` est une démonstration reproductible écrite pour ce dépôt, à partir de données synthétiques : ce n'est pas le code original de l'application.

### Structure du dépôt

```
magneticAI-Statistical-Model/
├── README.md
├── .gitignore
├── assets/
│   ├── banner.png                       # bannière principale du projet
│   ├── screenshots/                     # captures des interfaces web et mobiles
│   │   ├── mobile-upload.jpg
│   │   ├── mobile-gallery.jpg
│   │   ├── mobile-good-potential.jpg
│   │   ├── mobile-low-score.png
│   │   ├── mobile-account.jpg
│   │   ├── web-score-effective.png
│   │   └── web-score-tweakable.png
│   ├── diagrams/                        # schémas d'architecture
│   │   ├── model-training.svg
│   │   ├── model-architecture-evolution.svg
│   │   ├── labeling-pipeline.svg
│   │   └── prediction-pipeline.svg
│   └── charts/                          # graphiques et visuels statistiques
│       ├── photo-type-distribution.svg
│       ├── framing-distribution.svg
│       ├── variable-selection.svg
│       ├── model-final-metrics.png
│       └── changeable-features.png
├── docs/                                # documentation statistique approfondie
│   ├── model-development.md             # architecture séquentielle puis conjointe
│   ├── statistical-interpretation.md    # échelles, variations, importance des labels
│   └── statistical-segmentation.md      # modèles spécialisés et limites
└── examples/                            # démonstration reproductible en R
    ├── elastic_net_demo.R               # script exécutable, données synthétiques
    ├── README.md                        # mode d'emploi et résultats de la démonstration
    └── figures/                         # trois figures versionnées, affichées dans examples/README.md
```

`examples/output/`, où le script écrit ses six figures, est volontairement absent
du versionnement : ce sont des artefacts régénérables.

---

## 2. Problématique scientifique

L'objectif de magneticAI est d'**identifier les caractéristiques visuelles d'une photographie masculine associées à des évaluations féminines plus favorables**, puis de proposer des pistes d'amélioration.

### Ce que la note mesure — et ce qu'elle ne mesure pas

La note moyenne attribuée à une photographie constitue une **mesure indirecte des préférences visuelles** : elle agrège des jugements émis par des évaluatrices face à une image. Aucun comportement réel de swipe sur une application de rencontre n'a été mesuré. Le modèle ne prédit donc pas une issue de rencontre ; il modélise un jugement esthétique porté sur une photographie.

### Trois objets à ne pas confondre

| Objet | Origine | Nature |
|---|---|---|
| **Variable cible** | Évaluations humaines agrégées | Jugement subjectif, quantifié |
| **Variables explicatives** | Classification des caractéristiques visuelles | Catégories standardisées |
| **Prédiction statistique** | Relations estimées entre les deux | Sortie d'un modèle, non une observation |

La labellisation repose sur des catégories standardisées, définies dans un vocabulaire contrôlé. Cette standardisation rend les variables exploitables, mais **ne rend pas la classification parfaitement objective** : une frontière entre deux modalités voisines reste une convention, et une photographie peut être ambiguë.

### Association n'est pas causalité

Les relations estimées par le modèle sont des associations statistiques entre des caractéristiques visuelles et des évaluations humaines. Elles ne démontrent pas qu'une caractéristique provoque une meilleure évaluation. Les variables explicatives étant corrélées entre elles, modifier une variable peut ne pas produire l'effet attendu.

### Le constat déclaratif qui a motivé le produit

Chaque évaluatrice a complété, avant la collecte, un **questionnaire de profil** destiné à contextualiser les réponses démographiques des participantes. Trois de ses questions éclairent la problématique du produit.

| Question posée au panel | Réponses |
|---|---|
| « De 1 à 10, à quel point les hommes vous semblent-ils capables de choisir les meilleures photographies d'eux-mêmes pour Instagram ou un profil de rencontre ? » | moyenne déclarée **4,3 / 10** |
| « Sur une application de rencontre, qu'est-ce qui pèse le plus dans votre décision ? » | **39** sur 50 : photos et biographie à parts égales · **10** : les photos seules · **1** : la biographie seule |
| « Le profil Instagram d'un homme compte-t-il dans votre décision d'engager la conversation ? » | **94 %** le jugent pertinent (24 « compte assurément », 23 « compte modérément », 3 « ne compte pas ») |

**Comment lire ces chiffres.** Ce sont des **opinions déclarées** par 50 évaluatrices, recueillies par questionnaire — la deuxième question autorisait explicitement une réponse par défaut pour les personnes n'ayant jamais utilisé d'application de rencontre. Ils ne mesurent **aucun comportement réel** : ni taux de swipe observé, ni durée de conversation, ni issue de rencontre. Ils contextualisent la problématique à l'origine du produit — l'écart perçu dans la qualité de sélection des photographies — et n'entrent dans aucune étape de la modélisation.

La distinction avec le paragraphe ci-dessus est donc intentionnelle : les opinions déclarées sur le swipe ne sont pas des mesures du swipe.

---

## 3. Étude expérimentale : jugement humain et LLM

L'étude a été réalisée en **2025**. Sa question était la suivante : un LLM peut-il se substituer aux évaluateurs humains pour noter une photographie de profil ?

### Dispositif

| Élément | Valeur |
|---|---|
| Participants au départ | plus de 200 |
| Participants retenus | 184 |
| Répartition | 100 femmes, 84 hommes |
| Photographies évaluées par participant | 22 |
| LLM comparés | ChatGPT-4 et Grok-3 |
| Méthodes statistiques | scores Z, modèles statistiques mixtes sous R |
| Résultat principal | surnotation d'environ 1,3 point par les LLM étudiés |

J'ai personnellement animé plus de la moitié des passations auprès des participantes féminines, ce qui a permis de contrôler le déroulement du protocole sur le terrain.

### Pourquoi standardiser les notes

Les notes brutes ne sont pas directement comparables d'un participant à l'autre : chacun peut utiliser l'échelle de manière différente (niveau moyen de sévérité, amplitude des écarts). Le **score Z** ramène chaque note à un écart à la moyenne exprimé en écarts-types, ce qui rend les jugements comparables entre participants avant toute agrégation ou comparaison.

### Pourquoi des modèles mixtes

Chaque participant évalue 22 photographies : les données comportent des **mesures répétées**, et les observations ne sont donc pas indépendantes, puisque plusieurs notes proviennent d'un même participant et que plusieurs participants peuvent évaluer une même photographie. Une régression classique traiterait ces observations comme indépendantes et sous-estimerait l'incertitude. Un **modèle mixte** distingue les effets fixes — ce que l'on cherche à estimer — des effets aléatoires, qui absorbent l'hétérogénéité entre participants et entre photographies.

### Conclusion retenue

Les LLM étudiés ne se comportent pas comme des évaluateurs humains substituables : ils surnotent d'environ 1,3 point. Ce résultat a motivé le choix d'utiliser les LLM pour **décrire** les images plutôt que pour **déterminer** les scores. Aucun test statistique, p-value ou intervalle de confiance n'est avancé ici.

> **Articulation des deux dispositifs.** L'étude expérimentale (184 participants, 22 photographies chacun) et la collecte d'évaluations utilisée pour entraîner le modèle ([section 4](#4-collecte-des-données-et-contrôle-qualité), 50 évaluatrices, 19 516 évaluations) sont documentées séparément. Leur recouvrement éventuel — en particulier entre les 50 évaluatrices et les 100 femmes de l'étude — reste à préciser.

---

## 4. Collecte des données et contrôle qualité

La variable cible du modèle est la note moyenne par photographie, issue d'une collecte d'évaluations humaines.

### Dispositif de collecte

| Élément | Valeur |
|---|---|
| Photographies | 500 |
| Évaluatrices | 50 |
| Évaluations humaines | 19 516 |
| Photographies évaluées par évaluatrice | de 50 à 500 |
| Âge moyen des évaluatrices | 30,6 ans (arrondi à 31 ans dans les documents internes) |
| Âge médian des évaluatrices | 29 ans |
| Répartition géographique | 80 % américaines, 20 % canadiennes |
| Échelle de notation initiale | 1 à 5 |
| Note moyenne globale | 2,67 / 5 |
| Note moyenne par photographie — extrêmes | 1,24 (la moins bien notée) à 4,18 (la mieux notée) |
| Rémunération | 0,20 $ par photographie évaluée |

### Contraintes de passation

| Contrainte | Effet recherché |
|---|---|
| Pénalité pour les évaluations réalisées en moins de 1,7 seconde | Écarter les réponses précipitées, irréfléchies |
| Pause obligatoire après 50 évaluations | Limiter la fatigue attentionnelle |
| Plafond de 100 évaluations par période de 12 heures | Borner le volume quotidien, éviter l'épuisement |

Ces contraintes agissent sur trois sources de dégradation de la qualité des données. La **vitesse** d'abord : une notation effectuée en moins de 1,7 seconde ne laisse pas le temps d'examiner l'image, et produit un bruit qui ne s'annule pas à l'agrégation. La **fatigue** ensuite : une évaluatrice qui enchaîne les photographies sans pause devient moins discriminante, et ses notes se resserrent ou deviennent erratiques. Le **volume** enfin : un plafond par période de 12 heures empêche qu'une minorité de passations concentrées sur une courte fenêtre ne domine la collecte.

### Évaluations individuelles et observations agrégées

Cette distinction est essentielle pour lire les chiffres :

- **19 516 évaluations individuelles** — chacune est une note de 1 à 5 attribuée par une évaluatrice à une photographie ;
- **500 observations agrégées** — chacune est la note moyenne d'une photographie, calculée à partir de ses évaluations, et constitue une ligne du jeu d'entraînement.

Les évaluations ont fait l'objet d'un **contrôle qualité**, puis ont été agrégées en une note moyenne par photographie. Aucun taux d'exclusion n'est avancé ici.

À titre de repère, le rapport 19 516 / 500 correspond à une moyenne arithmétique d'environ 39 évaluations par photographie. Il s'agit d'un calcul dérivé, qui ne présume pas d'un plan de collecte équilibré entre photographies.

### Un plan de collecte incomplet

Les 50 évaluatrices recrutées n'ont pas toutes noté les 500 photographies. Le volume collecté se lit par rapport à ce qu'aurait produit un plan exhaustif :

| Repère | Calcul | Valeur |
|---|---|---|
| Maximum théorique | 50 évaluatrices × 500 photographies | 25 000 évaluations |
| Évaluations collectées | — | 19 516 |
| Part du maximum théorique | 19 516 / 25 000 | 78,06 % |
| Évaluations par photographie | 19 516 / 500 | ≈ 39 en moyenne |
| Photographies par évaluatrice | 19 516 / 50 | ≈ 390 en moyenne |

Les trois dernières lignes sont des **calculs dérivés** des trois effectifs
documentés, et non des constantes de conception : elles ne décrivent pas un plan
d'expérience équilibré.

Le dispositif relève donc d'un **plan de collecte incomplet**. Chaque
photographie a été soumise à un nombre d'évaluations qui lui est propre, et ce
nombre varie d'une photographie à l'autre. Le même constat vaut du côté des
évaluatrices : chacune a noté **entre 50 et 500 photographies**. Le modèle n'est
pas ajusté sur les 19 516 évaluations individuelles, mais sur les 500 notes
moyennes, chacune calculée sur son propre effectif d'évaluations.

Les 5 484 évaluations manquantes (25 000 − 19 516) correspondent à des
**combinaisons évaluatrice–photographie qui n'ont pas été soumises**. Elles ne
sont pas des évaluations rejetées par le contrôle qualité : celui-ci porte sur
les 19 516 évaluations effectivement collectées, dont aucun taux d'exclusion
n'est publié dans ce dépôt.

### Repères de distribution des notes

| Repère | Valeur | Portée |
|---|---|---|
| Note moyenne globale | **2,67 / 5** | moyenne des 19 516 évaluations individuelles |
| Photographie la mieux notée | **4,18** | note moyenne de cette photographie |
| Photographie la moins bien notée | **1,24** | note moyenne de cette photographie |

La moyenne globale de 2,67 se situe **sous le point neutre de l'échelle de
collecte**, qui est 3 : la réception de l'échantillon de photographies est, dans
son ensemble, en demi-teinte. C'est un constat descriptif sur les données, pas une
propriété du modèle.

Les documents internes décrivent les données utilisées comme des **notes moyennes
centrées**. La formule exacte de ce centrage — grandeur centrée, valeur
retranchée, moment de l'opération — **n'est pas disponible** ; elle n'est donc pas
reproduite ici, et aucune substitution n'est proposée. Elle ne doit pas être
confondue avec la normalisation affine de l'échelle 1–5 vers une échelle partant
de 0, documentée dans **[docs/statistical-interpretation.md](docs/statistical-interpretation.md#1-trois-opérations-trois-objets-distincts)**.

L'échelle de 1 à 5 est celle de la **collecte**. L'application, elle, affiche les scores sur une échelle de 1 à 10 ; la [section 12](#12-présentation-des-applications) explique ce choix et son articulation avec la modélisation.

---

## 5. Découverte et construction des labels — Feature Engineering

La particularité de ce projet tient au fait qu'**aucun jeu de données de variables n'existait au départ**. Contrairement à un projet classique construit à partir d'un dataset préexistant, il a fallu identifier, définir, structurer et affiner les variables explicatives avant toute modélisation.

### Familles de caractéristiques

Les labels se répartissent en neuf familles :

1. Expressions faciales
2. Orientation du visage et du corps
3. Direction du regard
4. Cadrage et angle de la caméra
5. Éclairage
6. Vêtements et accessoires
7. Environnement et arrière-plan
8. Activités et éléments contextuels
9. Caractéristiques physiques apparentes

### Critères de sélection des labels

Quatre critères méthodologiques encadrent le passage d'une caractéristique observée à une variable explicative :

| Critère | Définition |
|---|---|
| **C1 — Suffisance des données** | Au moins quatre photographies portent le label |
| **C2 — Pertinence** | Le label présente une contribution jugée suffisamment importante |
| **C3 — Non-redondance** | Le label ne recouvre pas fortement une autre caractéristique |
| **C4 — Homogénéité** | Les observations regroupées dans une catégorie sont suffisamment cohérentes |

La règle de sélection documentée est :

> **(C1 ou C2) et C3 et C4**

C1 et C2 sont alternatifs : un label rare, qui ne satisfait pas C1, peut néanmoins être conservé s'il satisfait C2, c'est-à-dire s'il présente une contribution jugée suffisamment importante. C3 et C4 sont obligatoires dans tous les cas.

Ces critères décrivent le cadre méthodologique retenu. Ils ne constituent pas une procédure entièrement automatisée, et leur application n'a pas été systématiquement vérifiée dans toutes les versions du modèle.

### Traitement d'une catégorie insuffisamment homogène

Lorsqu'une catégorie manque d'homogénéité, quatre stratégies sont mobilisables :

- **Regrouper** les modalités peu informatives entre elles ;
- **Redéfinir** la catégorie, en déplaçant la frontière entre modalités ;
- **Fragmenter** un label en sous-catégories plus précises ;
- **Supprimer** les variables redondantes ou peu pertinentes.

### Variables fixes et variables changeables

Les variables explicatives se répartissent en deux groupes, selon que l'utilisateur peut ou non agir dessus :

| Type | Exemples | Rôle dans l'application |
|---|---|---|
| **Variables changeables** | Vêtements et accessoires, éclairage, cadrage et angle de caméra, environnement et arrière-plan, activités et éléments contextuels | Base des pistes d'amélioration présentées à l'utilisateur |
| **Variables fixes** | Caractéristiques physiques apparentes | Non mobilisables pour conseiller une modification de la photographie |

Seules les variables changeables font l'objet d'une restitution à l'utilisateur. Cette distinction est une convention de l'application : elle ne signifie pas que les variables changeables sont causales.

**Une asymétrie de construction.** Le travail de découverte des labels n'a pas été mené avec la même profondeur des deux côtés : les variables changeables ont volontairement reçu un découpage plus fin, parce qu'elles sont les seules à produire une recommandation exploitable. Cette orientation, utile pour le produit, a une conséquence statistique : un bloc découpé en davantage de modalités a plus d'occasions de capter de la variance. Les parts de contribution attribuées aux deux groupes en sont affectées, et la part des variables fixes est très probablement sous-estimée. Le détail — perte d'information d'une caractéristique continue rendue binaire, estimations successives de la répartition — est documenté dans **[docs/statistical-interpretation.md](docs/statistical-interpretation.md#4-biais-de-granularité-et-représentation-des-variables)**.

---

## 6. Labellisation automatisée par LLM — Prompt Engineering

Les labels sont produits automatiquement par l'API Gemini, qui analyse visuellement chaque photographie.

### Pipeline de labellisation

![Pipeline de labellisation multimodale](assets/diagrams/labeling-pipeline.svg)

Le pipeline initial comporte six étapes :

1. **Validation du contenu** de la photographie ;
2. **Analyse par questions visuelles** ;
3. **Classification** dans des listes fermées de labels ;
4. **Auto-vérification** des réponses ;
5. **Correction** des classifications ;
6. **Audit humain** des labels destinés à l'entraînement.

### Structure des prompts

Les prompts mis à jour sont structurés en **deux ensembles de 22 questions**. Le modèle doit fournir **une réponse par question**, et utiliser **N/A** lorsque l'information n'est pas visible sur la photographie. Ce mécanisme évite qu'une information absente soit remplacée par une modalité devinée.

### Exemple de sortie

```json
{
  "type_photographie": "photo posée",
  "sourire": "sourire léger",
  "eclairage": "lumière naturelle",
  "cadrage": "visage et haut du corps",
  "regard": "N/A"
}
```

> **Exemple pédagogique simplifié.** Il illustre le format attendu — une réponse par question, `N/A` lorsque l'information n'est pas visible. Il ne reproduit ni le schéma propriétaire exact, ni la liste réelle des questions.

### Désambiguïsation entre catégories proches

Deux modalités visuellement proches sont séparées par une définition explicite de leur frontière, inscrite dans le prompt. Le principe est que chaque liste fermée soit constituée de modalités mutuellement exclusives ; lorsque l'information n'est pas déterminable sur l'image, la réponse attendue est `N/A` plutôt qu'une modalité choisie par défaut. Les règles précises, catégorie par catégorie, font partie du prompt propriétaire et ne sont pas reproduites ici.

### Ce qu'un vocabulaire contrôlé garantit — et ce qu'il ne garantit pas

Un vocabulaire contrôlé **limite les réponses libres** et rend les sorties exploitables comme variables d'un modèle. Il ne garantit pas à lui seul la conformité des sorties du LLM : le modèle peut produire une modalité hors liste, une réponse incohérente ou une classification erronée. C'est précisément le rôle de l'auto-vérification, de la correction et de l'audit humain que de pallier cet écart.

### Versions des prompts et taxonomie du modèle

Le nombre de questions posées au LLM ne correspond pas au nombre de variables indicatrices de la régression, pour trois raisons : une question peut produire plusieurs modalités, donc plusieurs variables ; certaines réponses ne deviennent pas des variables, faute de satisfaire les critères de sélection ; les termes d'interaction ajoutent des variables qui ne correspondent à aucune question. Les prompts et la taxonomie ont par ailleurs évolué au fil des versions, tandis que le modèle de production repose sur une taxonomie figée.

### Arbitrages qualité / latence / coût

Chaque question supplémentaire améliore potentiellement la finesse de la description, mais augmente le temps de traitement et le coût par photographie. Le point de fonctionnement documenté est d'environ **0,012 $ par photographie** pour un **temps moyen d'environ 37 secondes**.

Aucun taux de précision de Gemini n'est avancé ici : la qualité des labels destinés à l'entraînement a été contrôlée par audit humain, et non par une métrique de précision publiée.

---

## 7. Analyse exploratoire des données

L'analyse exploratoire prépare la modélisation en décrivant la variable cible et les variables explicatives : distribution de la note moyenne, fréquences et parcimonie des labels, valeurs manquantes, structure de corrélation entre variables.

### Distribution du type de photographie

![Distribution du type de photographie](assets/charts/photo-type-distribution.svg)

### Distribution du cadrage

![Distribution du cadrage](assets/charts/framing-distribution.svg)

### Ce que ces fréquences indiquent

L'analyse des fréquences sert trois choses concrètes :

- **Repérer le déséquilibre des catégories.** Le type « photo posée » représente plus de la moitié des photographies, et le cadrage « visage et haut du corps » près de 43 %. Un modèle entraîné sur cette répartition apprend surtout ces modalités majoritaires.
- **Identifier les modalités rares.** « Photo dans un miroir » (24) et « personne photographiée de trop loin » (10) sont peu représentées : leurs coefficients reposent sur peu d'observations, ce qui motive l'ajustement décrit en [section 9](#9-ajustement-des-coefficients-selon-les-effectifs).
- **Choisir les catégories de référence.** La modalité de référence d'une variable est celle par rapport à laquelle les autres s'interprètent. Les effectifs observés orientent ce choix vers une modalité fréquente et interprétable, afin que les coefficients ne soient pas des écarts à une catégorie quasi absente du jeu de données.

Ces graphiques décrivent la répartition des photographies. Ils ne décrivent pas la distribution individuelle des notes.

---

## 8. Modélisation statistique — Elastic Net

Le modèle officiel de l'application est une **régression Elastic Net** estimée sous **R** avec la bibliothèque **glmnet**. Il prédit la note moyenne d'une photographie à partir de ses labels.

Les chiffres documentés dans cette section sont ceux du modèle qui a produit les coefficients de la **première version de l'application** : la référence **V1 de production**. Une évolution expérimentale ultérieure, la **V2**, est présentée en fin de section ; elle n'a pas été déployée.

### Fonction objectif

L'Elastic Net minimise la somme des carrés des résidus, pénalisée par une combinaison des normes L1 et L2 des coefficients :

$$
\min_{\beta_0,\beta}\ \frac{1}{2N}\sum_{i=1}^{N}\left(y_i-\beta_0-x_i^{\top}\beta\right)^{2}
+\lambda\left[\frac{1-\alpha}{2}\|\beta\|_2^{2}+\alpha\|\beta\|_1\right]
$$

où $y_i$ est la note moyenne de la photographie $i$, $x_i$ le vecteur de ses variables indicatrices, $\beta_0$ la constante, $N$ le nombre d'observations, $\lambda$ l'intensité de la régularisation et $\alpha$ la répartition entre les deux pénalités.

### Pourquoi une régression linéaire classique ne suffit pas

Avec 344 variables candidates pour 500 observations, une régression linéaire non pénalisée reste techniquement estimable, mais elle pose trois problèmes. Les **variables explicatives sont corrélées entre elles** — c'est la multicolinéarité : deux labels qui se recouvrent reçoivent des coefficients qui se compensent, ce qui les rend instables d'un échantillon à l'autre. Le nombre de variables reste **dans le même ordre de grandeur que le nombre d'observations**, ce qui augmente fortement la variance des estimations. Enfin, rien ne **sélectionne** les variables : toutes reçoivent un coefficient, y compris celles qui n'apportent rien.

### Lasso, Ridge et rôle de alpha

| Régularisation | Pénalité | Effet |
|---|---|---|
| **Ridge** | L2 seule : $\sum_j \beta_j^2$ | Réduit les coefficients sans jamais les annuler ; stabilise l'estimation en présence de variables corrélées |
| **Lasso** | L1 seule : $\sum_j \lvert \beta_j \rvert$ | Met certains coefficients exactement à zéro, donc sélectionne les variables ; instable lorsque les variables sont corrélées |
| **Elastic Net** | Combinaison des deux | Conserve la stabilité du Ridge et la sélection du Lasso |

Le paramètre $\alpha$ règle la répartition entre les deux pénalités : $\alpha = 0$ correspond au Ridge, $\alpha = 1$ au Lasso. Ici, **$\alpha = 0,055$** : la pénalisation est très proche d'un Ridge, complétée par une composante L1 de faible poids. Ce choix favorise la stabilité des coefficients, tout en conservant une capacité de mise à zéro.

### Rôle de lambda et validation croisée

Le paramètre $\lambda$ contrôle l'intensité globale de la régularisation : plus il est élevé, plus les coefficients sont réduits, et plus nombreux sont ceux qui s'annulent. Sa valeur est choisie par **validation croisée** : le jeu d'ajustement est découpé en 10 folds, chaque fold servant tour à tour d'ensemble de validation, et l'erreur moyenne est calculée pour chaque valeur candidate de $\lambda$. La valeur retenue est **lambda.min**, celle qui minimise cette erreur.

`lambda.min.ratio = 1e-5` fixe la plus petite valeur de la grille comme fraction de la plus grande, et `nlambda = 300` fixe le nombre de valeurs testées.

### Encodage des variables

- **Encodage one-hot.** Les labels qualitatifs sont transformés en variables indicatrices.
- **Catégories de référence.** Chaque variable qualitative dispose d'une modalité de référence, ce qui rend les coefficients interprétables comme des écarts à cette référence.
- **Termes d'interaction.** Un terme d'interaction est le produit de deux variables indicatrices : il capte un effet conjoint qui n'est pas la somme des deux effets individuels.

### Configuration d'entraînement

```r
model_single <- cv.glmnet(
    x = as.matrix(X_all),
    y = y,
    alpha = 0.055,
    nfolds = 10,
    lambda.min.ratio = 1e-5,
    nlambda = 300
)

lambda_best <- model_single$lambda.min
```

> **Illustration, non programme autonome.** Cet extrait documente la configuration d'entraînement du modèle de production. Il ne permet pas, seul, de reproduire le modèle : il suppose la matrice `X_all` et le vecteur `y` construits selon l'encodage décrit ci-dessus, ainsi que l'étape d'ajustement de la [section 9](#9-ajustement-des-coefficients-selon-les-effectifs). Une démonstration exécutable, bâtie sur des données synthétiques et la même configuration d'hyperparamètres, est proposée en [section 15](#15-démonstration-reproductible-en-r).

### Résultats du modèle de production

| Paramètre | Valeur |
|---|---|
| Langage / bibliothèque | R / glmnet |
| Variables explicatives candidates | 344 |
| Coefficients non nuls | 203 |
| Coefficients nuls | 141 |
| Alpha | 0,055 |
| Validation croisée | 10 folds |
| lambda.min.ratio | 0,00001 |
| nlambda | 300 |
| Sélection de lambda | lambda.min |
| Constante du modèle | 2,504776 |

| Métrique | Valeur |
|---|---|
| R² | 0,7339 |
| R² ajusté | 0,5514 |
| RMSE | 0,2988 |

> **Avertissement sur la portée de ces métriques.** Le R², le R² ajusté et le RMSE ci-dessus ont été **calculés sur les données d'ajustement**. Ils ne constituent pas des performances mesurées sur un jeu de test indépendant. La validation croisée à 10 folds a été utilisée pour **sélectionner lambda**, et non pour produire une estimation de performance hors échantillon.

> **Statut du R² ajusté.** Le R² ajusté classique est calculé à partir du nombre de coefficients retenus. Dans une régression régularisée, où les coefficients sont pénalisés et non estimés par les moindres carrés ordinaires, il constitue un **indicateur descriptif approximatif** et non une mesure de qualité d'ajustement au sens habituel.

### Synthèse des chiffres définitifs

![Synthèse des chiffres définitifs du modèle : R² 0,7339, R² ajusté 0,5514, RMSE 0,2988, 500 photographies, 344 variables candidates, 203 coefficients non nuls](assets/charts/model-final-metrics.png)

Les deux tableaux précédents sont rassemblés dans ce visuel unique. La réserve de portée s'y applique sans changement, ainsi que celle sur le statut du R² ajusté. Le visuel documente la référence V1 : les chiffres de l'expérimentation V2 n'y figurent pas.

### Sélection des variables

Sur 344 variables candidates, la régularisation conserve 203 coefficients non nuls et met 141 coefficients à zéro. La mise à zéro d'un coefficient signifie que la variable n'apporte pas de contribution propre, compte tenu des autres variables du modèle — et non qu'elle est dépourvue de lien avec la note.

Ces deux effectifs figurent déjà dans le visuel de synthèse ci-dessus. Le graphique qui les détaille en pourcentages est conservé dans le dépôt sous `assets/charts/variable-selection.svg`, sans être affiché une seconde fois.

### Arbitrage entre performance et richesse informationnelle

Le développement du modèle a poursuivi deux objectifs complémentaires.

| Objectif | Ce qu'il apporte |
|---|---|
| Réduire le RMSE, maximiser le R² et le R² ajusté | des notes moyennes mieux prédites |
| Conserver un nombre substantiel de coefficients non nuls | davantage de caractéristiques visuelles couvertes, donc plus de retours possibles dans l'application |

Dans le contexte d'un produit lancé en version minimale, la finalité n'était pas
uniquement la performance prédictive : il fallait aussi une **diversité
suffisante de recommandations**. Un modèle très parcimonieux aurait été plus
simple à lire, mais il n'aurait pu formuler qu'un nombre limité de conseils
différents.

Le choix de $\alpha = 0,055$ répond en partie à cette exigence. Une valeur
proche de 0 place la pénalisation du côté de Ridge, qui réduit les coefficients
sans les annuler ; la composante L1, de poids faible, continue de mettre à zéro
les variables les plus faibles, mais laisse subsister un large effectif de
coefficients.

Cette démarche doit être nommée pour ce qu'elle est : une **sélection de modèle
orientée produit**, et non un algorithme d'optimisation multi-objectif. Aucune
fonction de compromis formalisée n'a été définie, aucun front de Pareto n'a été
calculé : les deux critères ont été suivis ensemble, au moment du choix des
hyperparamètres.

> **Deux notions à ne pas confondre.** Un coefficient non nul atteste que la
> variable contribue à la prédiction dans le modèle estimé. Un coefficient
> statistiquement significatif suppose un test, une distribution
> d'échantillonnage et un seuil. Aucun test de ce type n'a été conduit sur la
> table des coefficients : les effectifs 203 et 141 sont des décomptes issus de
> la régularisation, pas des résultats de significativité.

### Évolution expérimentale du modèle — V2

Les résultats de cette section constituent la référence du modèle déployé avec
la première version de l'application. Un **second modèle, expérimental**, a été
développé ultérieurement, en 2026. **Il n'a pas été déployé en production.**

| Indicateur | V1 — référence de production | V2 — expérimentation |
|---|---|---|
| Variables candidates | 344 | 396 |
| Coefficients non nuls | 203 | 243 |
| Coefficients nuls | 141 | 153 |
| R² | 0,7339 | 0,7672 |
| R² ajusté | 0,5514 | 0,5462 |
| RMSE | 0,2988 | 0,2795 |
| Constante du modèle | 2,504776 | 2,541648 |

Par rapport à la V1, la V2 présente un RMSE en baisse de **6,46 %**, **40
coefficients non nuls supplémentaires** (+19,7 %), un R² en hausse de **3,33
points de pourcentage**, et un **R² ajusté en léger recul**. Les 52 variables
candidates ajoutées se répartissent entre 40 coefficients retenus et 12
coefficients mis à zéro.

#### D'où viennent les variables supplémentaires

Les travaux menés en 2026 ont identifié, sur certaines photographies, des
caractéristiques singulières que la taxonomie existante décrivait mal. De
nouvelles variables indicatrices ont été introduites pour capter une partie de la
variance résiduelle. Cette démarche relève d'un **Feature Engineering itératif**
et d'une exploration de la spécification du modèle : la table de labels construite
précédemment a été enrichie, pas remplacée.

Certaines de ces variables sont cependant propres à une photographie isolée, ou à
un très petit nombre d'observations. Cette granularité supplémentaire améliore
l'ajustement — c'est ce que mesurent le RMSE et le R² — mais elle accroît le
risque de **surapprentissage** dès qu'une caractéristique n'est pas généralisable
à d'autres photographies.

La seule baisse du RMSE ne suffit donc pas à établir une amélioration des
performances hors échantillon. C'est ce que signale le **R² ajusté
légèrement plus faible de la V2** : l'apport des 52 variables
supplémentaires ne compense pas la pénalité de complexité correspondante. Aucune
évaluation sur un jeu de test indépendant n'a été conduite sur la V2 ; ses
chiffres restent, comme ceux de la V1, des métriques calculées sur les données
d'ajustement.

### Évolution de l'architecture d'estimation — vers un modèle conjoint

Le modèle décrit ci-dessus n'a pas été la première architecture essayée. Un
premier schéma, **expérimental**, faisait appel à **deux Elastic Net successifs**,
chacun réglé à $\alpha = 0,5$ : un premier modèle ajusté sur les seules variables
fixes, puis un second ajusté sur les variables changeables **pour la cible
résiduelle**, c'est-à-dire l'écart entre les notes humaines et les prédictions du
premier modèle. Le code historique de cette expérimentation documente **34 variables
catégorielles** dans la première liste et **61 variables d'entrée** dans la version
finale, avant encodage one-hot.

Cette architecture a été abandonnée au profit d'une **estimation conjointe** : un
seul modèle pénalisé sur l'ensemble des variables encodées, avec $\alpha = 0,055$.
La raison est méthodologique. Une résidualisation fait apprendre le second étage
sur une grandeur **estimée** et non observée ; elle lui transmet l'erreur du
premier modèle ; et, les variables fixes et changeables étant corrélées, le premier
étage capte une part de l'effet que le second aurait dû mesurer. La distinction
fixes / changeables a été conservée, mais comme **couche de restitution produit**
et non comme frontière d'estimation.

**Aucun résultat comparatif n'est publié** entre les deux architectures : les
sorties de la version séquentielle ne sont pas diffusables. Le principe de la
résidualisation, les différences entre estimation séquentielle et conjointe et les
limites de la première sont détaillés dans
**[docs/model-development.md](docs/model-development.md)**, accompagné d'un schéma
de comparaison.

### Modèles spécialisés — segmentation exploratoire du panel

Quatre modèles supplémentaires ont été ajustés sur des sous-populations du même
panel de 50 évaluatrices — deux groupes d'origine familiale (17 et 16
participantes) et deux bandes d'âge (22–27 et 35–45 ans) — pour explorer
l'**hétérogénéité des préférences** et la faisabilité d'une personnalisation du
modèle. Ces modèles **n'ont pas été déployés en production** et leurs écarts de
coefficients n'ont fait l'objet d'**aucun test de significativité**.

La méthode de constitution des groupes d'âge mérite d'être retenue : la médiane
d'âge du panel est de 29 ans, mais un découpage à la médiane aurait séparé des
femmes d'un an d'écart tout en regroupant des femmes de 20 et 28 ans dans la même
classe. Deux bandes contrastées, séparées par un intervalle non attribué, ont été
préférées — au prix d'effectifs réduits et d'une incertitude accrue. Le détail
méthodologique, les lectures exploratoires et les limites propres à ce travail sont
dans **[docs/statistical-segmentation.md](docs/statistical-segmentation.md)**.

---

## 9. Ajustement des coefficients selon les effectifs

L'estimation glmnet n'est pas la dernière étape avant le scoring.

### Pourquoi l'effectif d'un label compte

Un coefficient estimé à partir de deux photographies est généralement moins fiable qu'un coefficient estimé à partir de plusieurs dizaines de photographies. Dans le premier cas, la valeur estimée dépend fortement des deux photographies concernées : qu'elles soient remplacées par deux autres, et le coefficient peut changer sensiblement. Dans le second cas, l'estimation se moyenne sur un grand nombre d'observations et devient plus stable.

La régularisation ne corrige pas directement la fiabilité liée à l'effectif : elle réduit les coefficients en fonction de leur contribution au modèle. Elle n'y est pas pour autant insensible. glmnet standardise les variables avant pénalisation, et un label rare porté par peu de photographies présente une variance faible et une distribution très déséquilibrée, qui influent indirectement sur son coefficient estimé. Cette influence ne constitue pas une correction explicite.

Le modèle comporte donc une **correction supplémentaire après l'entraînement** : une **pénalisation explicitement fondée sur les effectifs des labels**, destinée à atténuer les coefficients associés aux labels rares.

### Trois coefficients successifs

| Étape | Coefficient | Rôle |
|---|---|---|
| 1 | **Coefficient brut Elastic Net** | Sortie directe de glmnet |
| 2 | **Coefficient ajusté selon les effectifs** | Coefficient brut corrigé en fonction du nombre d'observations associées au label |
| 3 | **Coefficient applicatif** | Coefficient ajusté multiplié par cinq, utilisé pour le scoring |

### Ce que cette correction n'est pas

Cette correction est **heuristique**. Elle n'est pas un intervalle de confiance, et elle ne constitue pas une garantie statistique de fiabilité : un coefficient ajusté reste une estimation, dont l'incertitude n'est pas quantifiée ici.

> **Formule non publiée.** La formule exacte de la correction selon les effectifs relève de l'implémentation propriétaire et n'est pas reproduite ici.

---

## 10. Résultats statistiques et interprétabilité

Les chiffres d'ajustement du modèle sont présentés en [section 8](#8-modélisation-statistique--elastic-net). Cette section porte sur l'usage qui en est fait : la lecture d'un coefficient, puis la restitution des contributions au score.

### Contribution individuelle des variables

Le modèle est linéaire : la prédiction est la somme de la constante et des contributions de chaque variable, une contribution étant le produit du coefficient par la valeur de la variable. Cette structure permet de décomposer une note en facteurs, et de présenter à l'utilisateur des **facteurs favorables ou défavorables** associés à sa photographie.

### Comment lire un coefficient

Deux précautions encadrent cette lecture :

- un coefficient s'interprète **relativement à la catégorie de référence** de sa variable ;
- il s'interprète **conditionnellement aux autres variables du modèle** : il mesure la contribution propre de la variable, une fois les autres maintenues constantes.

L'importance d'un coefficient ne garantit pas sa stabilité statistique : un coefficient élevé peut reposer sur peu d'observations, ou sur une colinéarité avec d'autres variables.

![Variables changeables — exemples de contributions au score applicatif](assets/charts/changeable-features.png)

<p align="center"><sub>Contributions de six variables changeables au score applicatif, avec l'effectif de photographies portant chaque label.</sub></p>

Le graphique présente des **exemples de coefficients applicatifs ajustés**, c'est-à-dire après application des étapes de la [section 9](#9-ajustement-des-coefficients-selon-les-effectifs). Il ne démontre pas d'effet causal.

> **Note de lecture.** Dans ce graphique, le libellé évoquant un costume correspond à la catégorie historique *sports coat without tie*, c'est-à-dire une veste habillée sans cravate.

**Publication des coefficients.** La table complète des coefficients est une information propriétaire et n'est pas publiée dans ce dépôt. Le graphique ci-dessus en montre six exemples, choisis pour illustrer la lecture d'une contribution et de son effectif ; il ne prétend pas à l'exhaustivité et ne doit pas être lu comme un classement des variables les plus influentes.

### Importance individuelle et importance cumulée des caractéristiques

L'effectif affiché à côté de chaque barre du graphique ci-dessus n'est pas un
ornement : il change la lecture du coefficient. Trois grandeurs interviennent.

| Grandeur | Notation | Question posée |
|---|---|---|
| **Coefficient individuel** | $\beta_j$ | de quoi la note bouge quand ce label apparaît |
| **Fréquence du label** | $n_j$ | combien de photographies du corpus portent ce label |
| **Importance cumulée** | $I_j = \lvert \beta_j \rvert \times n_j$ | combien de poids total ce label représente dans le corpus |

Deux labels suffisent à montrer que l'ordre des coefficients n'est pas l'ordre des
poids observés :

| Label | $\beta_j$ | $n_j$ | $I_j$ |
|---|---:|---:|---:|
| Indice de profession de pilote | 0,6864 | 2 | **1,37** |
| Sourire avec les dents | 0,1379 | 92 | **12,69** |

Le premier porte un coefficient **cinq fois plus élevé** que le second et un poids
cumulé **neuf fois plus faible**, parce que deux photographies seulement le
présentent. Un trait fréquent à effet modéré peut donc l'emporter, en pratique, sur
un trait rare à effet fort — c'est ce qui a servi à hiérarchiser les
recommandations produites par l'application.

> **Indicateur descriptif.** $I_j$ n'est **pas** une décomposition formelle de la
> variance expliquée : les $I_j$ ne s'additionnent pas pour reconstituer la variance
> de la cible, les variables étant corrélées entre elles. Il mesure un poids observé
> dans un corpus donné, et ce poids dépend du corpus.

La méthode complète, les cinq exemples chiffrés et les quatre réserves d'usage sont
détaillés dans
**[docs/statistical-interpretation.md](docs/statistical-interpretation.md#3-importance-individuelle-et-importance-cumulée-des-caractéristiques)**.

---

## 11. Architecture du système et scoring applicatif

L'architecture sépare la **description** de la photographie, confiée au LLM, et la **décision du score**, confiée au modèle statistique. Elle se lit en trois schémas : la chaîne d'entraînement, la chaîne de labellisation et la chaîne de prédiction.

### Schéma 1 — Construction et entraînement du modèle

![Construction et entraînement du modèle](assets/diagrams/model-training.svg)

### Schéma 2 — Pipeline de labellisation multimodale

Le pipeline de labellisation est détaillé en [section 6](#6-labellisation-automatisée-par-llm--prompt-engineering) : il produit les labels, et aucune note.

### Schéma 3 — Pipeline de prédiction

![Pipeline de prédiction](assets/diagrams/prediction-pipeline.svg)

Les coefficients utilisés à la prédiction sont des **paramètres figés**, issus de la chaîne d'entraînement. Aucune étape d'entraînement n'est exécutée lors d'une prédiction utilisateur.

Le code de production correspondant à cette architecture n'est pas publié dans ce dépôt.

---

## 12. Présentation des applications

Le MVP a été lancé le **3 janvier 2026**. Le produit a été décliné sur trois supports : une **application web**, une application **iOS** et une application **Android**. Les captures intégrées dans cette section proviennent de ces interfaces et montrent la restitution du score telle qu'un utilisateur la découvre.

### Références du produit

| Support | Lien |
|---|---|
| Portail | https://portal.magneticai.co/ |
| Application web | https://app.magneticai.fyi/ |
| iOS | https://apps.apple.com/us/app/magneticai-for-men/id6752293169 |
| Android | https://play.google.com/store/apps/details?id=com.magneticai.app |
| LinkedIn | https://www.linkedin.com/company/magneticai |

Ces liens sont présentés comme les **références historiques du produit**. Leur disponibilité actuelle n'a pas été vérifiée et ne doit pas être présumée.

### De l'échelle de collecte à l'échelle d'affichage

Les évaluations humaines et le score affiché dans l'application n'utilisent pas la même échelle. C'est un choix de chaque interface, et non un héritage accidentel.

| Contexte | Échelle | Destinataire |
|---|---|---|
| Collecte des évaluations ([section 4](#4-collecte-des-données-et-contrôle-qualité)) | **1 à 5** | Évaluatrices |
| Restitution dans l'application | **1 à 10** | Utilisateur final |

L'échelle courte relève d'une **intention de conception** : cinq boutons plutôt que dix, pour limiter la charge cognitive de l'évaluatrice et raccourcir le temps passé sur chaque photographie. Pour cette tâche, la finesse supplémentaire des dix niveaux n'aurait servi à rien, puisque l'agrégation de plusieurs dizaines de notes par photographie rétablit cette finesse au niveau de la variable cible.

L'échelle de 1 à 10 a été retenue pour le produit pour les mêmes raisons de conception : elle est plus familière pour un utilisateur final, et sa granularité rend les écarts entre photographies plus lisibles. Les sorties du modèle sont donc **reportées sur cette échelle de 1 à 10** pour l'affichage.

Ces motivations décrivent la logique des interfaces. Elles n'ont fait l'objet d'aucune mesure expérimentale dans ce projet et ne constituent pas des résultats.

**Une troisième échelle, analytique.** Pour l'analyse des résultats, les rapports internes ramènent les notes sur une échelle partant de 0, car la plateforme de collecte imposait un plancher à 1 : ce point gratuit gonfle mécaniquement toute moyenne. La transformation est affine,

$$y_{\text{trans}} = \frac{y - 1}{4} \times 5$$

et la moyenne globale de **2,67 / 5** devient ainsi **2,09 / 5** — soit $(2{,}67 - 1) / 4 \times 5 = 2{,}0875$. Ce **ratio de position** de 1,67 point sur 4 possibles, que les rapports nomment « percentile », n'est **pas un percentile statistique** : il ne compare aucune photographie à une distribution d'observations.

Ce traitement concerne la **lecture des notes humaines**. Il ne doit être confondu **ni** avec le centrage des notes moyennes évoqué en [section 4](#4-collecte-des-données-et-contrôle-qualité), dont la formule n'est pas disponible, **ni** avec la transformation finale du score applicatif sur 10, dont la formule complète n'est pas publiée. Le détail est documenté dans **[docs/statistical-interpretation.md](docs/statistical-interpretation.md#1-trois-opérations-trois-objets-distincts)**.

> **Ce qui reste inchangé.** La modélisation repose intégralement sur les évaluations humaines d'origine, recueillies de 1 à 5. Le passage à 1 à 10 intervient **après** l'estimation, dans la restitution produit : c'est une mise en forme de la sortie, et non une transformation de la variable cible ou des données d'entraînement. La formule exacte de ce report relève de l'implémentation et n'est pas documentée ici ; elle ne doit pas être confondue avec le facteur 5 appliqué aux coefficients applicatifs ([section 9](#9-ajustement-des-coefficients-selon-les-effectifs)).

### Interface mobile

Les captures ci-dessous ont été relevées sur l'application mobile, sur Android et sur iOS (build de distribution TestFlight). Elles couvrent les quatre écrans du parcours utilisateur : accueil et téléversement, galerie, restitution du score, gestion de compte.

<table>
<tr>
<td align="center"><img src="assets/screenshots/mobile-upload.jpg" width="165" alt="Écran d'accueil avec la zone de téléversement d'une photographie"><br><b>Accueil · téléversement</b><br><sub>Android</sub></td>
<td align="center"><img src="assets/screenshots/mobile-gallery.jpg" width="165" alt="Galerie de photographies analysées, chacune accompagnée de son score"><br><b>Galerie</b><br><sub>Android</sub></td>
<td align="center"><img src="assets/screenshots/mobile-good-potential.jpg" width="165" alt="Restitution mobile d'un score de 6 sur 10, mention Good Potential"><br><b>Score · 6/10</b><br><sub>Android</sub></td>
<td align="center"><img src="assets/screenshots/mobile-low-score.png" width="165" alt="Restitution mobile d'un score inférieur à 4 sur 10, mention Low Effectiveness"><br><b>Score · &lt;4/10</b><br><sub>iOS</sub></td>
<td align="center"><img src="assets/screenshots/mobile-account.jpg" width="165" alt="Écran de compte : quota de téléversement, stockage de galerie, abonnement"><br><b>Compte</b><br><sub>Android</sub></td>
</tr>
</table>

Dans la galerie, les scores apparaissent avec une décimale : l'échelle de 1 à 10 est continue, et non une succession de paliers entiers. La restitution d'une photographie comporte toujours trois blocs — un niveau qualitatif (*Good Potential*, *Low Effectiveness*), une liste de points d'appui et une liste de points à reconsidérer — qui traduisent en langage courant les contributions du modèle et les labels du LLM.

### Interface web

Les deux captures ci-dessous ont été relevées sur l'application web, dans son rendu desktop. Elles montrent deux niveaux de restitution pour un même écran.

<img src="assets/screenshots/web-score-effective.png" width="860" alt="Score de 6,5 sur 10, mention Effective, sur l'application web">

<p align="center"><sub>Score <b>6,5/10 — Effective</b> : trois points d'appui, aucun point à reconsidérer.</sub></p>

<img src="assets/screenshots/web-score-tweakable.png" width="860" alt="Score de 5 sur 10, mention Tweakable, sur l'application web">

<p align="center"><sub>Score <b>5/10 — Tweakable</b> : deux points d'appui, un point à reconsidérer, et la mention « magneticAI can make labeling mistakes » en pied d'écran.</sub></p>

Le second exemple illustre une pratique que l'on retrouve sur les deux supports : l'incertitude propre à la labellisation automatisée est **affichée à l'utilisateur**, et pas seulement documentée dans la méthode.

### Constat transversal

Web et mobile restituent la même information — un score, des facteurs favorables, des facteurs défavorables — avec une mise en page adaptée à l'écran. Le score provient du modèle statistique ; les libellés qui l'accompagnent proviennent des labels produits par le LLM. Aucun de ces écrans n'affiche une note attribuée par le LLM.

La répartition des rôles entre la cofondation, le pilotage data et le développement des interfaces est détaillée en [section 14](#14-contributions-personnelles-et-compétences-techniques).

---

## 13. Limites scientifiques et perspectives d'amélioration

**Limites.**

- **Métriques en échantillon.** Le R², le R² ajusté et le RMSE sont calculés sur les données d'ajustement ; la validation croisée a servi à choisir lambda, pas à estimer une performance hors échantillon. La capacité de généralisation du modèle n'est donc pas démontrée par ces chiffres.
- **Nature observationnelle.** Les associations estimées ne démontrent aucune causalité ; aucune expérimentation contrôlée n'a été conduite.
- **Mesure indirecte.** La note moyenne agrège des jugements portés sur des photographies ; elle ne mesure aucun comportement réel de swipe.
- **Périmètre de l'échantillon.** Le modèle repose sur 500 photographies et 50 évaluatrices, dont 80 % américaines et 20 % canadiennes ; sa validité externe n'est pas établie.
- **Dépendance au LLM de labellisation.** Les labels dépendent du modèle, du prompt et du vocabulaire contrôlé. Une évolution de l'un de ces éléments peut modifier les variables produites, sans que le modèle statistique en soit informé.
- **Stabilité des coefficients.** L'importance d'un coefficient ne garantit pas sa stabilité statistique, en particulier pour les labels rares ; l'ajustement de la section 9 est heuristique et ne quantifie pas l'incertitude.
- **Audit humain des labels.** Le protocole d'audit et les mesures d'accord associées doivent être documentés pour que la qualité des labels d'entraînement soit évaluable.

**Perspectives.**

- Évaluer la performance sur un jeu de test indépendant, distinct des données ayant servi à l'ajustement et à la sélection de lambda.
- Documenter le protocole d'audit humain des labels et les mesures d'accord entre annotateurs.
- Étudier la stabilité des labels produits par le LLM face à des variations de prompt ou de version de modèle.
- Conduire une étude prospective pour vérifier si la modification d'une caractéristique visuelle produit l'effet attendu sur le score.

---

## 14. Contributions personnelles et compétences techniques

**Rôle.** Cofondateur et Chief Data Officer de magneticAI, de 2023 à 2026. J'ai conçu la méthodologie statistique, le système de labellisation et les prompts LLM, et piloté la dimension statistique et data du produit. J'ai également animé plus de la moitié des passations de l'étude expérimentale auprès des participantes féminines. Le produit a été conçu avec mon cofondateur ; le développement des frontends React et React Native a été réalisé par l'équipe de développement.

**Compétences mobilisées.**

| Domaine | Compétences |
|---|---|
| Statistique | Régression pénalisée, validation croisée, sélection de variables, modèles mixtes, standardisation par scores Z, contrôle qualité de données |
| Machine Learning | Elastic Net (glmnet), régularisation L1/L2, traitement de la multicolinéarité, termes d'interaction, encodage one-hot et catégories de référence |
| IA générative et LLM | Prompt engineering multimodal, sorties JSON structurées, auto-vérification et correction, évaluation expérimentale d'un LLM face à des jugements humains |
| Feature Engineering | Découverte de labels à partir de zéro, construction d'un vocabulaire contrôlé, critères de sélection, distinction variables fixes / changeables |
| Data engineering et exploitation | Chaîne de labellisation automatisée, maîtrise du coût et de la latence par photographie, audit humain des labels |
| Interprétabilité | Modèle linéaire explicable, lecture des coefficients, restitution des contributions au score applicatif |
| Produit et leadership | Conception produit en cofondateur, pilotage de la dimension data, collaboration avec l'équipe de développement |
| Outillage | R, glmnet, API Gemini |

---

## 15. Démonstration reproductible en R

Le dépôt contient une démonstration entièrement exécutable des choix méthodologiques décrits dans ce document : **[examples/elastic_net_demo.R](examples/elastic_net_demo.R)**, documentée dans **[examples/README.md](examples/README.md)**.

**Ce qu'elle fait.** Elle génère 500 photographies fictives décrites par neuf familles de variables catégorielles, en fait l'analyse exploratoire, les encode en variables indicatrices avec des références explicites et des termes d'interaction, entraîne un Elastic Net avec la configuration documentée en [section 8](#8-modélisation-statistique--elastic-net) — $\alpha = 0,055$, validation croisée 10 folds, `lambda.min.ratio = 1e-5`, `nlambda = 300$, sélection `lambda.min` — puis l'évalue sur 100 photographies de test que le modèle n'a jamais vues, contre une référence naïve. Elle vérifie le protocole de séparation par une série d'assertions exécutées à l'exécution, et se termine par la décomposition numérique complète d'une prédiction, contrôlée contre `predict()`.

**Ce qu'elle n'est pas.** Les données sont synthétiques. Les constantes qui fabriquent la cible sont arbitraires : ce ne sont pas les coefficients du modèle magneticAI. **Les résultats de la démonstration sont indépendants des résultats historiques de magneticAI** — ils ne les reproduisent pas, ne les remplacent pas et ne s'y comparent pas, puisque les métriques de la [section 8](#8-modélisation-statistique--elastic-net) sont calculées sur les données d'ajustement tandis que celles de la démonstration sont mesurées sur un jeu de test indépendant.

**Ce qu'elle ne reproduit pas.** L'ajustement des coefficients selon les effectifs ([section 9](#9-ajustement-des-coefficients-selon-les-effectifs)) n'y est pas implémenté : sa formule n'est pas publiée, et aucune formule de substitution n'est proposée. La transformation vers le score affiché sur 10 n'est pas non plus reproduite : la démonstration s'arrête à la note moyenne, sur l'échelle de collecte de 1 à 5.

### Exécution

Dépendances : R (3.6 ou supérieur) et le package `glmnet`. Les six figures sont produites avec les fonctions graphiques de base de R, sans autre dépendance.

```sh
Rscript examples/elastic_net_demo.R
```

Le script est déterministe : une unique graine est posée en tête de fichier et deux exécutions successives produisent des sorties identiques. Les figures PNG sont écrites dans `examples/output/`, répertoire non versionné car régénérable.

### Résultats de la dernière exécution

Exécutée sous R 3.6.1 avec glmnet 4.1.8, sur 53 variables indicatrices issues de 400 photographies d'entraînement et 100 de test.

| Métrique | Valeur | Nature |
|---|---|---|
| RMSE — ajustement | 0,3472 | in-sample |
| RMSE — validation croisée | 0,3887 | interne à l'entraînement |
| **RMSE — test** | **0,4195** | **hors échantillon** |
| **MAE — test** | **0,3261** | **hors échantillon** |
| R² — ajustement | 0,7836 | in-sample |
| **R² — test** | **0,6031** | **hors échantillon** |
| Référence naïve, RMSE test | 0,6751 | moyenne du jeu d'entraînement |
| Coefficients non nuls / mis à zéro | 49 / 4 | sur 53 variables |

**Sur l'absence de fuite de données.** L'ordre des trois RMSE — ajustement, validation croisée, test — **n'est pas une preuve** d'un protocole sain. Un ordre conforme à l'attente se retrouve aussi dans des protocoles qui fuient, et un protocole correct peut produire un ordre désordonné par simple hasard d'échantillonnage. L'absence de contamination s'établit par construction, puis se vérifie dans le code : le script exécute dix assertions, et l'exécution échoue si l'une d'elles échoue — jeux disjoints et exhaustifs, niveaux de facteurs figés sur l'entraînement seul, validation croisée appelée sur `X_train`/`y_train`, `lambda.min` lu sur la courbe croisée interne, schéma de colonnes identique, indicatrices 0/1, cible absente des variables explicatives, et chaque colonne dérivable des seuls labels. Le détail figure dans [examples/README.md](examples/README.md#ce-que-le-script-met-en-œuvre).

**Prédictions non bornées.** Une régression linéaire ne garantit pas que ses prédictions restent dans le support de la cible : deux prédictions de test dépassent 5 sur l'échelle de 1 à 5, la plus haute atteignant 5,18. Les métriques du tableau ci-dessus sont celles du modèle **brut**. Une démonstration secondaire, présentée à part, applique `pmin(5, pmax(1, .))` et en donne les effets ; l'écrêtage est une **option de présentation**, pas une étape d'estimation, et ne reproduit aucune transformation propriétaire de magneticAI. Les métriques principales n'ont pas été remplacées.

**Figures publiées.** Sur les six figures produites par l'exécution, trois sont versionnées dans `examples/figures/` et affichées dans [examples/README.md](examples/README.md#trois-figures-de-la-démonstration) : la courbe de validation croisée, le chemin de régularisation avec le nombre de coefficients non nuls, et la décomposition d'une prédiction. Un recruteur peut donc consulter ces résultats sans installer R. Les six figures restent régénérables en local dans `examples/output/`, répertoire non versionné.

La démonstration réduit le RMSE de test de **37,9 %** par rapport à la moyenne des notes d'entraînement.

---

## 16. Documentation statistique approfondie

Les développements méthodologiques qui ne relèvent pas de la présentation synthétique du projet sont regroupés dans trois documents. Chacun se lit indépendamment.

| Document | Contenu | À consulter pour |
|---|---|---|
| **[docs/model-development.md](docs/model-development.md)** | Évolution de l'architecture d'estimation : deux Elastic Net séquentiels, résidualisation, passage à l'estimation conjointe, limites de la première approche, schéma de comparaison | comprendre pourquoi le modèle retenu est **un** modèle et non deux |
| **[docs/statistical-interpretation.md](docs/statistical-interpretation.md)** | Trois opérations d'échelle (normalisation 1–5 → 0–5, centrage non publié, score sur 10), variations relatives $\beta_j / \beta_0$, importance individuelle et cumulée $\lvert \beta_j \rvert \times n_j$, biais de granularité | lire un coefficient sans lui faire dire ce qu'il ne dit pas |
| **[docs/statistical-segmentation.md](docs/statistical-segmentation.md)** | Quatre modèles spécialisés, constitution des groupes d'âge, lectures exploratoires, limites, et trois voies méthodologiques alternatives | évaluer ce qu'une segmentation de panel peut et ne peut pas établir |

Ces documents ne publient ni les rapports originaux, ni les données individuelles, ni le code historique, ni la table complète des coefficients. Ils prolongent les sections [2](#2-problématique-scientifique), [4](#4-collecte-des-données-et-contrôle-qualité), [5](#5-découverte-et-construction-des-labels--feature-engineering), [8](#8-modélisation-statistique--elastic-net), [9](#9-ajustement-des-coefficients-selon-les-effectifs), [10](#10-résultats-statistiques-et-interprétabilité) et [12](#12-présentation-des-applications).


Le tableau complet, la décomposition de prédiction et les limites figurent dans [examples/README.md](examples/README.md).
