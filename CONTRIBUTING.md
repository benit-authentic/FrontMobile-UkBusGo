# 🤝 Guide de Contribution - UK Bus GO

Merci de votre intérêt pour contribuer à UK Bus GO ! Ce guide vous aidera à participer efficacement au développement du projet.

## 📋 Code de Conduite

En participant à ce projet, vous acceptez de respecter notre code de conduite. Soyez respectueux, inclusif et constructif dans toutes vos interactions.

## 🚀 Comment Contribuer

### 1. Fork et Clone
```bash
# Fork le repository sur GitHub
# Puis clonez votre fork
git clone https://github.com/[votre-username]/frontbus.git
cd frontbus
```

### 2. Configuration de l'environnement
```bash
# Installer Flutter (voir README.md pour les prérequis)
flutter pub get
flutter pub run build_runner build # Pour les modèles générés
```

### 3. Créer une branche
```bash
git checkout -b feature/nom-de-votre-fonctionnalite
# ou
git checkout -b fix/description-du-bug
```

## 📝 Standards de Code

### Conventions de Nommage
- **Fichiers** : `snake_case.dart`
- **Classes** : `PascalCase`
- **Variables/Fonctions** : `camelCase`
- **Constantes** : `UPPER_SNAKE_CASE`

### Structure des Fichiers
```dart
// Imports externes
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Imports internes
import '../models/user.dart';
import '../services/user_service.dart';

class ExempleWidget extends ConsumerStatefulWidget {
  const ExempleWidget({super.key});

  @override
  ConsumerState<ExempleWidget> createState() => _ExempleWidgetState();
}
```

### Commentaires et Documentation
```dart
/// Authentifie un utilisateur et retourne les informations de session
/// 
/// [phone] Numéro de téléphone de l'utilisateur
/// [password] Mot de passe en texte brut
/// [userType] Type d'utilisateur ('student' ou 'driver')
/// 
/// Returns [User] si l'authentification réussit, null sinon
static Future<User?> login(String phone, String password, String userType) async {
  // Implémentation...
}
```

## 🧪 Tests

### Tests Obligatoires
- Tests unitaires pour toute nouvelle logique métier
- Tests de widgets pour les nouveaux composants UI
- Tests d'intégration pour les nouveaux flux utilisateur

```bash
# Lancer les tests
flutter test

# Tests avec coverage
flutter test --coverage

# Tests d'intégration
flutter test integration_test/
```

### Exemple de Test
```dart
void main() {
  group('UserService Tests', () {
    test('should login successfully with valid credentials', () async {
      // Arrange
      const phone = '12345678';
      const password = 'password123';
      
      // Act
      final result = await UserService.login(phone, password, 'student');
      
      // Assert
      expect(result, isNotNull);
      expect(result?.type, UserType.student);
    });
  });
}
```

## 🎨 Guidelines UI/UX

### Thèmes et Couleurs
- Utiliser `Theme.of(context)` pour accéder aux couleurs
- Respecter le Material Design 3
- Support obligatoire des thèmes clair/sombre

### Responsive Design
```dart
// Utiliser MediaQuery pour les dimensions
Widget build(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  
  return screenWidth > 600 
    ? DesktopLayout() 
    : MobileLayout();
}
```

### Accessibilité
- Ajouter des `semanticsLabel` aux widgets
- Respecter les contrastes de couleurs
- Tailles de texte adaptatives

## 📦 Types de Contributions

### 🐛 Correction de Bugs
1. Vérifier qu'une issue existe pour le bug
2. Reproduire le problème localement
3. Corriger avec un code propre et testé
4. Ajouter des tests de régression

### ✨ Nouvelles Fonctionnalités
1. Créer ou commenter une issue pour discuter
2. Attendre validation de l'équipe
3. Implémenter avec tests complets
4. Mettre à jour la documentation

### 📚 Documentation
- Améliorer les commentaires dans le code
- Mettre à jour le README.md
- Ajouter des exemples d'utilisation
- Corriger les fautes de frappe

### 🔧 Refactoring
- Améliorer la lisibilité du code
- Optimiser les performances
- Respecter l'architecture existante
- Maintenir la compatibilité

## 🔍 Process de Review

### Avant de Soumettre
- [ ] Tests passent (`flutter test`)
- [ ] Code formaté (`dart format .`)
- [ ] Analyse statique OK (`flutter analyze`)
- [ ] Documentation mise à jour
- [ ] Commits bien formatés

### Pull Request
1. Titre clair et descriptif
2. Description détaillée des changements
3. Référencer les issues liées
4. Screenshots pour les changements UI
5. Tester sur Android et iOS si possible

### Template de PR
```markdown
## 📝 Description
Brève description des changements

## 🔗 Issues Liées
Fixes #123

## ✅ Checklist
- [ ] Tests ajoutés/mis à jour
- [ ] Documentation mise à jour
- [ ] Code review effectué
- [ ] Testé sur Android
- [ ] Testé sur iOS

## 📱 Screenshots
[Si applicable]
```

## 🏷️ Conventions de Commit

Utiliser [Conventional Commits](https://www.conventionalcommits.org/) :

```bash
feat: ajouter la fonctionnalité de recharge mobile money
fix: corriger la validation des QR codes
docs: mettre à jour le README avec les instructions d'installation
style: formater le code selon les standards Dart
refactor: restructurer les providers Riverpod
test: ajouter les tests unitaires pour UserService
chore: mettre à jour les dépendances Flutter
```

## 🚫 Ce qu'il ne faut PAS faire

- ❌ Pusher directement sur la branche main
- ❌ Ignorer les tests existants qui échouent
- ❌ Changer l'architecture sans discussion
- ❌ Ajouter des dépendances sans justification
- ❌ Commits avec des messages non descriptifs
- ❌ Code non formaté ou avec des warnings

## 🎯 Priorités du Projet

### 🔥 Haute Priorité
- Sécurité et authentification
- Performance et fluidité
- Stabilité et fiabilité des transactions
- Expérience utilisateur

### 📈 Moyenne Priorité
- Nouvelles fonctionnalités
- Optimisations UI/UX
- Tests et documentation
- Refactoring

### 💡 Basse Priorité
- Fonctionnalités expérimentales
- Optimisations prématurées
- Changements cosmétiques mineurs

## 📞 Questions et Support

- **Issues GitHub** : Pour bugs et demandes de fonctionnalités
- **Discussions** : Pour questions générales et idées
- **Email** : [email-du-projet@example.com]

## 🙏 Remerciements

Merci à tous les contributeurs qui aident à améliorer UK Bus GO ! Votre travail est précieux pour la communauté universitaire de Kara.

---

Happy coding! 🚌✨
