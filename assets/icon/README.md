# 📱 Icône de l'application UK BUS GO

## Instructions pour ajouter l'icône

### 1. Créer l'icône
- **Format** : PNG avec transparence
- **Taille** : 1024x1024 pixels
- **Nom** : `app_icon.png`
- **Emplacement** : Placer le fichier ici (`assets/icon/app_icon.png`)

### 2. Design recommandé
- Icône de bus simple et moderne avec "UK BUS GO"
- Couleurs : Bleu (#2196F3) et blanc
- Design vectoriel/flat design
- Lisible même en petite taille (16x16px)

### 3. Générer les icônes
Après avoir placé `app_icon.png` dans ce dossier :

```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

### 4. Exemple d'icône Bus
Vous pouvez créer une icône avec :
- Un bus stylisé
- Couleur principale : #2196F3 (bleu Material)
- Arrière-plan transparent ou blanc
- Style minimaliste et moderne

### 5. Outils recommandés
- **Canva** : Templates d'icônes d'app
- **Figma** : Design vectoriel
- **GIMP** : Gratuit et complet
- **Adobe Illustrator** : Professionnel

### 6. Tailles générées automatiquement
Le package générera automatiquement :
- Android : hdpi, mdpi, xhdpi, xxhdpi, xxxhdpi
- iOS : 20pt à 1024pt (toutes les tailles)
- Web : favicon et icônes PWA
- Windows : .ico
- macOS : .icns
