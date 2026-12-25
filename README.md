# CASE 2 — Projet ASTER : Audit indépendant d'imagerie CCR (`software-2026-2027`)

## 1. Objectif scientifique et contributions

Dans le cadre du programme ASTER (Open Science & Free Software, Master 1 Sciences Pharmacologiques, 2026–2027), ce dépôt présente un audit indépendant et reproductible des données d'imagerie simulées du cancer colorectal (CCR) portant sur le marqueur **EpCAM** (immunohistochimie IHC, immunofluorescence IF) et la viabilité cellulaire **Live/Dead**. L'objectif est de départager les conclusions contradictoires du *Northbridge Institute for Experimental Pharmacology* et du *Westhaven Centre for Scientific Reproducibility* à partir de mesures vérifiées sous **Fiji/ImageJ** et d'une analyse comparative sous **Python (Google Colab)**.

### Contributions du groupe
- **Membre 1** : Réalisation principale du projet — remplissage de [fiji_results.csv](fiji_results.csv), contrôle qualité et nettoyage des données sous Python, génération des tableaux et graphiques comparatifs, mise en place de [analysis_starter.ipynb](analysis_starter.ipynb), gestion Git/GitHub et rédaction du rapport `README.md`.
- **Membre 2** : Mesures Fiji/ImageJ (IHC, IF, Live/Dead), relecture ponctuelle du `README.md` et vérification orthographique.
- **Membre 3** : Consultation du notebook et vérification visuelle des graphiques finaux.
- **Membre 4** : Vérification finale de l'accessibilité des liens et du respect des consignes de remise.

*(Conformément aux consignes, les noms et numéros d'inscription ne figurent que dans le formulaire de soumission.)*

---

## 2. Structure du dépôt

- [images/](images/) : 14 images `.tif` brutes et inchangées (9 IHC, 3 IF, 2 viabilité).
- [NORTHBRIDGE_REPORT.md](NORTHBRIDGE_REPORT.md) & [WESTHAVEN_MEMO.md](WESTHAVEN_MEMO.md) : Rapports initiaux des deux laboratoires (affirmations à évaluer).
- [measurements_raw.csv](measurements_raw.csv) : Export brut intact des deux laboratoires (34 lignes).
- [fiji_results.csv](fiji_results.csv) : 16 mesures indépendantes extraites sous Fiji/ImageJ (valeurs numériques avec point décimal).
- [analysis_starter.ipynb](analysis_starter.ipynb) : Notebook Python/Colab complété et exécuté avec sorties visibles.
- `results/` : Tableaux nettoyés et synthèses générés par Python :
  - [measurements_clean.csv](results/measurements_clean.csv)
  - [comparison_all.csv](results/comparison_all.csv)
  - [ihc_summary.csv](results/ihc_summary.csv)
  - [viability_summary.csv](results/viability_summary.csv)
- `results/figures/` : Graphiques comparatifs finaux :
  - [Figure IHC](results/figures/ihc_comparison.png)
  - [Figure viabilité](results/figures/viability_comparison.png)
- `results/fiji_proofs/` : Captures d'écran et export Fiji vérifiant les paramètres, seuillages et comptages (IHC, IF, `VIAB_BEFORE`, `VIAB_AFTER`).
- [.gitignore](.gitignore) : Exclusion des fichiers non publiables (`INTERNAL_NOTE.txt`).

---

## 3. Méthodologie Fiji/ImageJ

- **IHC (9 images, `dab_area_pct`)** : Déconvolution de couleur *H DAB* → sélection du canal `Colour_2` (signal DAB/brun spécifique d'EpCAM) → seuillage fixe manuel **0–150** (*Dark background* décoché) → mesure de `%Area` sur l'intégralité de chaque image (`1448 × 1024 px`, soit `1 482 752 px²`). Les contrôles négatifs (`IHC_NEG_01` à `03`, sans anticorps primaire) valident l'absence de marquage non spécifique (≈ 0 %).
- **IF (3 images, `mean_red`)** : *Split Channels* → mesure directe de l'intensité moyenne (`Mean`) sur le canal rouge (signal EpCAM) de l'image entière (`1448 × 1024 px`, soit `1 482 752 px²`), sans seuillage.
- **Viabilité Live/Dead (2 images, `live_count`, `dead_count`)** : *Split Channels* → canaux vert (cellules vivantes) et rouge (cellules mortes) → seuillage avec *Dark background* → *Apply* (binarisation) → *Watershed* (séparation des cellules accolées) → *Analyze Particles...* (taille **200–Infinity px²**, circularité **0.00–1.00**, bords non exclus, comptage `Count`). Sans calibration spatiale fournie, les surfaces sont exprimées en pixels².
  - **Seuil avant binarisation (`Apply`)** : sur `VIAB_BEFORE.tif` (canal vert, `710 × 1086 px`, 8-bit), le seuillage a été réglé sur **78–255** (méthode **Default**, affichage **Red**, *Dark background* et *Don't reset range* cochés), comme le montre [VIAB_BEFORE_green_threshold_78_255.png](results/fiji_proofs/VIAB_BEFORE_green_threshold_78_255.png).
  - **Écart méthodologique et transparence** : Northbridge déclare une taille minimale de `200 px²`, un seuil `80–255`, les bords exclus et sans *Watershed*. Ne pas exclure les bords peut inclure quelques cellules coupées sur les marges, et [VIAB_AFTER_green_threshold.png](results/fiji_proofs/VIAB_AFTER_green_threshold.png) montre l'état après binarisation. Les paramètres ayant été appliqués uniformément à `VIAB_BEFORE.tif` et `VIAB_AFTER.tif`, la tendance avant/après reste exploitable.
- **Test méthodologique sur `VIAB_BEFORE.tif` (canal vert) — Filtre de taille (`0` vs `200 px²`)** : afin de quantifier l'impact du seul filtre de surface sans modifier aucune autre étape (seuil **78–255**, *Dark background*, *Apply*, *Watershed* sur masque binaire 8-bit vérifié à `Mean = 255`), *Analyze Particles* a été exécuté avec deux bornes minimales :
  - **Sans filtre (`0–Infinity px²`)** : **159 objets** détectés (`Total Area = 156 448 px²`, `Average Size = 983,950 px²`, `%Area = 20,290`, `Mean = 255`) — voir [summary](results/fiji_proofs/VIAB_BEFORE_green_0px_summary.png), [outlines](results/fiji_proofs/VIAB_BEFORE_green_0px_outlines.png) et [results](results/fiji_proofs/VIAB_BEFORE_green_0px_results.png). De nombreux micro-débris (< 200 px², ex. `2`, `3`, `4`, `9`, `26`, `91`, `150 px²` dans les 18 premières lignes de `Results`) gonflent le comptage.
  - **Avec filtre (`200–Infinity px²`, référence retenue)** : **75 cellules vivantes** ([summary](results/fiji_proofs/VIAB_BEFORE_green_summary.png), [outlines](results/fiji_proofs/VIAB_BEFORE_green_outlines.png)), soit **84 objets écartés (~52,8 % des détections brutes)**, éliminant le bruit tout en préservant les cellules intactes.
- **Portée des preuves visuelles (`results/fiji_proofs/`)** :
  - **IHC (9 images)** : capture complète des 9 mesures ([IHC_9_images_results.png](results/fiji_proofs/IHC_9_images_results.png)) concordant avec [fiji_results.csv](fiji_results.csv), ainsi que [déconvolution H DAB](results/fiji_proofs/IHC_colour_deconvolution_HDAB.png), [seuil POS](results/fiji_proofs/IHC_POS_01_threshold.png) et [résultat POS](results/fiji_proofs/IHC_POS_01_results.png).
  - **IF (3 images)** : capture complète des 3 mesures ([IF_3_images_results.png](results/fiji_proofs/IF_3_images_results.png)) concordant avec [fiji_results.csv](fiji_results.csv), ainsi que [résultat POS](results/fiji_proofs/IF_POS_01_results.png).
  - **Viabilité Live/Dead** : paramètres et seuils ([params](results/fiji_proofs/VIAB_AFTER_analyze_particles_params.png), [seuil AFTER](results/fiji_proofs/VIAB_AFTER_green_threshold.png), [seuil BEFORE](results/fiji_proofs/VIAB_BEFORE_green_threshold_78_255.png)), résumés et contours à `200 px²` (`VIAB_BEFORE` [vert](results/fiji_proofs/VIAB_BEFORE_green_summary.png)/[outlines](results/fiji_proofs/VIAB_BEFORE_green_outlines.png) et [rouge](results/fiji_proofs/VIAB_BEFORE_red_summary.png)/[outlines](results/fiji_proofs/VIAB_BEFORE_red_outlines.png) ; `VIAB_AFTER` [vert PNG](results/fiji_proofs/VIAB_AFTER_green_summary.png)/[CSV](results/fiji_proofs/VIAB_AFTER_green_summary.csv) et [rouge](results/fiji_proofs/VIAB_AFTER_red_summary.png)), plus le test `0 px²` ci-dessus.
  - **Format des preuves (limite documentée)** : seul [VIAB_AFTER_green_summary.csv](results/fiji_proofs/VIAB_AFTER_green_summary.csv) est fourni en `.csv`. Les 3 autres tableaux `Summary` de viabilité, le tableau IHC (9 images), le tableau IF (3 images) et le test `0–Infinity px²` sont fournis uniquement en captures natives Fiji/ImageJ (aucun CSV n'a été ressaisi manuellement).

---

## 4. Évaluation FAIR et contrôle qualité des données

### Insuffisances FAIR identifiées
- **Findable / Accessible** : Absence de métadonnées complètes (paramètres d'acquisition, échelle physique, protocoles exacts) et présence de `INTERNAL_NOTE.txt` exclu via [.gitignore](.gitignore).
- **Interoperable** : CSV bruts exploitables mais valeurs aberrantes ou manquantes non documentées ; aucune calibration physique en µm/px.
- **Reusable** : Divergences méthodologiques majeures entre laboratoires (canal erroné, absence de filtrage des débris), et images traitées dérivées numériquement de champs positifs.

### Décisions de nettoyage ([measurements_raw.csv](measurements_raw.csv) → [measurements_clean.csv](results/measurements_clean.csv))
Le fichier source (34 lignes) a été conservé intact. Après inspection sous Python (32 lignes retenues) :
- **Doublons exacts supprimés (2 lignes)** : index `15` (Westhaven, `IHC_NEG_02.tif`) et index `33` (Northbridge, `IHC_NEG_01.tif`).
- **Northbridge – IHC Négatif** : `IHC_NEG_02` manquant → non imputé (*n* = 2).
- **Westhaven – IHC Traité** : `IHC_TRT_03` = `140 %` (valeur physiquement impossible) → exclu des moyennes (*n* = 2).
- **Westhaven – Erreur de canal IHC** : mesure de l'hématoxyline (`Colour_1`, noyaux) sous l'étiquette `dab_area_pct` (signal artificiel de 35,61 % sur contrôles négatifs).

---

## 5. Résultats et comparaison entre équipes

### 5.1 Immunohistochimie (IHC — `%Area` EpCAM)

| Équipe | Condition | Effectif (*n*) | Moyenne (%) | Détails / remarques |
| :--- | :--- | :---: | :---: | :--- |
| Northbridge (DAB) | Négatif | 2 | 0,00 | `IHC_NEG_02` manquant |
| Northbridge (DAB) | Positif | 3 | 55,51 | Cohérent avec l'audit indépendant |
| Northbridge (DAB) | Traité | 3 | 30,68 | Variation vs Positif : **−44,73 %** |
| Westhaven (Hématoxyline*) | Négatif | 3 | 35,61 | Biais : canal `Colour_1` (noyaux) |
| Westhaven (Hématoxyline*) | Positif | 3 | 15,48 | Non comparable au signal DAB |
| Westhaven (Hématoxyline*) | Traité | 2 | 11,80 | `IHC_TRT_03` = 140 % exclu ; variation : −23,77 % |
| Indépendant (DAB) | Négatif | 3 | 0,001 | Min–Max : 0,000 – 0,004 (σ = 0,002) |
| Indépendant (DAB) | Positif | 3 | 55,367 | Min–Max : 54,186 – 56,365 (σ = 1,101) |
| Indépendant (DAB) | Traité | 3 | 30,439 | Min–Max : 26,617 – 34,196 (σ = 3,790) ; variation : **−45,02 %** |

*\*Westhaven déclare mesurer l'hématoxyline (`Colour_1`) sous l'étiquette `dab_area_pct`.*

Synthèses tabulaires : [ihc_summary.csv](results/ihc_summary.csv) et [comparison_all.csv](results/comparison_all.csv). Graphique : [Figure IHC](results/figures/ihc_comparison.png).

### 5.2 Immunofluorescence (IF — `mean_red`, *n* = 1)

**Anomalie identifiée** : dans [NORTHBRIDGE_REPORT.md](NORTHBRIDGE_REPORT.md), Northbridge déclare mesurer le **canal bleu** (noyaux) comme signal EpCAM, expliquant la valeur figée à `25,99` sur les trois conditions.

| Équipe | Canal déclaré | `IF_NEG_01.tif` | `IF_POS_01.tif` | `IF_TRT_01.tif` | Variation POS → TRT | Constat |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| Northbridge | Bleu (noyaux) | 25,9858 | 25,9858 | 25,9858 | 0,0 % | Erreur de canal (mesure non discriminante) |
| Westhaven | Rouge (EpCAM) | 1,5784 | 64,0450 | 28,8132 | **−55,01 %** | Baisse marquée du signal EpCAM |
| Indépendant (Fiji) | Rouge (EpCAM) | 1,578 | 64,045 | 28,813 | **−55,01 %** | Confirme Westhaven sur le canal rouge |

### 5.3 Viabilité cellulaire (Live/Dead — 1 champ par condition)

Formule : `Viabilité apparente (%) = vivantes / (vivantes + mortes) × 100`. Tableau : [viability_summary.csv](results/viability_summary.csv). Graphique : [Figure viabilité](results/figures/viability_comparison.png).

| Équipe / méthode | Avant (vivantes / total) | Viabilité avant | Après (vivantes / total) | Viabilité après | Variation |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Northbridge (≥ 200 px², sans Watershed) | 52 / 57 (5 mortes) | 91,23 % | 28 / 55 (27 mortes) | 50,91 % | −40,32 pts |
| Westhaven (≥ 0 px², sans Watershed) | 123 / 133 (10 mortes) | 92,48 % | 81 / 126 (45 mortes) | 64,29 % | −28,20 pts |
| Indépendant (≥ 200 px², avec Watershed) | 75 / 80 (5 mortes) | 93,75 % | 32 / 62 (30 mortes) | 51,61 % | **−42,14 pts** |

---

## 6. Verdict scientifique et limites

- **Verdict** : nos mesures confirment **Northbridge** en IHC (baisse de **−45,02 %** vs −44,73 %) et en viabilité apparente (chute de **−42,14 pts** vs −40,32 pts), mais confirment **Westhaven** en IF (baisse de **−55,01 %** du canal rouge EpCAM). Elles invalident la mesure IF de Northbridge (canal bleu, valeur figée à `25,99`) et l'IHC de Westhaven (hématoxyline mesurée au lieu du DAB et valeur aberrante à `140 %`). En viabilité, les effectifs élevés de Westhaven (133 et 126 contre 80 et 62) s'expliquent par l'absence de filtre minimal (`0 px²`), incluant des débris.
- **Limites** :
  - Les images IHC et IF traitées sont des simulations numériques dérivées de champs positifs (pas de réplicats biologiques indépendants).
  - En viabilité (1 champ par condition), *Watershed* crée une légère sur-segmentation sur quelques cellules à intensité non uniforme (ex. `1/2/6/8`, `18`, `26`, `27`, `58` sur `VIAB_BEFORE.tif (green)` ; `1/2`, `15/16`, `31/32` sur `VIAB_AFTER.tif (green)`). L'application uniforme des paramètres préserve la cohérence avant/après.

---

## 7. Reproductibilité et déclaration d'utilisation de l'IA

1. Ouvrir les images de [images/](images/) dans **Fiji/ImageJ** et appliquer les paramètres de la section 3 pour vérifier [fiji_results.csv](fiji_results.csv).
2. Ouvrir [analysis_starter.ipynb](analysis_starter.ipynb) dans **Google Colab** (ou Jupyter) avec [fiji_results.csv](fiji_results.csv) et [measurements_raw.csv](measurements_raw.csv), puis exécuter toutes les cellules pour régénérer les CSV de `results/` et les figures ([Figure IHC](results/figures/ihc_comparison.png), [Figure viabilité](results/figures/viability_comparison.png)).

2. Déclaration d'utilisation de l'IA

 **Assistance IA / technique** : Un assistant IA (Gemini) a été utilisé pour générer les scripts Python d'export CSV . L'ensemble des mesures Fiji, des décisions méthodologiques et des interprétations scientifiques reste sous la responsabilité du groupe.
