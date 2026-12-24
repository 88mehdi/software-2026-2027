# CASE 2 — Projet ASTER : Audit d'imagerie CCR (`software-2026-2027`)

Analyse reproductible des données d'imagerie (IHC, IF et viabilité cellulaire Live/Dead) réalisée avec **Fiji/ImageJ** et **Python (Google Colab)**.

## Structure du dépôt
- `images/` : 14 images `.tif` brutes (9 IHC, 3 IF, 2 viabilité).
- `fiji_results.csv` : Tableau consolidé des 16 mesures extraites sous Fiji.
- `software.ipynb` : Notebook d'analyse statistique et de génération des graphiques.
- `results/` : Graphiques finaux (`plot_ihc.png`, `plot_if.png`, `plot_viability.png`) et preuves Fiji.
- `NORTHBRIDGE_REPORT.md` & `WESTHAVEN_MEMO.md` : Rapports de contexte.

*(Note de sécurité : `INTERNAL_NOTE.txt` est exclu du suivi Git via `.gitignore`.)*

## Méthodologie Fiji/ImageJ
- **IHC (9 images, `dab_area_pct`)** : Déconvolution de couleur `H DAB` → canal `Colour_2` (DAB/brun) → seuil fixe manuel **`0–150`** (*Dark background* décoché) → mesure **`%Area`**.
- **IF (3 images, `mean_red`)** : Mesure de l'intensité moyenne (**`Mean`**) sur le canal rouge de l'image entière (`1448 × 1024` px) sans seuillage.
- **Viabilité Live/Dead (2 images)** : `Split Channels` → canaux `(green)` (vivantes) et `(red)` (mortes) → seuil avec *Dark background* → `Apply` → `Watershed` → `Analyze Particles...` (comptage `Count`).

## Résultats principaux

### 1. Immunohistochimie (IHC — `%Area` DAB, n = 3)
| Condition | Moyenne (%) | Écart-type | Min – Max |
| :--- | :---: | :---: | :---: |
| Negative | 0.001 | 0.002 | 0.000 – 0.004 |
| Positive | 55.367 | 1.101 | 54.186 – 56.365 |
| Treated | 30.439 | 3.790 | 26.617 – 34.196 |

- **Réduction relative (`Treated` vs `Positive`)** : **−45,02 %**.

### 2. Immunofluorescence (IF — `Mean` canal rouge, n = 1)
| Condition | Intensité moyenne (`0–255`) |
| :--- | :---: |
| Negative | 1.578 |
| Positive | 64.045 |
| Treated | 28.813 |

- **Réduction relative (`Treated` vs `Positive`)** : **−55,01 %**.

### 3. Viabilité cellulaire (Live/Dead)
| Condition | Vivantes | Mortes | Total | Viabilité (%) |
| :--- | :---: | :---: | :---: | :---: |
| Before | 75 | 5 | 80 | **93.75 %** |
| After | 32 | 30 | 62 | **51.61 %** |

- **Variation (`After` vs `Before`)** : **−42,14 points**.

## Limite méthodologique
Lors du comptage automatique de viabilité, l'étape `Watershed` a entraîné une légère sur-segmentation sur quelques cellules à intensité interne non uniforme (ex. `1/2/6/8`, `18`, `26`, `27`, `58` sur `VIAB_BEFORE.tif (green)` ; `1/2`, `15/16`, `31/32` sur `VIAB_AFTER.tif (green)`). Les paramètres étant appliqués de manière uniforme, les résultats restent cohérents et reproductibles.
