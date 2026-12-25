// IF : intensité moyenne du rouge (EpCAM) sur l'image entière, sans seuil.
dossier = getArgument();
if (dossier == "") dossier = getDirectory("Dossier du projet");
if (!endsWith(dossier, "/")) dossier = dossier + "/";
sortie = dossier + "results/2_IF/";
images = newArray("IF_NEG_01", "IF_POS_01", "IF_TRT_01");
canaux = newArray("red", "green", "blue");

setBatchMode(true);
run("Clear Results");
run("Set Measurements...", "area mean standard min display redirect=None decimal=4");
for (i = 0; i < images.length; i++) {
    nom = images[i];
    open(dossier + "images/" + nom + ".tif");
    original = getTitle();
    // 1. Séparer les canaux
    run("Split Channels");
    // 2. Mesurer chaque canal : le rouge est notre mesure, le bleu sert de vérification
    for (c = 0; c < 3; c++) {
        selectWindow(original + " (" + canaux[c] + ")");
        run("Select None");
        run("Measure");
        updateResults();
        // Preuve : canal rouge et canal bleu en gris, avec la moyenne écrite dessus
        if (c != 1) {
            moyenne = getResult("Mean", nResults - 1);
            run("Grays");
            run("RGB Color");
            legende(nom + "   canal " + canaux[c] + "   moyenne = " + d2s(moyenne, 4));
            saveAs("Jpeg", sortie + "preuve_" + nom + "_" + canaux[c] + ".jpg");
        }
    }
    run("Close All");
}
updateResults();
saveAs("Results", sortie + "IF_mesures_fiji.csv");

// Écrit les paramètres dans un bandeau noir ajouté au-dessus de l'image de preuve
function legende(texte) {
    run("Canvas Size...", "width=" + getWidth() + " height=" + (getHeight() + 44) + " position=Bottom-Center zero");
    setColor(0, 0, 0);
    fillRect(0, 0, getWidth(), 44);
    setFont("SansSerif", 26, "bold");
    setColor(255, 255, 255);
    drawString(texte, 12, 36);
}
