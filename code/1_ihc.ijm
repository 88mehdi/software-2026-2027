// IHC : % de surface brune (DAB = EpCAM) sur l'image entière.
// Dans Fiji : Plugins > Macros > Run, puis choisir le dossier du projet.
dossier = getArgument();
if (dossier == "") dossier = getDirectory("Dossier du projet");
if (!endsWith(dossier, "/")) dossier = dossier + "/";
sortie = dossier + "results/1_IHC/";
SEUIL = 150;
images = newArray("IHC_NEG_01","IHC_NEG_02","IHC_NEG_03","IHC_POS_01","IHC_POS_02","IHC_POS_03","IHC_TRT_01","IHC_TRT_02","IHC_TRT_03");

setBatchMode(true);
run("Clear Results");
run("Set Measurements...", "area mean min area_fraction limit display redirect=None decimal=4");
for (i = 0; i < images.length; i++) {
    nom = images[i];
    open(dossier + "images/" + nom + ".tif");
    original = getTitle();
    // 1. Séparer les colorants
    run("Colour Deconvolution", "vectors=[H DAB] hide");
    // 2. Garder le DAB (Colour_2)
    selectWindow(original + "-(Colour_2)");
    // 3. Même seuil pour les neuf images
    setThreshold(0, SEUIL);
    // 4. Mesurer l'image entière
    run("Measure");
    updateResults();
    // Preuve : contour de la zone sélectionnée sur l'original
    pct = getResult("%Area", nResults - 1);
    if (pct > 0) run("Create Selection");
    selectWindow(original);
    if (pct > 0) run("Restore Selection");
    if (pct > 0) run("Properties... ", "stroke=cyan width=2");
    if (pct > 0) run("Add Selection...");
    run("Select None");
    run("Flatten");
    legende(nom + "   DAB 0-" + SEUIL + "   surface = " + d2s(pct, 4) + " %");
    saveAs("Jpeg", sortie + "preuve_" + nom + ".jpg");
    run("Close All");
}
updateResults();
saveAs("Results", sortie + "IHC_mesures_fiji.csv");

// Écrit les paramètres dans un bandeau noir ajouté au-dessus de l'image de preuve
function legende(texte) {
    run("Canvas Size...", "width=" + getWidth() + " height=" + (getHeight() + 44) + " position=Bottom-Center zero");
    setColor(0, 0, 0);
    fillRect(0, 0, getWidth(), 44);
    setFont("SansSerif", 26, "bold");
    setColor(255, 255, 255);
    drawString(texte, 12, 36);
}
