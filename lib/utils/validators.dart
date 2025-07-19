import 'package:flutter/services.dart';

class Validators {
  // Validation du numéro de téléphone togolais
  static String? validateTogoPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez entrer votre numéro de téléphone';
    }
    
    final phone = value.trim();
    
    // Format attendu: +228XXXXXXXX (indicatif + 8 chiffres)
    final togoPhoneRegex = RegExp(r'^\+228[79]\d{7}$');
    
    if (!togoPhoneRegex.hasMatch(phone)) {
      if (!phone.startsWith('+228')) {
        return 'Le numéro doit commencer par +228';
      } else if (phone.length != 12) {
        return 'Le numéro doit contenir exactement 12 caractères (+228 + 8 chiffres)';
      } else if (!RegExp(r'^[79]').hasMatch(phone.substring(4, 5))) {
        return 'Le premier chiffre après +228 doit être 7 ou 9';
      } else {
        return 'Format de numéro invalide. Exemple: +22870123456';
      }
    }
    
    return null;
  }

  // Validation des noms et prénoms
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez entrer votre $fieldName';
    }
    
    final name = value.trim();
    
    // Minimum 2 caractères
    if (name.length < 2) {
      return 'Le $fieldName doit contenir au moins 2 caractères';
    }
    
    // Maximum 50 caractères (cohérent avec le backend)
    if (name.length > 50) {
      return 'Le $fieldName ne peut pas dépasser 50 caractères';
    }
    
    // Regex pour accepter uniquement les lettres, accents, espaces, tirets et apostrophes
    final nameRegex = RegExp(r'^[a-zA-ZÀ-ÿ\s\-\u0027]+$');
    
    if (!nameRegex.hasMatch(name)) {
      return 'Le $fieldName ne peut contenir que des lettres, espaces, tirets et apostrophes';
    }
    
    // Ne pas accepter uniquement des espaces ou caractères spéciaux
    if (name.replaceAll(RegExp(r'[\s\-\u0027]'), '').isEmpty) {
      return 'Le $fieldName doit contenir au moins une lettre';
    }
    
    return null;
  }

  // Validation du mot de passe
  static String? validatePassword(String? value, {bool isLogin = false}) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }
    
    // Pour la connexion, on ne vérifie que la présence
    if (isLogin) {
      return null;
    }
    
    // Pour l'inscription, on applique les règles strictes (cohérent avec le backend)
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    
    if (value.length > 100) {
      return 'Le mot de passe ne peut pas dépasser 100 caractères';
    }
    
    return null;
  }

  // Formateur de numéro de téléphone
  static String formatTogoPhone(String input) {
    // Enlever tous les caractères non numériques sauf le +
    String cleaned = input.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Si ça commence par 228, ajouter le +
    if (cleaned.startsWith('228') && cleaned.length == 11) {
      cleaned = '+$cleaned';
    }
    
    // Si ça commence par un chiffre (7 ou 9) et fait 8 chiffres, ajouter +228
    if (RegExp(r'^[79]\d{7}$').hasMatch(cleaned)) {
      cleaned = '+228$cleaned';
    }
    
    return cleaned;
  }
}

// Input formatter pour les noms (bloquer les chiffres et caractères spéciaux)
class NameInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Regex pour accepter uniquement lettres, espaces, tirets et apostrophes
    final regex = RegExp(r'^[a-zA-ZÀ-ÿ\s\-\u0027]*$');
    
    if (regex.hasMatch(newValue.text)) {
      return newValue;
    }
    
    return oldValue;
  }
}

// Input formatter pour les numéros de téléphone togolais
class TogoPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;
    
    // Permettre uniquement chiffres et le signe +
    newText = newText.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Si l'utilisateur tape 228 au début, ajouter automatiquement +
    if (newText.startsWith('228') && !newText.startsWith('+228')) {
      newText = '+$newText';
    }
    
    // Si l'utilisateur tape un chiffre (7 ou 9) au début, préfixer avec +228
    if (RegExp(r'^[79]').hasMatch(newText) && !newText.startsWith('+228')) {
      newText = '+228$newText';
    }
    
    // Limiter à 12 caractères maximum (+228 + 8 chiffres)
    if (newText.length > 12) {
      newText = newText.substring(0, 12);
    }
    
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
