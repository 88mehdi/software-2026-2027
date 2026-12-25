// Viabilité : compter les cellules vertes (vivantes) et rouges (mortes).
dossier = getArgument();
if (dossier == "") dossier = getDirectory("Dossier du projet");
if (!endsWith(dossier, "/")) dossier = dossier + "/";
sortie = dossier + "results/3_viabilite/";
SEUIL = 50;
TAILLE_MIN = 500;
images = newArray("VIAB_BEFORE", "VIAB_AFTER");
canaux = newArray("green", "red");
noms = newArray("live", "dead");

setBatchMode(true);
setOption("BlackBackground", true);
run("Set Measurements...", "area centroid shape display redirect=None decimal=4");
resume = "image,type,nombre\n";
for (i = 0; i < images.length; i++) {
    for (c = 0; c < 2; c++) {
        run("Clear Results");
        roiManager("reset");
        open(dossier + "images/" + images[i] + ".tif");
        original = getTitle();
        run("Duplicate...", "title=fond");
        selectWindow(original);
        // 1. Séparer les canaux
        run("Split Channels");
        selectWindow(original + " (" + canaux[c] + ")");
        // 2. Seuil fixe
        setThreshold(SEUIL, 255);
        run("Convert to Mask");
        // 3. Boucher les trous, puis séparer les cellules collées
        run("Fill Holes");
        run("Watershed");
        // 4. Compter les objets assez grands, bords compris
        run("Analyze Particles...", "size=" + TAILLE_MIN + "-Infinity pixel circularity=0.00-1.00 display clear add");
        n = nResults;
        for (r = 0; r < n; r++) setResult("Label", r, images[i] + "_" + noms[c]);
        updateResults();
        saveAs("Results", sortie + "comptage_" + images[i] + "_" + noms[c] + ".csv");
        resume = resume + images[i] + ".tif," + noms[c] + "_count," + n + "\n";
        // Preuve : chaque cellule comptée est entourée et numérotée
        selectWindow("fond");
        setFont("SansSerif", 14, "bold");
        for (r = 0; r < n; r++) {
            roiManager("select", r);
            Overlay.addSelection("white", 1);
            setColor("yellow");
            Overlay.drawString("" + (r + 1), getResult("X", r) - 7, getResult("Y", r) + 7);
        }
        run("Select None");
        Overlay.show();
        run("Flatten");
        titre = images[i];
        legende(titre + "   " + noms[c] + " = " + n + "   seuil " + SEUIL + "-255, min " + TAILLE_MIN + " px2, Fill Holes + Watershed");
        saveAs("Jpeg", sortie + "preuve_" + images[i] + "_" + noms[c] + ".jpg");
        run("Close All");
    }
}
File.saveString(resume, sortie + "resume_comptages.csv");

// Écrit les paramètres dans un bandeau noir ajouté au-dessus de l'image de preuve
function legende(texte) {
    run("Canvas Size...", "width=" + getWidth() + " height=" + (getHeight() + 44) + " position=Bottom-Center zero");
    setColor(0, 0, 0);
    fillRect(0, 0, getWidth(), 44);
    setFont("SansSerif", 18, "bold");
    setColor(255, 255, 255);
    drawString(texte, 12, 36);
}
