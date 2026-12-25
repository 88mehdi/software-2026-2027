// Tests : que se passe-t-il si on change un réglage ?
dossier = getArgument();
if (dossier == "") dossier = getDirectory("Dossier du projet");
if (!endsWith(dossier, "/")) dossier = dossier + "/";
sortie = dossier + "results/verifications/";
setBatchMode(true);
setOption("BlackBackground", true);
run("Set Measurements...", "area area_fraction limit redirect=None decimal=4");

// Test A : le choix de Westhaven (hématoxyline) face au DAB, seuil 0-150
// Test B : le DAB avec d'autres seuils
images = newArray("IHC_NEG_01","IHC_NEG_02","IHC_NEG_03","IHC_POS_01","IHC_POS_02","IHC_POS_03","IHC_TRT_01","IHC_TRT_02","IHC_TRT_03");
seuils = newArray(110, 130, 150, 170, 190, 210);
a = "image,composante,seuil,surface_pct\n";
b = "image,seuil,dab_area_pct\n";
for (i = 0; i < images.length; i++) {
    open(dossier + "images/" + images[i] + ".tif");
    original = getTitle();
    run("Colour Deconvolution", "vectors=[H DAB] hide");
    selectWindow(original + "-(Colour_1)");
    setThreshold(0, 150);
    a = a + images[i] + ",hematoxyline,150," + d2s(getValue("%Area limit"), 4) + "\n";
    if (images[i] == "IHC_POS_01") {
        // Preuve : ce que Westhaven sélectionne
        run("Create Selection");
        selectWindow(original);
        run("Restore Selection");
        run("Properties... ", "stroke=yellow width=2");
        run("Add Selection...");
        run("Select None");
        run("Flatten");
        saveAs("Jpeg", sortie + "test_hematoxyline_IHC_POS_01.jpg");
    }
    selectWindow(original + "-(Colour_2)");
    setThreshold(0, 150);
    a = a + images[i] + ",DAB,150," + d2s(getValue("%Area limit"), 4) + "\n";
    for (s = 0; s < seuils.length; s++) {
        setThreshold(0, seuils[s]);
        b = b + images[i] + "," + seuils[s] + "," + d2s(getValue("%Area limit"), 4) + "\n";
    }
    run("Close All");
}
File.saveString(a, sortie + "test_composante_ihc.csv");
File.saveString(b, sortie + "test_seuil_ihc.csv");

// Test C : comptages avec d'autres réglages
v = "image,type,seuil,taille_min_px2,fill_holes_watershed,bords,nombre\n";
// notre réglage, puis un seul changement à la fois
v = v + compter(50, 500, true, false);
v = v + compter(40, 500, true, false);
v = v + compter(60, 500, true, false);
v = v + compter(80, 500, true, false);
v = v + compter(100, 500, true, false);
v = v + compter(50, 200, true, false);
v = v + compter(50, 800, true, false);
v = v + compter(50, 500, false, false);
v = v + compter(50, 500, true, true);
// réglages déclarés par Northbridge, puis par Westhaven
v = v + compter(80, 200, false, true);
v = v + compter(80, 0, false, true);
File.saveString(v, sortie + "test_reglages_comptage.csv");

function compter(seuil, mini, separer, exclure) {
    champs = newArray("VIAB_BEFORE", "VIAB_AFTER");
    canaux = newArray("green", "red");
    noms = newArray("live", "dead");
    texte = "";
    for (k = 0; k < 2; k++) {
        for (c = 0; c < 2; c++) {
            run("Clear Results");
            open(dossier + "images/" + champs[k] + ".tif");
            original = getTitle();
            run("Split Channels");
            selectWindow(original + " (" + canaux[c] + ")");
            setThreshold(seuil, 255);
            run("Convert to Mask");
            if (separer) { run("Fill Holes"); run("Watershed"); }
            options = "size=" + mini + "-Infinity pixel circularity=0.00-1.00 display clear";
            if (exclure) options = options + " exclude";
            run("Analyze Particles...", options);
            w = "non"; if (separer) w = "oui";
            e = "gardes"; if (exclure) e = "exclus";
            texte = texte + champs[k] + "," + noms[c] + "," + seuil + "," + mini + "," + w + "," + e + "," + nResults + "\n";
            run("Close All");
        }
    }
    return texte;
}
