# =============================================================================
#  magneticAI — Démonstration reproductible du modèle statistique
#  Elastic Net sur données synthétiques
# =============================================================================
#
#  CE QUE FAIT CE SCRIPT
#  ---------------------
#  Il rejoue, sur un jeu de données entièrement fictif, la chaîne
#  méthodologique documentée dans le README du dépôt :
#    1. génération de 500 photographies synthétiques décrites par des
#       variables catégorielles (9 familles, modalités déséquilibrées) ;
#    2. analyse exploratoire : distribution de la cible, fréquences des
#       modalités, déséquilibre, modalités rares, corrélation entre
#       variables encodées ;
#    3. Feature Engineering : facteurs, modalités de référence explicites,
#       matrice de plan en variables indicatrices, termes d'interaction ;
#    4. entraînement d'un Elastic Net avec la configuration documentée dans
#       le README : alpha = 0,055, validation croisée 10 folds,
#       lambda.min.ratio = 1e-5, nlambda = 300, sélection lambda.min ;
#    5. évaluation hors échantillon sur un jeu de test de 100 photographies
#       que le modèle n'a jamais vues, avec une référence naïve en
#       comparaison, et vérifications du protocole de séparation ;
#    6. interprétabilité : lecture des coefficients et décomposition
#       numérique complète d'une prédiction.
#
#  CE QUE CE SCRIPT N'EST PAS
#  --------------------------
#  - Ce n'est pas le code de production de magneticAI, qui n'est pas publié.
#  - Aucune donnée réelle n'est utilisée : aucun label, aucune note, aucun
#    effectif, aucun coefficient du modèle de production. Les valeurs qui
#    servent à fabriquer la cible sont des constantes arbitraires, regroupées
#    sous le nom `coefficients_simules` : elles ne sont pas les coefficients
#    du modèle magneticAI.
#  - Les résultats imprimés par ce script appartiennent à cette simulation.
#    Ils ne reproduisent pas, et ne cherchent pas à reproduire, les
#    métriques de production documentées dans le README.
#
#  DÉPENDENCES
#  -----------
#  R (>= 3.6) et le package glmnet. Les graphiques sont produits avec les
#  fonctions graphiques de base de R : aucun autre package n'est nécessaire.
#
#  EXÉCUTION
#  ---------
#      Rscript examples/elastic_net_demo.R
#
#  Les figures PNG sont écrites dans examples/output/ (répertoire non
#  versionné). Toutes les sorties chiffrées sont imprimées dans la console.
# =============================================================================

if (!requireNamespace("glmnet", quietly = TRUE)) {
  stop("Le package 'glmnet' est requis. Installation : install.packages(\"glmnet\")")
}
suppressPackageStartupMessages(library(glmnet))

# -----------------------------------------------------------------------------
# 0. PARAMÈTRES GLOBAUX
# -----------------------------------------------------------------------------

# Une seule graine pour tout le script : les chiffres imprimés en fin
# d'exécution sont reproductibles à l'identique tant que ce fichier n'est pas
# modifié.
set.seed(20261210)

n_photos     <- 500L    # nombre de photographies synthétiques
prop_train   <- 0.80    # fraction d'entraînement ; le reste constitue le test
nfolds       <- 10L     # plis de la validation croisée, appliqués à l'entraînement seul
evals_min    <- 35L     # bornes du nombre d'évaluations simulées par photo
evals_max    <- 45L
bruit_photo  <- 0.40    # écart-type du résidu propre à la photographie
bruit_note   <- 0.95    # désaccord entre deux évaluatrices sur une même photo

# Répertoire de sortie : résolu relativement à l'emplacement du script, pour
# que l'exécution fonctionne depuis la racine du dépôt comme depuis examples/.
arguments <- commandArgs(trailingOnly = FALSE)
marqueur  <- grep("^--file=", arguments, value = TRUE)
racine_script <- if (length(marqueur) == 1L) {
  dirname(normalizePath(sub("^--file=", "", marqueur), winslash = "/"))
} else {
  getwd()
}
dossier_sortie <- file.path(racine_script, "output")
dir.create(dossier_sortie, showWarnings = FALSE, recursive = TRUE)

# Palette alignée sur l'identité visuelle du dépôt (fond sombre, accent or),
# pour que les figures de la démonstration se lisent comme les autres visuels.
noir  <- "#101010"
encre <- "#EDEDED"
or    <- "#D4AF37"
brique <- "#B5573C"
gris   <- "#7A7A7A"

cadre <- function(marges = c(2.2, 0.7, 0)) {
  par(bg = noir, col = noir, col.axis = encre, col.lab = encre,
      col.main = encre, fg = encre, tcl = 0.35, mgp = marges)
}

# Fonctions de mesure — définies explicitement plutôt que via un package, pour
# que leur calcul reste lisible.
rmse <- function(obs, pred) sqrt(mean((obs - pred)^2))
mae  <- function(obs, pred) mean(abs(obs - pred))
# R² "prédictif" : 1 - SSE/SST, avec SST calculé sur les observations évaluées.
r2   <- function(obs, pred) 1 - sum((obs - pred)^2) / sum((obs - mean(obs))^2)

# Étiquettes courtes : les noms de colonnes produits par model.matrix collent
# le préfixe de la famille à la modalité, ce qui devient illisible sur un axe.
codes_familles <- c(expression_faciale = "expr", type_photo = "type",
                    cadrage = "cadre", eclairage = "eclair", orientation = "orient",
                    tenue = "tenue", arriere_plan = "fond", animal = "anim",
                    format_fichier = "fmt")

abreger_simple <- function(nom) {
  hit <- familles[startsWith(nom, familles)]
  if (length(hit) == 0L) return(nom)
  paste0(codes_familles[[hit[1]]], ":", substring(nom, nchar(hit[1]) + 1L))
}

abreger_un <- function(nom) {
  if (grepl(":", nom)) {
    morceaux <- strsplit(nom, ":", fixed = TRUE)[[1]]
    return(paste(vapply(morceaux, abreger_simple, character(1)), collapse = " x "))
  }
  abreger_simple(nom)
}

abreger <- function(noms) vapply(noms, abreger_un, character(1), USE.NAMES = FALSE)

# -----------------------------------------------------------------------------
# 1. JEU DE DONNÉES SYNTHÉTIQUE
# -----------------------------------------------------------------------------
# Chaque photographie fictive est décrite par 9 familles de variables
# catégorielles. Les probabilités sont volontairement déséquilibrées :
# certaines modalités sont rares, comme dans un jeu de données réel.
#
# Convention de lecture : dans chaque vecteur de modalités, LE PREMIER ÉlÉMENT
# est la modalité de référence. Le codage one-hot utilisé plus bas (contraste
# "traitement") exprime donc tous les coefficients comme des écarts à cette
# référence. C'est ce qui rend la lecture d'un coefficient immédiate.

nomme <- function(valeurs, modalites) setNames(valeurs, modalites)

# Vérifie qu'un vecteur de probabilités est bien une loi discrète.
valider_loi <- function(modalites, probabilites) {
  stopifnot(length(modalites) == length(probabilites),
            !anyNA(probabilites),
            abs(sum(probabilites) - 1) < 1e-8)
  invisible(TRUE)
}

# Facteur dont les niveaux sont figés dans l'ordre donné (le premier servant de
# référence). Figera l'ordre des niveaux est indispensable pour que l'encodage
# du jeu de test soit identique à celui du jeu d'entraînement.
tirer_facteur <- function(probabilites) {
  modalites <- names(probabilites)
  factor(sample(modalites, size = n_photos, replace = TRUE,
                prob = as.numeric(probabilites)),
         levels = modalites)
}

# Repès pondérés : `ponderer` multiplie une loi de base par un vecteur de poids
# nommés puis renormalise. Indexer `w` par `names(p)` garantit l'alignement des
# noms, ce que la multiplication vectorielle pure ne ferait pas.
ponderer <- function(p, w) {
  q <- p * w[names(p)]
  q / sum(q)
}

# Recomposer un vecteur de poids à partir d'une liste de contextes ; tout
# contexte non listé conserve des poids neutres.
poids_pour <- function(liste_poids, contexte, neutres) {
  if (contexte %in% names(liste_poids)) liste_poids[[contexte]] else neutres
}

# --- 1.1 Familles indépendantes ---------------------------------------------

niveaux_type_photo <- c("selfie", "portrait_pro", "photo_candid",
                        "photo_groupe", "paysage", "miroir")
prob_type_photo <- nomme(c(0.30, 0.22, 0.18, 0.15, 0.10, 0.05), niveaux_type_photo)
valider_loi(niveaux_type_photo, prob_type_photo)

type_photo <- tirer_facteur(prob_type_photo)

niveaux_expression <- c("sourire_ferme", "neutre", "sourire_dents",
                        "rire_intense", "boudeur", "visage_partiel")
prob_expression <- nomme(c(0.30, 0.25, 0.20, 0.14, 0.08, 0.03), niveaux_expression)
valider_loi(niveaux_expression, prob_expression)

expression_faciale <- tirer_facteur(prob_expression)

niveaux_orientation <- c("face", "trois_quart", "profil", "tourne")
niveaux_tenue <- c("casual", "chemise", "costume", "sport", "soiree", "uniforme")
niveaux_cadrage <- c("buste", "visage_et_cou", "plan_moyen", "plan_large", "tres_serre")
niveaux_eclairage <- c("naturel", "interieur_chaud", "studio",
                       "contre_jour", "tamise", "flash_direct")
niveaux_arriere_plan <- c("interieur_neutre", "exterieur_nature", "ville",
                          "interieur_charge", "fond_uni", "miroir_sdb")
niveaux_animal <- c("sans", "proche", "dans_les_mains")
# 9e famille : purement technique, sans aucun effet sur la note dans le
# processus de génération. Elle sert à observer ce que fait la régularisation
# d'une variable sans signal.
niveaux_format <- c("jpeg", "png", "webp")

# --- 1.2 Familles dépendantes (associations entre caractéristiques) ---------
# Ces dépendances créent une vraie multicolinéarité, celle que le modèle
# régularisé doit absorber. Elles restent des associations : rien ici ne doit
# être lu comme un lien causal.

poids_eclairage <- list(
  portrait_pro = nomme(c(0.6, 0.6, 3.0, 0.7, 0.8, 1.2), niveaux_eclairage),
  miroir       = nomme(c(0.4, 2.5, 0.3, 0.5, 1.6, 2.0), niveaux_eclairage),
  selfie       = nomme(c(1.2, 1.4, 0.3, 1.3, 1.1, 0.6), niveaux_eclairage),
  paysage      = nomme(c(2.4, 0.5, 0.1, 2.0, 0.4, 0.2), niveaux_eclairage)
)
neutres <- rep(1, length(niveaux_eclairage)); names(neutres) <- niveaux_eclairage

base_eclairage <- nomme(c(0.34, 0.22, 0.16, 0.12, 0.10, 0.06), niveaux_eclairage)
valider_loi(niveaux_eclairage, base_eclairage)
eclairage <- factor(vapply(as.character(type_photo), function(ctx) {
  p <- ponderer(base_eclairage, poids_pour(poids_eclairage, ctx, neutres))
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_eclairage)

poids_tenue <- list(
  portrait_pro = nomme(c(0.4, 2.6, 3.2, 0.3, 1.2, 1.5), niveaux_tenue),
  selfie       = nomme(c(2.2, 0.8, 0.4, 1.8, 0.3, 0.8), niveaux_tenue),
  photo_groupe = nomme(c(2.0, 1.2, 0.6, 1.6, 0.5, 1.4), niveaux_tenue)
)
neutres_tenue <- rep(1, length(niveaux_tenue)); names(neutres_tenue) <- niveaux_tenue

base_tenue <- nomme(c(0.34, 0.24, 0.18, 0.12, 0.08, 0.04), niveaux_tenue)
valider_loi(niveaux_tenue, base_tenue)
tenue <- factor(vapply(as.character(type_photo), function(ctx) {
  p <- ponderer(base_tenue, poids_pour(poids_tenue, ctx, neutres_tenue))
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_tenue)

poids_cadrage <- list(
  selfie       = nomme(c(1.1, 2.8, 0.6, 0.2, 2.6), niveaux_cadrage),
  portrait_pro = nomme(c(2.2, 1.6, 1.0, 0.4, 0.5), niveaux_cadrage),
  photo_groupe = nomme(c(0.7, 0.2, 1.8, 3.5, 0.1), niveaux_cadrage),
  paysage      = nomme(c(0.4, 0.2, 1.6, 4.0, 0.1), niveaux_cadrage),
  miroir       = nomme(c(1.6, 1.2, 1.4, 0.5, 0.6), niveaux_cadrage)
)
neutres_cadrage <- rep(1, length(niveaux_cadrage)); names(neutres_cadrage) <- niveaux_cadrage

base_cadrage <- nomme(c(0.30, 0.26, 0.20, 0.15, 0.09), niveaux_cadrage)
valider_loi(niveaux_cadrage, base_cadrage)
cadrage <- factor(vapply(as.character(type_photo), function(ctx) {
  p <- ponderer(base_cadrage, poids_pour(poids_cadrage, ctx, neutres_cadrage))
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_cadrage)

# L'arrière-plan dépend du type de photo ET de la tenue : deux sources de
# poids combinés par produit, puis renormalisées.
poids_plan_type <- list(
  miroir       = nomme(c(0.4, 0.2, 0.3, 0.8, 0.5, 6.0), niveaux_arriere_plan),
  selfie       = nomme(c(1.4, 0.9, 1.2, 1.5, 0.8, 1.0), niveaux_arriere_plan),
  portrait_pro = nomme(c(2.6, 0.5, 0.6, 0.4, 1.8, 0.2), niveaux_arriere_plan),
  paysage      = nomme(c(0.3, 3.5, 1.8, 0.3, 0.6, 0.1), niveaux_arriere_plan),
  photo_candid = nomme(c(1.0, 1.4, 1.6, 1.4, 0.5, 0.3), niveaux_arriere_plan)
)
poids_plan_tenue <- list(
  costume = nomme(c(2.2, 0.6, 0.8, 0.5, 1.4, 0.3), niveaux_arriere_plan),
  soiree  = nomme(c(1.6, 0.5, 0.9, 1.2, 1.6, 0.3), niveaux_arriere_plan),
  sport   = nomme(c(0.7, 2.0, 1.3, 0.6, 0.6, 0.4), niveaux_arriere_plan)
)
neutres_plan <- rep(1, length(niveaux_arriere_plan)); names(neutres_plan) <- niveaux_arriere_plan

base_plan <- nomme(c(0.30, 0.22, 0.18, 0.14, 0.10, 0.06), niveaux_arriere_plan)
valider_loi(niveaux_arriere_plan, base_plan)
arriere_plan <- factor(vapply(seq_len(n_photos), function(i) {
  w <- poids_pour(poids_plan_type, as.character(type_photo[i]), neutres_plan) *
       poids_pour(poids_plan_tenue, as.character(tenue[i]), neutres_plan)
  p <- ponderer(base_plan, w)
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_arriere_plan)

# Orientation : un selfie est plus souvent de face, une photo volée plus
# souvent de profil ou détournée.
poids_orientation <- list(
  selfie       = nomme(c(2.0, 1.6, 0.5, 0.4), niveaux_orientation),
  portrait_pro = nomme(c(1.6, 2.0, 0.8, 0.3), niveaux_orientation),
  photo_candid = nomme(c(0.6, 1.0, 2.4, 2.2), niveaux_orientation),
  photo_groupe = nomme(c(1.8, 1.2, 1.2, 0.6), niveaux_orientation)
)
neutres_orientation <- rep(1, 4); names(neutres_orientation) <- niveaux_orientation

base_orientation <- nomme(c(0.40, 0.33, 0.17, 0.10), niveaux_orientation)
valider_loi(niveaux_orientation, base_orientation)
orientation <- factor(vapply(as.character(type_photo), function(ctx) {
  p <- ponderer(base_orientation, poids_pour(poids_orientation, ctx, neutres_orientation))
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_orientation)

# Animal : plus souvent tenu en main quand l'expression est très positive.
prob_animal <- nomme(c(0.78, 0.15, 0.07), niveaux_animal)
valider_loi(niveaux_animal, prob_animal)
poids_animal <- list(rire_intense = nomme(c(0.6, 1.2, 2.6), niveaux_animal))
neutres_animal <- rep(1, 3); names(neutres_animal) <- niveaux_animal

base_animal <- prob_animal
animal <- factor(vapply(as.character(expression_faciale), function(ctx) {
  p <- ponderer(base_animal, poids_pour(poids_animal, ctx, neutres_animal))
  sample(names(p), 1L, prob = p)
}, character(1)), levels = niveaux_animal)

# Format de fichier : tirage indépendant, aucun effet simulé sur la note.
prob_format <- nomme(c(0.55, 0.30, 0.15), niveaux_format)
valider_loi(niveaux_format, prob_format)
format_fichier <- tirer_facteur(prob_format)

# --- 1.3 Cible simulée ------------------------------------------------------
# coefficients_simules : constantes ARBITRAIRES de simulation. Elles fixent la
# façon dont la note fictive est fabriquée ; elles ne sont pas les
# coefficients du modèle de production magneticAI, qui ne sont pas publiés.
# Les modalités de référence (sourire_ferme, selfie, buste, naturel, face,
# casual, interieur_neutre, sans) y figurent à 0 : leur effet est porté par la
# constante, ce qui est exactement ce que fait un codage avec référence.
coefficients_simules <- c(
  # expression faciale (référence : sourire_ferme = 0)
  neutre = -0.15, sourire_dents = 0.45, rire_intense = 0.30,
  boudeur = -0.55, visage_partiel = -0.75,
  # type de photographie (référence : selfie = 0)
  portrait_pro = 0.40, photo_candid = 0.10, photo_groupe = -0.05,
  paysage = 0.20, miroir = -0.55,
  # cadrage (référence : buste = 0)
  visage_et_cou = -0.30, plan_moyen = 0.15, plan_large = 0.25,
  tres_serre = -0.55,
  # éclairage (référence : naturel = 0)
  interieur_chaud = 0.10, studio = 0.30, contre_jour = -0.25,
  tamise = -0.30, flash_direct = -0.45,
  # orientation (référence : face = 0)
  trois_quart = 0.20, profil = 0.05, tourne = -0.40,
  # tenue (référence : casual = 0)
  chemise = 0.25, costume = 0.45, sport = -0.10, soiree = 0.15,
  uniforme = -0.15,
  # arrière-plan (référence : interieur_neutre = 0)
  exterieur_nature = 0.15, ville = 0.00, interieur_charge = -0.25,
  fond_uni = 0.20, miroir_sdb = -0.60,
  # animal (référence : sans = 0)
  proche = 0.10, dans_les_mains = 0.35,
  # format de fichier : aucune entrée — variable sans signal, volontairement.
  constante = 3.30
)

# Somme des effets principaux pour une famille donnée (modalité non listée = 0).
effets <- function(famille) {
  v <- coefficients_simules[as.character(famille)]
  v[is.na(v)] <- 0
  as.numeric(v)
}

# Effets d'interaction simulés : deux combinaisons précises qui ne sont pas la
# somme des effets principaux.
iat_selfie_serre    <- as.numeric(type_photo == "selfie" & cadrage == "tres_serre")
iat_portrait_studio <- as.numeric(type_photo == "portrait_pro" & eclairage == "studio")

note_latente <- coefficients_simules[["constante"]] +
  effets(expression_faciale) + effets(type_photo) + effets(cadrage) +
  effets(eclairage) + effets(orientation) + effets(tenue) +
  effets(arriere_plan) + effets(animal) +
  (-0.35) * iat_selfie_serre + 0.30 * iat_portrait_studio +
  rnorm(n_photos, 0, bruit_photo)

# La cible n'est pas la note latente : c'est une MOYENNE d'évaluations
# individuelles sur l'échelle de collecte 1–5, comme dans le projet réel.
# Cette étape ajoute un bruit d'échantillonnage propre à chaque photographie.
n_evals <- sample(evals_min:evals_max, n_photos, replace = TRUE)
note_moyenne <- numeric(n_photos)
for (i in seq_len(n_photos)) {
  notes_i <- round(note_latente[i] + rnorm(n_evals[i], 0, bruit_note))
  notes_i <- pmin(5L, pmax(1L, notes_i))   # clamp sur l'échelle de collecte
  note_moyenne[i] <- mean(notes_i)
}

photos <- data.frame(
  id                  = sprintf("PH%03d", seq_len(n_photos)),
  expression_faciale  = expression_faciale,
  type_photo          = type_photo,
  cadrage             = cadrage,
  eclairage           = eclairage,
  orientation         = orientation,
  tenue               = tenue,
  arriere_plan        = arriere_plan,
  animal              = animal,
  format_fichier      = format_fichier,
  note                = note_moyenne,
  n_evals             = n_evals,
  stringsAsFactors    = FALSE
)

# -----------------------------------------------------------------------------
# 2. ANALYSE EXPLORATOIRE
# -----------------------------------------------------------------------------

cat("\n=== 1. JEU DE DONNÉES SYNTHÉTIQUE ===\n")
cat(sprintf("Photographies fictives        : %d\n", nrow(photos)))
cat(sprintf("Évaluations simulées (total)  : %d\n", sum(photos$n_evals)))
cat(sprintf("Évaluations par photo         : min %d, médiane %.1f, max %d\n",
            min(photos$n_evals), median(photos$n_evals), max(photos$n_evals)))
cat(sprintf("Cible (note moyenne 1–5)      : min %.2f, moyenne %.3f, max %.2f, écart-type %.3f\n",
            min(photos$note), mean(photos$note), max(photos$note), sd(photos$note)))

familles <- c("expression_faciale", "type_photo", "cadrage", "eclairage",
              "orientation", "tenue", "arriere_plan", "animal", "format_fichier")

# Tri des modalités par effectif : met en évidence le déséquilibre et les
# modalités rares, qui sont le problème central d'un encodage one-hot.
effectifs_famille <- function(famille) {
  t <- table(photos[[famille]])
  sort(t, decreasing = TRUE)
}
eff <- lapply(familles, effectifs_famille)
names(eff) <- familles

cat("\nEffectifs par famille (modalité de référence en tête de chaque bloc) :\n")
for (f in familles) {
  proportions <- as.numeric(eff[[f]]) / n_photos * 100
  ligne <- paste0(names(eff[[f]]), " ", sprintf("%d (%.1f%%)", as.integer(eff[[f]]), proportions))
  cat(sprintf("  %-19s %s\n", f, paste(ligne, collapse = " | ")))
}

# Modalité la plus rare du jeu, et nombre de modalités à effectif faible :
# c'est ce qui rend une variable difficile à estimer, indépendamment de la
# régularisation.
effectifs_tous <- do.call(rbind, lapply(familles, function(f) {
  t <- table(photos[[f]])
  data.frame(famille = f, modalite = names(t), effectif = as.integer(t),
             stringsAsFactors = FALSE)
}))
effectifs_tous$libelle <- paste0(codes_familles[effectifs_tous$famille], ":",
                                 effectifs_tous$modalite)
effectifs_tous <- effectifs_tous[order(effectifs_tous$effectif), ]

tous_effectifs <- effectifs_tous$effectif
n_rares <- sum(tous_effectifs < 25)
cat(sprintf("\nModalités rares (effectif < 25 photographies) : %d sur %d\n",
            n_rares, length(tous_effectifs)))
cat(sprintf("Effectif minimal observé : %d (%s)\n", min(tous_effectifs),
            effectifs_tous$libelle[1]))

# Figure 1 — exploration : cible, puis modalités les plus faibles. Le
# déséquilibre et les effectifs faibles sont le problème que la régularisation
# devra traiter, ils méritent leur propre panneau.
png(file.path(dossier_sortie, "01_exploration.png"), width = 1400, height = 820, res = 110)
cadre()
par(mfrow = c(1, 2))
hist(photos$note, breaks = seq(1, 5, by = 0.25), col = or, border = noir,
     main = "Distribution de la cible synthétique",
     xlab = "Note moyenne fictive (échelle de collecte 1 à 5)", ylab = "Photographies")
abline(v = mean(photos$note), col = encre, lty = 2, lwd = 2)
legend("topright", legend = sprintf("moyenne %.2f", mean(photos$note)),
       col = encre, lty = 2, bty = "n", text.col = encre)

rares <- head(effectifs_tous, 15L)
barplot(rev(rares$effectif), names.arg = rev(rares$libelle), horiz = TRUE, las = 1,
        cex.names = 0.72, col = ifelse(rev(rares$effectif) < 25, brique, or),
        border = noir, main = "Quinze modalités les plus rares",
        xlab = "Photographies", space = FALSE)
abline(v = 25, col = encre, lwd = 2, lty = 2)
legend("topright", legend = "seuil 25 photographies", col = encre, lty = 2,
       bty = "n", text.col = encre, cex = 0.8)
invisible(dev.off())

# -----------------------------------------------------------------------------
# 3. SÉPARATION ENTRAÎNEMENT / TEST
# -----------------------------------------------------------------------------
# Le jeu de test est tiré au sort, puis mis de côté. Il n'intervient ni dans
# l'encodage décidé à partir de l'entraînement, ni dans le choix de lambda, ni
# dans l'ajustement. Il ne sert qu'une fois, à la fin, pour l'évaluation.
#
# `createDataPartition` n'est pas disponible sans caret : un tirage simple
# suffit ici, la cible étant continue et les familles nombreuses.

idx_train <- sort(sample.int(n_photos, as.integer(round(prop_train * n_photos))))
train <- photos[idx_train, ]
test  <- photos[-idx_train, ]

y_train <- train$note
y_test  <- test$note

cat(sprintf("\n=== 2. SÉPARATION ===\nntrain = %d | ntest = %d\n", nrow(train), nrow(test)))
cat(sprintf("Note moyenne — train %.4f | test %.4f\n", mean(y_train), mean(y_test)))

# -----------------------------------------------------------------------------
# 4. FEATURE ENGINEERING : ENCODAGE ONE-HOT ET INTERACTIONS
# -----------------------------------------------------------------------------
# Choix de conception, commentés un par un :
#
# (a) Contraste "traitement" (contr.treatment), celui par défaut de R : la
#     première modalité de chaque facteur est la référence, les autres
#     coefficients s'interprètent comme des écarts à cette référence.
# (b) L'ordonnancement des niveaux vient des niveaux de l'entraînement, et est
#     imposé au jeu de test. Sans cela, une modalité absente du test créerait
#     des colonnes différentes d'un côté et de l'autre, et predict()
#     échouerait ou silencierait une erreur.
# (c) Les interactions sont limitées à celles qui ont un sens métier, plutôt
#     que d'engendrer toutes les paires possibles : avec 9 familles, le
#     produit exhaustif dépasserait largement le nombre d'observations.
# (d) Une interaction croisée complète éclairage:orientation est incluse sans
#     effet simulé : elle sert à observer la réduction à zéro de colonnes sans
#     signal.

formule <- ~ expression_faciale + type_photo + cadrage + eclairage +
  orientation + tenue + arriere_plan + animal + format_fichier +
  eclairage:orientation + iat_selfie_serre + iat_portrait_studio

# Colonnes de la matrice de plan (sans la colonne d'intercept : glmnet gère sa
# propre constante avec intercept = TRUE, son comportement par défaut).
encoder <- function(donnees) {
  mm <- model.matrix(formule, data = donnees)
  as.matrix(mm[, colnames(mm) != "(Intercept)", drop = FALSE])
}

# Imposer les niveaux de l'entraînement à un nouveau jeu de données.
contrainte_niveaux <- function(reference, nouvelles_donnees) {
  out <- nouvelles_donnees
  for (f in familles) {
    manquantes <- setdiff(as.character(nouvelles_donnees[[f]]), levels(reference[[f]]))
    if (length(manquantes) > 0L) {
      stop(sprintf("Modalité(s) non vue(s) à l'entraînement dans %s : %s",
                   f, paste(manquantes, collapse = ", ")))
    }
    out[[f]] <- factor(as.character(nouvelles_donnees[[f]]), levels = levels(reference[[f]]))
  }
  # Colonnes calculées à partir des niveaux : identiques par construction.
  out$iat_selfie_serre    <- as.numeric(out$type_photo == "selfie" & out$cadrage == "tres_serre")
  out$iat_portrait_studio <- as.numeric(out$type_photo == "portrait_pro" & out$eclairage == "studio")
  out
}

train_e <- contrainte_niveaux(train, train)
test_e  <- contrainte_niveaux(train, test)   # niveaux imposés depuis l'entraînement

X_train <- encoder(train_e)
X_test  <- encoder(test_e)

# Alignement explicite du schéma du test sur celui de l'entraînement : colonnes
# manquantes recréées à 0, colonnes en trop supprimées, ordre imposé. C'est la
# seule garantie robuste d'un encodage identique en production comme ici.
aligner_schema <- function(reference, matrice) {
  attendues <- colnames(reference)
  for (nom in setdiff(attendues, colnames(matrice))) matrice[, nom] <- 0
  matrice <- matrice[, attendues, drop = FALSE]
  matrice
}
X_test <- aligner_schema(X_train, X_test)

# Colonnes de variance nulle à l'entraînement : une modalité, ou une
# interaction de modalités, peut ne jamais apparaître dans les 400 lignes.
# glmnet standardise les colonnes ; une colonne constante serait divisée par un
# écart-type nul. On l'écarte, et le test est aligné sur le même schéma.
var_train <- apply(X_train, 2, var)
colonnes_conservees <- var_train > 0
if (any(!colonnes_conservees)) {
  cat(sprintf("\nColonnes à variance nulle écartées : %s\n",
              paste(colnames(X_train)[!colonnes_conservees], collapse = ", ")))
}
X_train <- X_train[, colonnes_conservees, drop = FALSE]
X_test  <- aligner_schema(X_train, X_test)

stopifnot(identical(colnames(X_train), colnames(X_test)))
stopifnot(nrow(X_train) == length(y_train), nrow(X_test) == length(y_test))

cat(sprintf("\n=== 3. ENCODAGE ===\nVariables indicatrices après encodage : %d\n", ncol(X_train)))
cat(sprintf("Observations d'entraînement : %d | rapport variables/observations : %.2f\n",
            nrow(X_train), ncol(X_train) / nrow(X_train)))

# Matrice de corrélation entre variables indicatrices. En présence d'un
# codage one-hot, les modalités d'une même famille sont corrélées
# négativement (somme égale à 1) : c'est structurel, pas un artefact.
cor_train <- suppressWarnings(cor(X_train))
paires <- which(lower.tri(cor_train), arr.ind = TRUE)
paires <- paires[order(-abs(cor_train[paires])), ]
top_paires <- head(paires, 10L)

cat("\nCorrélations les plus fortes entre variables indicatrices (entraînement) :\n")
for (k in seq_len(nrow(top_paires))) {
  i <- top_paires[k, 1]; j <- top_paires[k, 2]
  cat(sprintf("  %+.3f  %s  ~  %s\n", cor_train[i, j], abreger(colnames(X_train)[i]),
              abreger(colnames(X_train)[j])))
}

# Figure 2 — corrélations entre variables encodées, en deux volets
#
# Volet gauche : la matrice complète. Les blocs visibles correspondent aux
# familles : deux modalités d'une même famille sont corrélées négativement par
# construction (leur somme vaut 1 sur chaque ligne). Cette corrélation-là est
# structurelle, elle n'apprend rien sur les données.
#
# Volet droit : les corrélations les plus fortes ENTRE familles différentes.
# Ce sont elles qui traduisent les associations réelles entre caractéristiques,
# et donc la multicolinéarité que la pénalisation L2 doit absorber.
pal <- colorRampPalette(c(brique, noir, or))(64)
etiquettes <- abreger(colnames(X_train))

famille_de <- function(nom) {
  if (grepl(":", nom) || startsWith(nom, "iat_")) return("interactions")
  hit <- familles[startsWith(nom, familles)]
  if (length(hit) == 0L) return("autres")
  hit[1]
}
affectation <- vapply(colnames(X_train), famille_de, character(1))
courses <- rle(affectation)
fins <- cumsum(courses$lengths)
debut <- fins - courses$lengths + 1L
centres <- (debut + fins) / 2
n_var <- ncol(cor_train)

png(file.path(dossier_sortie, "02_correlations.png"), width = 1500, height = 820, res = 110)
cadre()
par(mfrow = c(1, 2), mgp = c(2.0, 0.6, 0), mar = c(4.4, 6.2, 2.6, 1.2))

image(1:n_var, 1:n_var, cor_train, col = pal, axes = FALSE, xlab = "", ylab = "",
      xlim = c(0.5, n_var + 0.5), ylim = c(-6.5, n_var + 0.5),
      main = "Matrice de corrélation (blocs = familles)")
if (length(debut) > 1L) {
  abline(v = debut[-1] - 0.5, h = debut[-1] - 0.5, col = gris, lty = 3)
}
nom_court <- function(x) {
  code <- codes_familles[x]
  if (is.na(code)) x else code
}
text(0.5, centres, vapply(courses$values, nom_court, character(1)), pos = 2,
     cex = 0.72, col = encre, xpd = NA)
bande <- seq(-1, 1, length.out = length(pal) + 1L)
rect(n_var * 0.25, -5, n_var * 0.75, -3.6, col = NA, border = NA)
for (k in seq_along(pal)) {
  x0 <- n_var * 0.25 + (k - 1L) * n_var * 0.5 / length(pal)
  rect(x0, -5.2, x0 + n_var * 0.5 / length(pal), -3.8, col = pal[k], border = NA)
}
axis(1, at = n_var * c(0.25, 0.5, 0.75), labels = c("-1", "0", "+1"),
     line = -0.2, cex.axis = 0.7)
mtext("corrélation", side = 1, line = 1.4, cex = 0.7)

croisees <- which(lower.tri(cor_train), arr.ind = TRUE)
# Seules les variables principales comptent ici : une colonne d'interaction est
# construite à partir de ses deux effets principaux, elle leur est donc
# fortement corrélée par construction. Ce n'est pas une association observée.
principales <- !grepl(":", colnames(X_train)) & !startsWith(colnames(X_train), "iat_")
selection <- principales[croisees[, 1]] & principales[croisees[, 2]] &
  affectation[croisees[, 1]] != affectation[croisees[, 2]]
croisees <- croisees[selection, , drop = FALSE]
forces <- cor_train[croisees]
croisees <- croisees[order(-abs(forces)), , drop = FALSE]
top <- head(croisees, 12L)
libelles <- paste(etiquettes[top[, 1]], etiquettes[top[, 2]], sep = "  ~  ")
valeurs <- rev(cor_train[top])
barplot(valeurs, names.arg = rev(libelles), horiz = TRUE, las = 1, cex.names = 0.58,
        col = ifelse(valeurs >= 0, or, brique), border = noir,
        main = "Associations les plus fortes entre familles",
        xlab = "Coefficient de corrélation", space = FALSE)
abline(v = 0, col = encre, lwd = 2)
invisible(dev.off())

# -----------------------------------------------------------------------------
# 5. ENTRAÎNEMENT — ELASTIC NET, VÉRIFICATIONS DU PROTOCOLE, ÉVALUATION
# -----------------------------------------------------------------------------
# Configuration strictement limitée au jeu d'entraînement. La validation
# croisée interne à cv.glmnet découpe X_train/y_train en 10 folds ; le jeu de
# test n'y participe pas.
#
# Le README documente, pour le modèle de production : alpha = 0,055,
# 10 folds, lambda.min.ratio = 1e-5, nlambda = 300, lambda.min. Ces
# hyperparamètres sont reproduits tels quels — ce sont les seuls éléments
# communs à la démonstration et au modèle historique.

fit <- cv.glmnet(
  x                = X_train,
  y                = y_train,
  alpha            = 0.055,
  nfolds           = nfolds,
  lambda.min.ratio = 1e-5,
  nlambda          = 300L,
  type.measure     = "mse"
)

pred_train <- as.numeric(predict(fit, newx = X_train, s = "lambda.min"))
pred_test  <- as.numeric(predict(fit, newx = X_test,  s = "lambda.min"))

# Référence naïve : la moyenne du jeu d'entraînement, répétée pour chaque
# photographie de test. Toute valeur ajoutée du modèle se mesure à cette
# référence, pas à zéro.
#
# Point de lecture : le R² de cette référence peut devenir négatif hors
# échantillon. Le R² est rapporté à la moyenne du jeu que l'on évalue, et la
# moyenne du test diffère légèrement de celle de l'entraînement. Une
# prédiction constante n'a donc pas mécaniquement un R² de 0 sur le test.
pred_naif_train <- rep(mean(y_train), length(y_train))
pred_naif_test  <- rep(mean(y_train), length(y_test))

# lambda.1se : valeur la plus régularisée dont l'erreur croisée moyenne reste à
# moins d'une erreur standard du minimum. fit$cvsd est cette erreur standard :
# l'écart-type des erreurs entre les 10 plis, divisé par racine(10). Reportée en
# diagnostic secondaire, elle n'est pas le modèle retenu.
pred_1se_test <- as.numeric(predict(fit, newx = X_test, s = "lambda.1se"))

mesures <- data.frame(
  approche = c("Reference naive (moyenne du train)", "Elastic Net (lambda.min)"),
  RMSE_test  = c(rmse(y_test, pred_naif_test),  rmse(y_test, pred_test)),
  MAE_test   = c(mae(y_test, pred_naif_test),   mae(y_test, pred_test)),
  R2_test    = c(r2(y_test, pred_naif_test),    r2(y_test, pred_test)),
  stringsAsFactors = FALSE
)

coeff <- as.matrix(coef(fit, s = "lambda.min"))[, 1]
constante <- coeff["(Intercept)"]
beta <- coeff[names(coeff) != "(Intercept)"]
n_non_nuls <- sum(beta != 0)
n_nuls     <- sum(beta == 0)

resultats <- list(
  lambda_min = as.numeric(fit$lambda.min),
  lambda_1se = as.numeric(fit$lambda.1se),
  rmse_cv    = sqrt(min(fit$cvm)),
  rmse_train = rmse(y_train, pred_train),
  rmse_test  = rmse(y_test, pred_test),
  mae_test   = mae(y_test, pred_test),
  r2_train   = r2(y_train, pred_train),
  r2_test    = r2(y_test, pred_test),
  rmse_naif  = rmse(y_test, pred_naif_test),
  rmse_1se   = rmse(y_test, pred_1se_test)
)

cat("\n=== 4. ENTRAÎNEMENT ET SÉLECTION D'HYPERPARAMÈTRE ===\n")
cat(sprintf("alpha                : 0,055\n"))
cat(sprintf("validation croisée   : %d folds, uniquement sur le jeu d'entraînement\n", nfolds))
cat(sprintf("grille de lambda     : %d valeurs retenées sur 300 demandées (lambda.min.ratio = 1e-5)\n",
            length(fit$lambda)))
cat(sprintf("lambda.min           : %.6f  (CV RMSE = %.4f)\n", resultats$lambda_min, resultats$rmse_cv))
cat(sprintf("lambda.1se           : %.6f  (diagnostic secondaire)\n", resultats$lambda_1se))
cat(sprintf("coefficients non nuls : %d sur %d | mis à zéro : %d\n",
            n_non_nuls, length(beta), n_nuls))

# --- Vérifications du protocole ----------------------------------------------
#
# L'absence de fuite de données ne SE LIT PAS sur les résultats. Un ordre de RMSE
# (ajustement < validation croisée < test) est ce que produit en général un
# protocole sain, mais il n'en est pas la preuve : un protocole fautif peut très
# bien donner des courbes bien ordonnées, et un protocole correct peut donner des
# courbes désordonnées par simple hasard d'échantillonnage. La preuve est du côté
# du protocole et du code, donc elle se vérifie là, pas dans les métriques.
#
# Chaque ligne ci-dessous est une assertion : si la condition échoue, le script
# s'arrête. Aucune de ces vérifications ne consomme de nombre aléatoire, elles ne
# déplacent donc pas la graine et ne modifient aucun résultat.

verifier <- function(libelle, condition) {
  if (!isTRUE(condition)) stop(paste("VERIFICATION ECHOUÉE —", libelle))
  cat(sprintf("  OK    %s\n", libelle))
}

cat("\n=== 5. VÉRIFICATIONS DU PROTOCOLE (aucune fuite de données) ===\n")

# 1. Séparation entraînement / test effectuée AVANT toute transformation apprise
#    des données : les jeux sont disjoints, et les niveaux de facteurs utilisés
#    pour encoder viennent du seul jeu d'entraînement.
verifier("jeux disjoints et exhaustifs (aucune photographie dans les deux)",
         !any(train$id %in% test$id) && nrow(train) + nrow(test) == n_photos)
verifier("niveaux de facteurs figés à partir de l'entraînement seul",
         all(vapply(familles, function(f)
           all(as.character(test[[f]]) %in% levels(train_e[[f]])), logical(1))))

# 2. Validation croisée strictement interne au jeu d'entraînement : l'appel
#    enregistré par cv.glmnet ne porte que sur X_train/y_train, et nulle part le
#    jeu de test n'y apparaît.
appel_cv <- paste(deparse(fit$call), collapse = " ")
verifier(sprintf("validation croisée à %d folds sur les %d lignes d'entraînement seul",
                 nfolds, nrow(X_train)),
         grepl("X_train", appel_cv) && grepl("y_train", appel_cv) &&
           !grepl("X_test", appel_cv) && !grepl("y_test", appel_cv))

# 3. Aucun hyperparamètre choisi à partir du jeu de test : lambda.min est
#    l'argument de la grille qui minimise une erreur calculée sur les folds
#    d'entraînement, et la grille elle-même est issue du seul entraînement.
verifier("lambda.min = argument minimisant la courbe de validation croisée interne",
         identical(as.numeric(fit$lambda.min), as.numeric(fit$lambda[which.min(fit$cvm)])))
verifier("courbe croisée et grille de meme longueur (aucun point de test)",
         length(fit$cvm) == length(fit$lambda) && length(fit$nzero) == length(fit$lambda))

# 4. Encodage cohérent des deux côtés : même schéma de colonnes, même ordre,
#    valeurs indicatrices.
verifier("schéma de colonnes identique entre entraînement et test",
         identical(colnames(X_train), colnames(X_test)))
verifier("toutes les colonnes sont des indicatrices 0/1",
         all(X_train %in% c(0, 1)) && all(X_test %in% c(0, 1)))

# 5. Aucune contamination de la variable cible : ni la note moyenne, ni le
#    nombre d'évaluations n'entrent dans la matrice de variables.
verifier("la cible et l'effectif d'évaluations sont absents des variables explicatives",
         !any(c("note", "n_evals") %in% colnames(X_train)))

# 6. Aucune variable construite à partir des notes : toute colonne explicative
#    est soit une modalité d'une des neuf familles de labels, soit l'une des deux
#    interactions entre labels déclarées en tête de la formule.
autorisees <- c(familles, "iat_selfie_serre", "iat_portrait_studio")
hors_perimetre <- colnames(X_train)[
  !vapply(colnames(X_train), function(nm) any(startsWith(nm, autorisees)), logical(1))]
verifier("toutes les variables explicatives dérivent des seuls labels",
         length(hors_perimetre) == 0)
verifier("les deux interactions sont reproductibles à partir des labels seuls",
         all(X_train[, "iat_selfie_serre"] ==
             as.numeric(train$type_photo == "selfie" & train$cadrage == "tres_serre")) &&
           all(X_train[, "iat_portrait_studio"] ==
               as.numeric(train$type_photo == "portrait_pro" & train$eclairage == "studio")))

# Le point 6 mérite une précision : la cible de cette démonstration EST construite
# à partir des notes, puisqu'elle en est la moyenne. C'est son rôle. Ce qui ne
# doit pas l'être, ce sont les variables explicatives — et c'est ce que les deux
# dernières assertions contrôlent.

# --- Prédictions brutes et bornées -------------------------------------------
#
# Une régression linéaire ne contraint pas ses sorties à l'intervalle de la
# variable cible : rien n'empêche une prédiction de descendre sous 1 ou de monter
# au-dessus de 5. Les métriques principales de la démonstration restent donc
# calculées sur les prédictions BRUTES. Le bornage ci-dessous est une
# démonstration secondaire, présentée à part, et non une correction du modèle :
# il ne remplace aucun chiffre principal.
#
# Ce bornage n'a pas non plus de lien avec la transformation qui produit le score
# affiché dans l'application magneticAI : cette transformation n'est pas publiée,
# et aucune équivalence n'est affirmée ici.
pred_test_borne <- pmin(5, pmax(1, pred_test))
n_ecretes <- sum(pred_test < 1) + sum(pred_test > 5)

cat("\n=== 6. ÉVALUATION ===\n")
cat(sprintf("  RMSE ajustement (train)          : %.4f\n", resultats$rmse_train))
cat(sprintf("  RMSE validation croisée (train)  : %.4f\n", resultats$rmse_cv))
cat(sprintf("  RMSE test (hors échantillon)     : %.4f\n", resultats$rmse_test))
cat(sprintf("  MAE  test (hors échantillon)     : %.4f\n", resultats$mae_test))
cat(sprintf("  R2   ajustement (train)          : %.4f\n", resultats$r2_train))
cat(sprintf("  R2   test (hors échantillon)     : %.4f\n", resultats$r2_test))
cat(sprintf("  Référence naïve, RMSE test       : %.4f\n", resultats$rmse_naif))
cat(sprintf("  lambda.1se, RMSE test            : %.4f\n", resultats$rmse_1se))
cat(sprintf("  Réduction du RMSE test vs naïf   : %.1f %%\n",
            (1 - resultats$rmse_test / resultats$rmse_naif) * 100))
# Plage des prédictions : le point de départ de la démonstration secondaire qui
# suit. Un modèle linéaire sur une moyenne de notes n'est pas borné à l'intervalle
# 1–5 : rien n'empêche une prédiction de sortir du support observé. C'est une
# limite connue de la régression linéaire sur une cible agrégée, pas un bug.
cat(sprintf("  plage des prédictions sur le test : %.2f à %.2f (cible observée : %.2f à %.2f)\n",
            min(pred_test), max(pred_test), min(y_test), max(y_test)))

cat("\nComparaison sur le jeu de test, jamais vu pendant l'ajustement :\n")
cat(sprintf("  %-34s  RMSE %.4f | MAE %.4f | R2 %.4f\n",
            mesures$approche[1], mesures$RMSE_test[1], mesures$MAE_test[1], mesures$R2_test[1]))
cat(sprintf("  %-34s  RMSE %.4f | MAE %.4f | R2 %.4f\n",
            mesures$approche[2], mesures$RMSE_test[2], mesures$MAE_test[2], mesures$R2_test[2]))

# --- Démonstration secondaire : prédictions bornées -------------------------
#
# Les chiffres ci-dessus restent la référence de la démonstration : ils mesurent
# le modèle tel qu'il est estimé. Le bornage est présenté séparément, parce qu'il
# répond à une question différente — que fait-on des sorties hors de l'intervalle
# de la cible ? — et parce qu'un indicateur obtenu après écrêtage ne caractérise
# plus le même estimateur.
rmse_borne <- rmse(y_test, pred_test_borne)
mae_borne  <- mae(y_test, pred_test_borne)
r2_borne   <- r2(y_test, pred_test_borne)

cat("\nDémonstration secondaire — mêmes prédictions écrêtées dans [1, 5] :\n")
cat(sprintf("  sous 1 : %d | au-dessus de 5 : %d | soit %d sur %d (%.1f %%)\n",
            sum(pred_test < 1), sum(pred_test > 5), n_ecretes, length(pred_test),
            100 * n_ecretes / length(pred_test)))
cat(sprintf("  Elastic Net brut (lambda.min)     RMSE %.4f | MAE %.4f | R2 %.4f\n",
            resultats$rmse_test, resultats$mae_test, resultats$r2_test))
cat(sprintf("  Elastic Net borné  [1, 5]         RMSE %.4f | MAE %.4f | R2 %.4f\n",
            rmse_borne, mae_borne, r2_borne))
cat(sprintf("  écart de RMSE entre brut et borné : %+.4f\n", rmse_borne - resultats$rmse_test))
cat("  Les métriques principales de cette démonstration restent celles du modèle\n")
cat("  brut. L'écrêtage est une option de présentation, pas une étape d'estimation.\n")

# Figure 3 — courbe de validation croisée
#
# Dessinée à la main plutôt qu'avec plot.cv.glmnet, pour garder la maîtrise des
# couleurs et des annotations. La courbe est tracée en coordonnées log(lambda).
#
# fit$cvm est l'erreur quadratique MOYENNE croisée, pas un RMSE : elle est
# racine-transformée ici pour que l'ordonnée corresponde directement au RMSE
# croisé imprimé en console. La racine étant monotone, l'intervalle
# [cvm - cvsd, cvm + cvsd] reste exact après transformation, seulement asymétrique.
# fit$cvsd est une erreur standard (écart-type entre plis / racine(nfolds)).
#
# Les deux verticales marquent lambda.min (retenu) et lambda.1se (diagnostic).
# Cette figure montre la sélection de l'hyperparamètre, pas une performance : la
# courbe est calculée sur le seul jeu d'entraînement, le test n'y apparaît pas.
png(file.path(dossier_sortie, "03_validation.png"), width = 1100, height = 760, res = 110)
cadre()

lx <- log(fit$lambda)
cv_rmse  <- sqrt(fit$cvm)
cv_bas   <- sqrt(pmax(0, fit$cvm - fit$cvsd))
cv_haut  <- sqrt(fit$cvm + fit$cvsd)
plot(lx, cv_rmse, type = "n", xlab = "Log(lambda)", ylab = "RMSE croisée",
     ylim = range(cbind(cv_bas, cv_haut)),
     main = "Validation croisée sur le jeu d'entraînement seul")
arrows(lx, cv_bas, lx, cv_haut, code = 3, angle = 90,
       length = 0.012, col = gris)
lines(lx, cv_rmse, col = or, lwd = 2.5)
abline(v = log(resultats$lambda_min), col = encre, lty = 2, lwd = 2)
abline(v = log(resultats$lambda_1se), col = gris, lty = 3, lwd = 2)
text(log(resultats$lambda_min), par("usr")[3] + 0.02 * diff(par("usr")[3:4]),
     " lambda.min", col = encre, cex = 0.8, adj = c(0, 0))
text(log(resultats$lambda_1se), par("usr")[3] + 0.02 * diff(par("usr")[3:4]),
     " lambda.1se", col = gris, cex = 0.8, adj = c(0, 0))
invisible(dev.off())

# Figure 4 — chemin de régularisation
#
# Volet gauche : évolution de chaque coefficient le long de la grille de lambda.
# On y voit la pénalité L1 annuler certaines trajectoires avant les autres.
#
# Volet droit : lecture agrégée du même chemin, le nombre de coefficients non
# nuls. C'est la courbe qui montre ce que la pénalisation fait de la richesse
# informationnelle du modèle — la même tension que décrit la section 8 du README.
png(file.path(dossier_sortie, "04_chemin.png"), width = 1500, height = 800, res = 110)
cadre()
par(mfrow = c(1, 2))

plot(fit$glmnet.fit, xvar = "lambda", label = FALSE, col = adjustcolor(or, alpha.f = 0.55),
     main = "Trajectoire des coefficients selon lambda")
abline(v = log(resultats$lambda_min), col = encre, lty = 2, lwd = 2)

n_chemin <- colSums(fit$glmnet.fit$beta != 0)
plot(lx, n_chemin, type = "l", lwd = 2.5, col = or, xlab = "Log(lambda)",
     ylab = "Coefficients non nuls", xlim = range(lx),
     main = "Richesse du modèle le long de la pénalité")
points(log(resultats$lambda_min), n_non_nuls, pch = 17, col = encre, cex = 1.6)
segments(log(resultats$lambda_min), n_non_nuls, log(resultats$lambda_min), n_non_nuls - 12,
         col = encre, lty = 3)
text(log(resultats$lambda_min), n_non_nuls - 13,
     sprintf("  %d coefficients non nuls à lambda.min", n_non_nuls),
     col = encre, cex = 0.8, adj = c(0, 1))
invisible(dev.off())

# Figure 5 — performance, ajustement contre hors échantillon
png(file.path(dossier_sortie, "05_performance.png"), width = 1400, height = 780, res = 110)
cadre()
par(mfrow = c(1, 2))
plot(y_train, pred_train, pch = 1, col = gris, cex = 0.9, xlab = "Note observée",
     ylab = "Note prédite",
     main = sprintf("Ajustement (train) : R2 %.3f / RMSE %.3f", resultats$r2_train, resultats$rmse_train))
points(y_test, pred_test, pch = 16, col = or, cex = 0.95)
abline(0, 1, col = encre, lwd = 2, lty = 2)
legend("topleft", legend = c("entraînement", "test hors échantillon", "identité"),
       col = c(gris, or, encre), pch = c(1, 16, NA), lty = c(NA, NA, 2),
       bty = "n", text.col = encre, cex = 0.8)

res_test <- y_test - pred_test
plot(pred_test, res_test, pch = 16, col = or, cex = 0.9, xlab = "Note prédite (test)",
     ylab = "Résidu",
     main = sprintf("Résidus sur le test : RMSE %.3f / MAE %.3f", resultats$rmse_test, resultats$mae_test))
abline(h = 0, col = encre, lwd = 2)
abline(h = c(-1, 1) * resultats$rmse_test, col = gris, lty = 3)
text(max(pred_test), 0.85 * resultats$rmse_test, "+/- 1 RMSE", col = gris, cex = 0.75, pos = 2)
invisible(dev.off())

# -----------------------------------------------------------------------------
# 7. INTERPRÉTABILITÉ
# -----------------------------------------------------------------------------
# Un coefficient se lit comme un écart à la modalité de référence, toutes
# choses égales par ailleurs DANS LE MODÈLE. Il décrit une association dans
# ces données ; il ne mesure pas l'effet causal du fait de changer cette
# caractéristique sur la photographie.

coeff_tries <- sort(beta, decreasing = TRUE)

cat("\n=== 7. INTERPRÉTABILITÉ ===\n")
cat("Dix contributions positives les plus fortes :\n")
for (nom in names(head(coeff_tries, 10))) {
  cat(sprintf("  %+.4f  %s\n", coeff_tries[[nom]], nom))
}
cat("Dix contributions négatives les plus fortes :\n")
for (nom in names(tail(coeff_tries, 10))) {
  cat(sprintf("  %+.4f  %s\n", coeff_tries[[nom]], nom))
}

# Ce que la régularisation a fait des variables sans signal simulé : les deux
# modalités de format_fichier et les colonnes d'interaction éclairage x
# orientation n'entrent pas dans la fabrication de la cible.
sans_signal <- grep("^format_fichier|^eclairage.*:orientation", names(beta))
cat(sprintf("\nColonnes sans effet simulé (format + interactions croisées) : %d\n", length(sans_signal)))
cat(sprintf("  dont mises à zéro par la pénalité : %d\n", sum(beta[sans_signal] == 0)))
masse_sans_signal <- sum(beta[sans_signal]^2)
cat(sprintf("  somme des carrés de leurs coefficients : %.6f (%.1f %% de la masse totale)\n",
            masse_sans_signal, 100 * masse_sans_signal / sum(beta^2)))
cat(sprintf("Somme des carrés des %d autres coefficients : %.4f\n",
            length(beta) - length(sans_signal), sum(beta[-sans_signal]^2)))

# Décomposition complète d'une prédiction : constante + contributions
# individuelles. La somme doit reproduire predict() au bruit numérique près ;
# c'est vérifié, pas affirmé.
#
# Choix de la photographie : la plus riche du jeu de test, c'est-à-dire celle
# qui active le nombre maximal de variables. Le choix est déterministe, il ne
# dépend pas du hasard ni de la performance de la prédiction.
i_exemple <- which.max(rowSums(X_test != 0))
ligne <- X_test[i_exemple, ]
contributions <- beta * ligne
somme_contributions <- sum(contributions)
pred_manuelle <- constante + somme_contributions
pred_fonction <- pred_test[i_exemple]
ecart <- abs(pred_manuelle - pred_fonction)

cat("\nPhotographie retenue pour l'exemple de décomposition (ligne",
    i_exemple, "du jeu de test) :", test$id[i_exemple], "\n")
actives <- names(sort(contributions[contributions != 0], decreasing = TRUE))
cat(sprintf("  constante                : %+.4f\n", constante))
for (nom in actives) {
  cat(sprintf("  %-28s : %+8.4f   (variable %g x coefficient %+.4f)\n",
              nom, contributions[[nom]], ligne[[nom]], beta[[nom]]))
}
cat(sprintf("  somme des contributions  : %+.4f\n", somme_contributions))
cat(sprintf("  constante + contributions : %.6f\n", pred_manuelle))
cat(sprintf("  predict()                 : %.6f\n", pred_fonction))
cat(sprintf("  écart absolu              : %.2e\n", ecart))
stopifnot(ecart < 1e-8)
cat("  VERIFICATION : la décomposition reproduit predict() -> OK\n")

# Figure 6 — lecture des coefficients et décomposition d'une prédiction
#
# Panneau haut : les coefficients extrêmes. Un coefficient positif ne signifie
# pas « bonne photographie », il signifie « écart positif par rapport à la
# modalité de référence de la même famille ».
#
# Panneau bas : la prédiction d'une seule photographie, décomposée en sa
# constante puis en la contribution de chaque variable active. La somme de
# toutes les barres reproduit predict() (vérifié numériquement plus haut).
png(file.path(dossier_sortie, "06_interpretation.png"), width = 1400, height = 1450, res = 110)
cadre()
par(mfrow = c(2, 1), mar = c(4.6, 13, 2.6, 1.2))

top <- c(head(coeff_tries, 8), tail(coeff_tries, 8))
top_v <- rev(top)
barplot(top_v, names.arg = rev(abreger(names(top))), horiz = TRUE, las = 1,
        cex.names = 0.78, col = ifelse(top_v >= 0, or, brique), border = noir,
        main = "Huit coefficients positifs, huit coefficients négatifs",
        xlab = "Coefficient (écart à la modalité de référence)")
abline(v = 0, col = encre, lwd = 2)

dec <- contributions[contributions != 0]
dec <- rev(sort(dec))
libelles_dec <- c("constante", abreger(names(dec)))
valeurs_dec <- c(constante, dec)
barplot(valeurs_dec, names.arg = libelles_dec, horiz = TRUE, las = 1, cex.names = 0.78,
        col = ifelse(valeurs_dec >= 0, or, brique), border = noir,
        main = sprintf("Décomposition de %s : somme = %.3f", test$id[i_exemple], pred_fonction),
        xlab = "Constante, puis contribution de chaque variable active")
abline(v = 0, col = encre, lwd = 2)
invisible(dev.off())

# -----------------------------------------------------------------------------
# 8. RAPPEL DE PORTÉE
# -----------------------------------------------------------------------------
cat("\n=== 8. PORTÉE DE CES RÉSULTATS ===\n")
cat("Données : 100 % synthétiques, générées par ce script.\n")
cat("Coefficients de génération : constantes arbitraires, sans rapport avec la\n")
cat("  table propriétaire des coefficients du modèle magneticAI.\n")
cat("Métriques : propres à cette simulation. Elles ne reproduisent ni ne\n")
cat("  remplacent les métriques de production documentées dans le README.\n")
cat("Le modèle de production comporte en outre une étape d'ajustement des\n")
cat("  coefficients selon les effectifs de chaque label (README, section 9).\n")
cat("  Sa formule n'étant pas publiée, elle n'est pas implémentée ici.\n")
cat("Aucun score sur échelle de 1 à 10 n'est calculé : la transformation\n")
cat("  vers l'affichage applicatif n'est pas reproduite par cette démonstration.\n")
cat("\nFigures écrites dans : ", normalizePath(dossier_sortie, winslash = "/"), "\n", sep = "")
cat(sprintf("R %s | glmnet %s | seed 20261210\n",
            paste(R.version$major, R.version$minor, sep = "."),
            as.character(packageVersion("glmnet"))))
