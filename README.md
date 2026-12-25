# ASTER, CASE 2 

Module Open Science & Free Software, Master 1 Sciences pharmacologiques, USTHB, 2026–2027

**Réponse courte.** Aucun des deux laboratoires n'a raison sur tout. Northbridge a bien mesuré l'IHC, mais s'est trompé de canal en immunofluorescence. Westhaven a fait l'inverse. Nos mesures montrent une baisse du marquage EpCAM dans les images traitées (−45 % en IHC, −55 % en IF) et une viabilité apparente qui passe de 93 % à 48 %. Ces images sont des simulations : elles permettent de juger les méthodes, pas de prouver l'effet d'un médicament.

## 1. Objectif et contributions

Deux laboratoires analysent les mêmes 14 images et se contredisent. Nous refaisons les mesures pour savoir quelles affirmations les données soutiennent.

| Membre  | Contribution |
|---|---|
| Membre 1 | Réalisation principale du projet — remplissage de `fiji_results.csv`, contrôle qualité et nettoyage des données sous Python, génération des tableaux et graphiques comparatifs, mise en place de `analysis_starter.ipynb`, gestion Git/GitHub et rédaction du rapport `README.md`. |
| Membre 2 | Mesures Fiji/ImageJ (IHC, IF, Live/Dead), relecture ponctuelle du `README.md` et vérification orthographique. |
| Membre 3 | Consultation du notebook et vérification visuelle des graphiques finaux. |
| Membre 4 | Vérification finale de l'accessibilité des liens et du respect des consignes de remise. |


## 2. Méthodes

Toutes les mesures portent sur l'image entière, avec les mêmes réglages pour toutes les conditions.

| Analyse | Étapes | Réglages | Macro |
|---|---|---|---|
| IHC | Colour Deconvolution H DAB, composante DAB (Colour_2), seuil, % de surface | seuil 0–150 | [1_ihc.ijm](code/1_ihc.ijm) |
| IF | Séparation des canaux, moyenne du rouge | aucun seuil | [2_if.ijm](code/2_if.ijm) |
| Comptage | Séparation des canaux, seuil, Fill Holes, Watershed, Analyze Particles | seuil 50–255, minimum 500 px², circularité 0–1, bords gardés | [3_viabilite.ijm](code/3_viabilite.ijm) |

**Pourquoi le DAB à 0–150 ?** Le DAB est le colorant brun qui révèle EpCAM. L'hématoxyline (bleue) colore les noyaux. À 150, les contrôles négatifs restent à 0,0035 % ou moins et la sélection suit l'épithélium brun.

**Rôle des contrôles.** Les négatifs n'ont pas reçu d'anticorps primaire : ils indiquent le bruit de fond et doivent rester proches de zéro. Les positifs montrent que le marquage fonctionne.

**Ce que la mesure signifie.** Le pourcentage est une surface au-dessus d'un seuil, pas une quantité de protéine. Les comparaisons ne valent que si la coloration, l'acquisition et les réglages sont identiques.

**Pourquoi ces réglages de comptage ?** Au seuil 50, les cellules pâles sont entières. À 80, certaines sont oubliées ou coupées en deux. Watershed sépare les cellules collées et le minimum de 500 px² écarte les débris. Les cellules coupées par le bord sont gardées, car leur couleur reste identique.

### Preuves

| Analyse | Export | Images de preuve |
|---|---|---|
| IHC | [IHC_mesures_fiji.csv](results/1_IHC/IHC_mesures_fiji.csv) | [NEG_01](results/1_IHC/preuve_IHC_NEG_01.jpg), [NEG_02](results/1_IHC/preuve_IHC_NEG_02.jpg), [NEG_03](results/1_IHC/preuve_IHC_NEG_03.jpg), [POS_01](results/1_IHC/preuve_IHC_POS_01.jpg), [POS_02](results/1_IHC/preuve_IHC_POS_02.jpg), [POS_03](results/1_IHC/preuve_IHC_POS_03.jpg), [TRT_01](results/1_IHC/preuve_IHC_TRT_01.jpg), [TRT_02](results/1_IHC/preuve_IHC_TRT_02.jpg), [TRT_03](results/1_IHC/preuve_IHC_TRT_03.jpg) |
| IF | [IF_mesures_fiji.csv](results/2_IF/IF_mesures_fiji.csv) | rouge : [NEG](results/2_IF/preuve_IF_NEG_01_red.jpg), [POS](results/2_IF/preuve_IF_POS_01_red.jpg), [TRT](results/2_IF/preuve_IF_TRT_01_red.jpg) ; bleu : [NEG](results/2_IF/preuve_IF_NEG_01_blue.jpg), [POS](results/2_IF/preuve_IF_POS_01_blue.jpg), [TRT](results/2_IF/preuve_IF_TRT_01_blue.jpg) |
| Avant traitement | [vivantes](results/3_viabilite/comptage_VIAB_BEFORE_live.csv), [mortes](results/3_viabilite/comptage_VIAB_BEFORE_dead.csv) | [vivantes](results/3_viabilite/preuve_VIAB_BEFORE_live.jpg), [mortes](results/3_viabilite/preuve_VIAB_BEFORE_dead.jpg) |
| Après traitement | [vivantes](results/3_viabilite/comptage_VIAB_AFTER_live.csv), [mortes](results/3_viabilite/comptage_VIAB_AFTER_dead.csv) | [vivantes](results/3_viabilite/preuve_VIAB_AFTER_live.jpg), [mortes](results/3_viabilite/preuve_VIAB_AFTER_dead.jpg) |

Les 16 valeurs finales sont dans [fiji_results.csv](fiji_results.csv).

### Un choix mis à l'épreuve

Westhaven mesure l'hématoxyline et l'appelle signal EpCAM. Sur `IHC_POS_01`, avec le même seuil :

| Composante | Surface sélectionnée |
|---|---:|
| DAB | 55,55 % |
| Hématoxyline | 13,46 % |

L'hématoxyline [entoure les noyaux](results/verifications/test_hematoxyline_IHC_POS_01.jpg), pas le marquage brun. Sur les neuf images, elle donne plus de surface aux négatifs (35 % en moyenne) qu'aux positifs (15 %) : elle ne peut pas mesurer EpCAM ([tableau](results/verifications/test_composante_ihc.csv)).

## 3. Évaluation FAIR et qualité des données

| Principe | Problème dans le dossier reçu | Conséquence | Amélioration |
|---|---|---|---|
| Facile à trouver | Pas de DOI ni de description des données | Dossier difficile à citer | Dépôt archivé avec DOI et métadonnées |
| Accessible | Fichiers transmis dans une archive, sans adresse stable | Accès dépendant d'une personne | Dépôt Git public |
| Interopérable | CSV et TIFF ouverts, mais colonnes sans dictionnaire ni unités | `dab_area_pct` et `mean_red` trompeurs | Dictionnaire des colonnes |
| Réutilisable | Ni licence, ni version de logiciel, ni macro | Mesures impossibles à refaire à l'identique | Licence, versions et macros |

[measurements_raw.csv](measurements_raw.csv) contient 34 lignes. Il n'a pas été modifié. La [version nettoyée](results/measurements_clean.csv) en contient 30.

| Problème | Ligne | Décision | Effectif |
|---|---|---|---:|
| 2 doublons exacts | Northbridge `IHC_NEG_01`, Westhaven `IHC_NEG_02` | Garder un exemplaire | 34 → 32 |
| 1 valeur manquante | Northbridge `IHC_NEG_02` | Retirer, ne rien inventer | 32 → 31 |
| 1 valeur impossible | Westhaven `IHC_TRT_03` = 140 % | Retirer, ne pas corriger | 31 → 30 |

La valeur de 140 % est probablement une erreur d'export : la moyenne publiée par Westhaven (15,82 %) suppose environ 23,9 % pour ce champ, et notre mesure de l'hématoxyline donne 23,65 %.

**Conséquence.** Sans ce champ, Westhaven semble montrer une baisse de 24 %. C'est un artefact : sur les champs 01 et 02, la variation est de +2,8 %.

**Noms trompeurs.** Chez Westhaven, `dab_area_pct` contient de l'hématoxyline. Chez Northbridge, `mean_red` contient le canal bleu. Nous gardons ces lignes pour comparer les laboratoires, mais elles ne mesurent pas EpCAM.

## 4. Résultats

### IHC

![Comparaison IHC](results/figures/ihc_comparison.png)

| Équipe | Négatif | Positif | Traité | Variation |
|---|---:|---:|---:|---:|
| Northbridge | 0,00 % (n = 2) | 55,51 % (n = 3) | 30,68 % (n = 3) | −44,7 % |
| Westhaven | 35,61 % (n = 3) | 15,48 % (n = 3) | 11,80 % (n = 2) | non interprétable |
| Nos mesures | 0,00 % (n = 3) | 55,37 % (n = 3) | 30,44 % (n = 3) | −45,0 % |

Nos valeurs sont 0,1 à 0,3 point sous celles de Northbridge dans les champs marqués. Une différence de version ou d'arrondi est possible, mais nous ne l'avons pas démontrée.

Le seuil change l'ampleur de la baisse, pas son sens : −62 % à 110 et −26 % à 210 ([tableau](results/verifications/test_seuil_ihc.csv)).

### Immunofluorescence (moyenne de gris, 0–255)

| Équipe | Canal mesuré | Négatif | Positif | Traité | Variation |
|---|---|---:|---:|---:|---:|
| Northbridge | bleu | 25,99 | 25,99 | 25,99 | 0 % |
| Westhaven | rouge | 1,58 | 64,05 | 28,81 | −55 % |
| Nos mesures | rouge | 1,58 | 64,05 | 28,81 | −55 % |

La valeur de Northbridge est exactement notre moyenne du canal bleu, donc des noyaux. Un négatif aussi intense que le positif aurait dû les alerter.

### Viabilité apparente

Viabilité = vivantes / (vivantes + mortes) × 100.

![Comparaison de la viabilité](results/figures/viability_comparison.png)

| Équipe | Avant (vivantes / mortes) | Après (vivantes / mortes) |
|---|---:|---:|
| Northbridge | 91,2 % (52 / 5) | 50,9 % (28 / 27) |
| Westhaven | 92,5 % (123 / 10) | 64,3 % (81 / 45) |
| Nos mesures | 93,1 % (67 / 5) | 48,3 % (28 / 30) |

En appliquant les réglages déclarés par chaque laboratoire, nous retrouvons exactement leurs comptages ([tableau](results/verifications/test_reglages_comptage.csv)). Westhaven n'a pas de taille minimale et compte les débris. Northbridge ne sépare pas les cellules collées, donc il lui manque des cellules, mais son pourcentage reste proche du nôtre.

Tableaux complets : [comparison_all.csv](results/comparison_all.csv), [ihc_summary.csv](results/ihc_summary.csv), [viability_summary.csv](results/viability_summary.csv).

## 5. Verdict

| Affirmation | Soutenue ? | Raison |
|---|---|---|
| Northbridge : le marquage IHC diminue | Oui | Bonne composante, négatifs à zéro, résultat retrouvé |
| Northbridge : la fluorescence ne change pas | Non | Canal bleu mesuré à la place du rouge |
| Westhaven : pas de baisse en IHC | Non | Hématoxyline mesurée à la place du DAB |
| Westhaven : le rouge diminue en IF | Oui | Bon canal, valeurs identiques aux nôtres |
| Westhaven : sans filtre de taille, le comptage est exhaustif | Non | Les débris sont comptés comme des cellules |

## 6. Limites

- Les images traitées sont des dérivés numériques des positives. En IF, le rouge traité est le rouge positif multiplié par 0,45. Les champs ne sont pas des répétitions biologiques, donc aucune conclusion sur un médicament n'est possible.
- Il n'y a qu'une image par condition en IF et en viabilité.
- Le comptage dépend des réglages. Dans `VIAB_AFTER`, une cellule verte pâle en haut n'est pas comptée. Avec elle, la viabilité serait de 49,2 %.
- Aucune échelle n'est fournie : les surfaces sont en pixels².

## 7. Reproduire le travail

1. Cloner le dépôt et ouvrir Fiji.
2. Lancer les macros 1 à [4](code/4_tests_reglages.ijm) avec *Plugins > Macros > Run* et choisir le dossier du projet.
3. Lancer `python code/5_remplir_fiji_results.py` ([script](code/5_remplir_fiji_results.py)).
4. Exécuter [analysis_starter.ipynb](analysis_starter.ipynb) dans l'ordre. Dans Colab, charger `measurements_raw.csv` et `fiji_results.csv`.

Versions utilisées : ImageJ 1.54u (le moteur de Fiji) avec le plugin Colour Deconvolution de Fiji ; Python 3.13.18, pandas 3.0.5, matplotlib 3.11.2.

Sources : [images](images/), [rapport de Northbridge](NORTHBRIDGE_REPORT.md), [note de Westhaven](WESTHAVEN_MEMO.md). La note interne est exclue par [.gitignore](.gitignore) et n'apparaît pas dans l'historique. Une première version a été préparée sur la branche analyse-fiji-python puis fusionnée dans main ; les révisions suivantes ont été faites directement sur main.



---

## 8.  déclaration d'utilisation de l'IA



 **Assistance IA / technique** : Un assistant IA (Gemini) a été utilisé pour générer les scripts Python d'export CSV . L'ensemble des mesures Fiji, des décisions méthodologiques et des interprétations scientifiques reste sous la responsabilité du groupe.
