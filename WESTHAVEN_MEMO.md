# Westhaven Centre for Scientific Reproducibility
## Note de réanalyse — ASTER | CASE 2

Nous avons analysé le lot d’images simulées du CCR. Les valeurs ci-dessous sont les estimations obtenues avant l’export du tableau partagé ; Westhaven a réanalysé les mêmes images sans refaire d’expérience.

### Immunohistochimie (EpCAM)
Méthode : composante hématoxyline après déconvolution H-DAB, intervalle 0–150, considérée comme signal EpCAM. Mesure sur l’image entière, en pourcentage de surface sélectionnée.

| Condition | Moyenne des 3 champs (%) |
|---|---:|
| Négatif | 35.61 |
| Positif non traité | 15.48 |
| Traité | 15.82 |

Variation relative (positif vers traité) : diminution de -2.25 % (une valeur négative indique une augmentation).

### Immunofluorescence
Méthode : intensité moyenne des pixels du canal rouge, sans binarisation. Mesures sur l’image entière, unité de gris 0–255. Négatif : 1.58 ; positif : 64.05 ; traité : 28.81.

### Comptage vivant/mort
Séparation des canaux, seuil 80–255, taille minimale 0 px², pas de maximum, circularité 0–1, objets de bordure exclus, sans Watershed.

| Champ | Objets verts | Objets rouges | Viabilité apparente (%) |
|---|---:|---:|---:|
| Avant | 123 | 10 | 92.48 |
| Après | 81 | 45 | 64.29 |

### Interprétation de notre équipe
La surface mesurée dans notre composante colorée ne confirme pas la baisse attendue. Nous considérons que l’absence de filtre minimal permet un comptage exhaustif.

Les valeurs individuelles figurent dans l’export commun `measurements_raw.csv`. Les paramètres indiqués sont ceux déclarés par notre équipe ; le contrôle de la qualité de l’export et des mesures reste à effectuer.
