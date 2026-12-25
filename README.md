# CASE 2 — Projet ASTER : Audit indépendant d'imagerie CCR (`software-2026-2027`)

## 1. Objectif scientifique et contributions

Dans le cadre du programme ASTER (Open Science & Free Software, Master 1 Sciences Pharmacologiques, 2026–2027), ce dépôt présente un audit indépendant et reproductible des données d'imagerie simulées du cancer colorectal (CCR) portant sur le marqueur **EpCAM** (immunohistochimie IHC, immunofluorescence IF) et la viabilité cellulaire **Live/Dead**. L'objectif est de départager les conclusions contradictoires du *Northbridge Institute for Experimental Pharmacology* et du *Westhaven Centre for Scientific Reproducibility* à partir de mesures vérifiées sous **Fiji/ImageJ** et d'une analyse comparative sous **Python (Google Colab)**.

### Contributions du groupe
- **Membre 1** : Réalisation principale du projet — remplissage de `fiji_results.csv`, contrôle qualité et nettoyage des données sous Python, génération des tableaux et graphiques comparatifs, mise en place de `analysis_starter.ipynb`, gestion Git/GitHub et rédaction du rapport `README.md`.
- **Membre 2** : Mesures Fiji/ImageJ (IHC, IF, Live/Dead), relecture ponctuelle du `README.md` et vérification orthographique.
- **Membre 3** : Consultation du notebook et vérification visuelle des graphiques finaux.
- **Membre 4** : Vérification finale de l'accessibilité des liens et du respect des consignes de remise.

*(Conformément aux consignes, les noms et numéros d'inscription ne figurent que dans le formulaire de soumission.)*

---

## 2. Structure du dépôt

- `images/` : 14 images `.tif` brutes et inchangées (9 IHC, 3 IF, 2 viabilité).
- `NORTHBRIDGE_REPORT.md` & `WESTHAVEN_MEMO.md` : Rapports initiaux des deux laboratoires (affirmations à évaluer).
- `measurements_raw.csv` : Export brut intact des deux laboratoires (34 lignes).
- `fiji_results.csv` : 16 mesures indépendantes extraites sous Fiji/ImageJ (valeurs numériques avec point décimal).
- `analysis_starter.ipynb` : Notebook Python/Colab complété et exécuté avec sorties visibles.
- `results/` : Tableaux nettoyés et synthèses générés par Python :
  - `measurements_clean.csv`
  - `comparison_all.csv`
  - `ihc_summary.csv`
  - `viability_summary.csv`
- `results/figures/` : Graphiques comparatifs finaux :
  - `ihc_comparison.png`
  - `viability_comparison.png`
- `results/fiji_proofs/` : Captures d'écran et exports Fiji vérifiant les paramètres, seuillages et comptages (`IHC`, `IF`, `VIAB_BEFORE`, `VIAB_AFTER`).
- `.gitignore` : Exclusion des fichiers non publiables (`INTERNAL_NOTE.txt`).

---

## 3. Méthodologie Fiji/ImageJ

- **IHC (9 images, `dab_area_pct`)** : Déconvolution de couleur *H DAB* → sélection du canal `Colour_2` (signal DAB/brun spécifique d'EpCAM) → seuillage fixe manuel **0–150** (*Dark background* décoché) → mesure de `%Area` sur l'intégralité de chaque image (`1 482 752 px²`). Les contrôles négatifs (`IHC_NEG_01` à `03`, sans anticorps primaire) valident l'absence de marquage non spécifique (≈ 0 %).
- **IF (3 images, `mean_red`)** : *Split Channels* → mesure directe de l'intensité moyenne (`Mean`) sur le canal rouge (signal EpCAM) de l'image entière (`1 482 752 px²`), sans seuillage.
- **Viabilité Live/Dead (2 images, `live_count`, `dead_count`)** : *Split Channels* → canaux vert (cellules vivantes) et rouge (cellules mortes) → seuillage avec *Dark background* → *Apply* → *Watershed* (séparation des cellules accolées) → *Analyze Particles...* (taille **200–Infinity px²**, circularité **0.00–1.00**, bords non exclus, comptage `Count`). Aucune calibration spatiale n'étant fournie, les surfaces sont exprimées en pixels².
  - **Seuil avant binarisation (`Apply`)** : sur `VIAB_BEFORE.tif` (canal vert, `710×1086 px`, 8-bit), le seuillage a été réglé sur la plage **78–255** (méthode **Default**, affichage **Red**, options **Dark background** et **Don't reset range** cochées), couvrant **20,40 %** de l'histogramme (`results/fiji_proofs/VIAB_BEFORE_green_threshold_78_255.png`).
  - **Différence avec les laboratoires et transparence** : Northbridge déclare une taille minimale de `200 px²`, un seuil `80–255`, les objets de bordure exclus et sans *Watershed*. Ne pas exclure les bords peut inclure quelques cellules coupées sur les marges. Les paramètres ayant été appliqués uniformément à `VIAB_BEFORE.tif` et `VIAB_AFTER.tif`, la tendance relative avant/après reste pleinement exploitable.
- **Test méthodologique sur `VIAB_BEFORE.tif` (canal vert) — Filtre de taille (`0` vs `200 px²`)** : afin de quantifier l'impact du filtrage morphologique sans modifier le seuillage (**78–255**) ni les autres options, *Analyze Particles* a été exécuté selon deux bornes minimales de surface :
  - **Sans filtre (`0–Infinity px²`)** : **119 objets** détectés (`Total Area = 157 314 px²`, `Average Size = 1 321,966 px²`, `%Area = 20,402`, `Mean = 113,005`). De nombreux petits artefacts/débris (2 à 26 px² sur les dernières lignes de `Results`) gonflent artificiellement le comptage.
  - **Avec filtre (`200–Infinity px²`, référence retenue)** : **75 cellules vivantes** comptées, soit **44 objets écartés (~37,0 % des détections brutes)**, ce qui élimine efficacement le bruit de fond tout en conservant les cellules intactes.
- **Portée des preuves visuelles (`results/fiji_proofs/`)** :
  - **IHC (9 images)** : capture complète des 9 mesures (`IHC_9_images_results.png`) concordant au millième près avec `fiji_results.csv`, accompagnée des preuves de déconvolution (`IHC_colour_deconvolution_HDAB.png`), de seuillage (`IHC_POS_01_threshold.png`) et de mesure unitaire (`IHC_POS_01_results.png`).
  - **IF (3 images)** : capture complète des 3 mesures (`IF_3_images_results.png`) concordant avec `fiji_results.csv`, accompagnée de la preuve unitaire (`IF_POS_01_results.png`).
  - **Viabilité Live/Dead** : captures des paramètres, seuils et comptages (`VIAB_AFTER_analyze_particles_params.png`, `VIAB_AFTER_green_threshold.png`, `VIAB_AFTER_green_summary.png`/`.csv`, `VIAB_AFTER_red_summary.png`, `VIAB_BEFORE_green_outlines.png`, `VIAB_BEFORE_green_summary.png`, `VIAB_BEFORE_red_outlines.png`, `VIAB_BEFORE_red_summary.png`), capture du seuil avant `Apply` (`VIAB_BEFORE_green_threshold_78_255.png`) et captures du test `0` vs `200 px²` (`VIAB_BEFORE_green_0px_outlines.png`, `VIAB_BEFORE_green_0px_summary.png`, `VIAB_BEFORE_green_0px_results.png`).
  - **Limite documentée** : les 3 tableaux CSV `Summary` de viabilité manquants n'ont pas été exportés individuellement en `.csv` lors de la session Fiji initiale (seul `VIAB_AFTER_green_summary.csv` est présent en CSV) ; toutes les valeurs correspondantes sont toutefois attestées par les captures d'écran des fenêtres `Summary` archivées dans `results/fiji_proofs/`.

---

## 4. Évaluation FAIR et contrôle qualité des données

### Insuffisances FAIR identifiées
- **Findable / Accessible** : Absence initiale de métadonnées complètes (paramètres d'acquisition, échelle physique, protocoles exacts) et mélange de fichiers internes (`INTERNAL_NOTE.txt`) nécessitant une exclusion via `.gitignore`.
- **Interoperable** : Formats CSV bruts exploitables mais présence de valeurs aberrantes ou manquantes non documentées ; absence de calibration physique en µm/px.
- **Reusable** : Les rapports des laboratoires présentent des divergences méthodologiques majeures (canal erroné, absence de filtrage des débris), et les images traitées sont des dérivés numériques de champs positifs (non indépendants biologiquement).

### Décisions de nettoyage (`measurements_raw.csv` → `results/measurements_clean.csv`)
Le fichier source `measurements_raw.csv` (34 lignes) a été conservé intact. Après inspection sous Python (`results/measurements_clean.csv` = 32 lignes) :
- **Doublons exacts supprimés (2 lignes)** : index `15` (Westhaven, `IHC_NEG_02.tif`, Negative, `dab_area_pct`) et index `33` (Northbridge, `IHC_NEG_01.tif`, Negative, `dab_area_pct`).
- **Northbridge – IHC Négatif** : `IHC_NEG_02` manquant → non imputé (conservé tel quel, effectif ramené de *n* = 3 à *n* = 2).
- **Westhaven – IHC Traité** : `IHC_TRT_03` = `140 %` (valeur physiquement impossible pour une fraction de surface comprise entre 0 et 100 %) → exclu des moyennes (effectif ramené de *n* = 3 à *n* = 2).
- **Westhaven – Erreur de canal IHC** : le laboratoire déclare mesurer l'hématoxyline (`Colour_1`, noyaux) sous l'étiquette `dab_area_pct`, ce qui explique un signal élevé sur les contrôles négatifs (35,61 %).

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

Voir le graphique comparatif : `results/figures/ihc_comparison.png`.

### 5.2 Immunofluorescence (IF — `mean_red`, *n* = 1)

**Anomalie identifiée** : dans `NORTHBRIDGE_REPORT.md`, Northbridge déclare avoir mesuré l'intensité moyenne du **canal bleu** (marquage nucléaire) comme signal EpCAM, ce qui explique la valeur figée à `25,99` sur les trois conditions.

| Équipe | Canal déclaré | `IF_NEG_01.tif` | `IF_POS_01.tif` | `IF_TRT_01.tif` | Variation POS → TRT | Constat |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| Northbridge | Bleu (noyaux) | 25,9858 | 25,9858 | 25,9858 | 0,0 % | Erreur de canal (mesure non discriminante) |
| Westhaven | Rouge (EpCAM) | 1,5784 | 64,0450 | 28,8132 | **−55,01 %** | Baisse marquée du signal EpCAM |
| Indépendant (Fiji) | Rouge (EpCAM) | 1,578 | 64,045 | 28,813 | **−55,01 %** | Confirme Westhaven sur le canal rouge |

### 5.3 Viabilité cellulaire (Live/Dead — 1 champ par condition)

Formule : `Viabilité apparente (%) = vivantes / (vivantes + mortes) × 100`.

| Équipe / méthode | Avant (vivantes / total) | Viabilité avant | Après (vivantes / total) | Viabilité après | Variation |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Northbridge (≥ 200 px², sans Watershed) | 52 / 57 (5 mortes) | 91,23 % | 28 / 55 (27 mortes) | 50,91 % | −40,32 pts |
| Westhaven (≥ 0 px², sans Watershed) | 123 / 133 (10 mortes) | 92,48 % | 81 / 126 (45 mortes) | 64,29 % | −28,20 pts |
| Indépendant (≥ 200 px², avec Watershed) | 75 / 80 (5 mortes) | 93,75 % | 32 / 62 (30 mortes) | 51,61 % | **−42,14 pts** |

Voir le graphique comparatif : `results/figures/viability_comparison.png`.

---

## 6. Verdict scientifique et limites

- **Verdict** : nos mesures indépendantes confirment **Northbridge** en IHC (baisse de **−45,02 %** vs −44,73 % du marquage EpCAM) et en viabilité apparente (chute de **−42,14 pts** vs −40,32 pts), mais confirment **Westhaven** en IF (baisse de **−55,01 %** du signal rouge EpCAM). En revanche, elles invalident la mesure IF de Northbridge (canal bleu mesuré à la place du rouge, d'où une valeur figée à `25,99`) ainsi que les résultats IHC de Westhaven (canal hématoxyline mesuré au lieu du DAB et valeur aberrante à `140 %`). En viabilité, les effectifs plus élevés de Westhaven (133 et 126 contre 80 et 62) reflètent l'absence de seuil minimal de taille (`0 px²`), incluant des débris cellulaires.
- **Limites** :
  - Les images IHC et IF traitées sont des simulations numériques dérivées de champs positifs (pas de véritables réplicats biologiques indépendants).
  - En viabilité (1 seul champ par condition), l'étape *Watershed* entraîne une légère sur-segmentation sur quelques cellules à intensité interne non uniforme (ex. `1/2/6/8`, `18`, `26`, `27`, `58` sur `VIAB_BEFORE.tif (green)` ; `1/2`, `15/16`, `31/32` sur `VIAB_AFTER.tif (green)`). Les paramètres étant appliqués uniformément, la comparaison avant/après reste cohérente et reproductible.

---

## 7. Reproductibilité et déclaration d'utilisation de l'IA

1. Ouvrir les images brutes de `images/` dans **Fiji/ImageJ** et appliquer les paramètres détaillés en section 3 pour vérifier `fiji_results.csv`.
2. Ouvrir `analysis_starter.ipynb` dans **Google Colab** (ou Jupyter) avec les fichiers `fiji_results.csv` et `measurements_raw.csv`, puis exécuter l'ensemble des cellules pour régénérer les CSV dans `results/` et les figures dans `results/figures/`.

### Déclaration d'utilisation de l'IA


 **Assistance IA / technique** : Un assistant IA (Gemini) a été utilisé pour générer les scripts Python d'export CSV . L'ensemble des mesures Fiji, des décisions méthodologiques et des interprétations scientifiques reste sous la responsabilité du groupe.
