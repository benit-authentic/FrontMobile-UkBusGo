# 📱 Guide Génération APK Flutter - UK Bus GO

Ce guide vous accompagne pour créer l'APK de votre application Flutter connectée au backend Railway.

## 🔧 1. Vérification de la configuration

### 1.1 Configuration API mise à jour ✅
Le fichier `lib/config/api_config.dart` pointe maintenant vers Railway :
```dart
static const String _productionBaseUrl = 'https://web-production-554b.up.railway.app/api';
```

### 1.2 Test de connexion
```bash
cd frontbus
flutter run
# Testez la connexion dans l'app ou utilisez l'écran de test API
```

## 🏗️ 2. Préparation pour la production

### 2.1 Configuration Android
Vérifiez `android/app/build.gradle` :

```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        applicationId "com.ukbus.frontbus"  // Votre ID unique
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.debug  // Pour test
            minifyEnabled false
            shrinkResources false
        }
    }
}
```

### 2.2 Permissions réseau
Vérifiez `android/app/src/main/AndroidManifest.xml` :

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Permission Internet pour API Railway -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    
    <application
        android:label="UK Bus GO"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:usesCleartextTraffic="false">  <!-- HTTPS uniquement -->
        
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme">
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
```

## 🚀 3. Génération de l'APK

### 3.1 Nettoyage préalable
```bash
cd frontbus
flutter clean
flutter pub get
```

### 3.2 Build APK Release
```bash
flutter build apk --release
```

### 3.3 Build APK Split (recommandé pour le partage)
```bash
# APK optimisé par architecture (plus petit)
flutter build apk --release --split-per-abi

# APK universel (compatible tous devices)
flutter build apk --release --no-split-per-abi
```

## 📦 4. Localisation des APK

Après le build, les APK se trouvent dans :
```
frontbus/build/app/outputs/flutter-apk/
├── app-release.apk                    # APK universel
├── app-armeabi-v7a-release.apk      # ARM 32-bit
├── app-arm64-v8a-release.apk        # ARM 64-bit (le plus courant)
└── app-x86_64-release.apk           # x86 64-bit
```

### APK recommandé pour le partage :
- **`app-release.apk`** : Compatible avec tous les appareils (plus volumineux)
- **`app-arm64-v8a-release.apk`** : Pour la plupart des smartphones récents (plus petit)

## 📋 5. Vérification de l'APK

### 5.1 Informations APK
```bash
# Taille et informations
flutter build apk --release --analyze-size

# Vérifier les permissions
aapt dump permissions build/app/outputs/flutter-apk/app-release.apk
```

### 5.2 Test sur appareil
```bash
# Installer directement sur device connecté
flutter install --release

# Ou manuellement
adb install build/app/outputs/flutter-apk/app-release.apk
```

## 🔒 6. Signature APK (Optionnel pour le partage)

### 6.1 Créer un keystore
```bash
keytool -genkey -v -keystore frontbus-release-key.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias frontbus
```

### 6.2 Configuration signature
Créez `android/key.properties` :
```properties
storePassword=votre_mot_de_passe
keyPassword=votre_mot_de_passe
keyAlias=frontbus
storeFile=../frontbus-release-key.keystore
```

### 6.3 Configuration build.gradle
Dans `android/app/build.gradle` :
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

## 📤 7. Partage de l'APK

### 7.1 Méthodes de partage
- **Google Drive** : Upload + lien de partage
- **WeTransfer** : Partage temporaire
- **Telegram/WhatsApp** : Envoi direct (< 100MB)
- **GitHub Releases** : Pour les versions officielles

### 7.2 Instructions pour vos amis
```
📱 Installation UK Bus GO

1. Téléchargez le fichier app-release.apk
2. Sur Android : Paramètres → Sécurité → Sources inconnues → Activez
3. Ouvrez le fichier APK téléchargé
4. Suivez les instructions d'installation
5. L'app se connecte automatiquement au serveur Railway

⚠️ L'application nécessite Internet pour fonctionner
✅ Tous les données sont synchronisées en temps réel
```

## 🧪 8. Test complet

### 8.1 Checklist avant partage
- [ ] APK généré sans erreur
- [ ] Test connexion Railway (API)
- [ ] Test login étudiant/chauffeur
- [ ] Test achat ticket
- [ ] Test validation QR code
- [ ] Test sur plusieurs appareils

### 8.2 Commandes de test
```bash
# Test complet local
flutter test

# Analyse de l'APK
flutter build apk --release --analyze-size

# Installation et test
adb install build/app/outputs/flutter-apk/app-release.apk
```

## 📊 9. Tailles APK typiques

- **APK universel** : ~20-50 MB
- **APK ARM64** : ~15-30 MB
- **APK avec optimisations** : ~10-25 MB

## 🆘 10. Dépannage

### Erreur de build
```bash
flutter clean
flutter pub get
flutter doctor  # Vérifier la configuration
```

### Erreur de connexion API
- Vérifiez que Railway backend fonctionne
- Testez l'URL dans un navigateur
- Vérifiez les permissions Internet

### APK trop volumineux
```bash
# Build optimisé
flutter build apk --release --shrink --obfuscate --split-debug-info=debug-info/
```

---

## 🎯 Résultat final

✅ **APK prêt pour le partage**  
✅ **Connexion Railway configurée**  
✅ **Compatible tous appareils Android**  
✅ **Prêt pour distribution**

Votre APK se trouve dans : `frontbus/build/app/outputs/flutter-apk/app-release.apk`
