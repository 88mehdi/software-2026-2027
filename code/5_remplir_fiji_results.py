# Recopie les 16 mesures exportées par ImageJ/Fiji dans fiji_results.csv (colonne value uniquement).
# À lancer depuis la racine du projet : python code/5_remplir_fiji_results.py
import pandas as pd

mesures = {}

ihc = pd.read_csv("results/1_IHC/IHC_mesures_fiji.csv")
for _, ligne in ihc.iterrows():
    image = ligne["Label"].split("-(")[0]
    mesures[(image, "dab_area_pct")] = f"{ligne['%Area']:.4f}"

fluo = pd.read_csv("results/2_IF/IF_mesures_fiji.csv")
for _, ligne in fluo.iterrows():
    if "(red)" in ligne["Label"]:
        mesures[(ligne["Label"].split(" (")[0], "mean_red")] = f"{ligne['Mean']:.4f}"

for champ in ["VIAB_BEFORE", "VIAB_AFTER"]:
    for etat in ["live", "dead"]:
        tableau = pd.read_csv(f"results/3_viabilite/comptage_{champ}_{etat}.csv")
        mesures[(champ + ".tif", etat + "_count")] = str(len(tableau))

resultats = pd.read_csv("fiji_results.csv", dtype=str)
resultats["value"] = [mesures[(i, m)] for i, m in zip(resultats["image"], resultats["metric"])]
resultats.to_csv("fiji_results.csv", index=False)
print(resultats)
