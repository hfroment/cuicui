
from PIL import Image
from pathlib import Path

# Répertoire contenant les PNG
repertoire = Path(r".")

# Nom du PDF de sortie
fichier_pdf = repertoire / "resultat.pdf"

# Récupération des PNG (triés par nom)
fichiers = sorted(repertoire.glob("*.png"))

if not fichiers:
    print("Aucun fichier PNG trouvé.")
    exit()

# Conversion des images en RGB
images = []

for fichier in fichiers:
    img = Image.open(fichier)
    
    # Gestion de la transparence
    if img.mode in ("RGBA", "LA") or "transparency" in img.info:
        img = img.convert("RGBA")
        fond = Image.new("RGB", img.size, "white")
        fond.paste(img, mask=img.getchannel("A"))
        img = fond
    else:
        img = img.convert("RGB")

    images.append(img)

# Création du PDF
images[0].save(
    fichier_pdf,
    save_all=True,
    append_images=images[1:]
)

print(f"PDF créé : {fichier_pdf}")
print(f"{len(images)} images intégrées.")
