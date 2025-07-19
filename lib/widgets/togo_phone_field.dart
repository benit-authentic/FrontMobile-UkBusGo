import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class TogoPhoneField extends StatefulWidget {
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final String? initialValue;
  final bool enabled;

  const TogoPhoneField({
    super.key,
    this.controller,
    this.validator,
    this.onChanged,
    this.initialValue,
    this.enabled = true,
  });

  @override
  State<TogoPhoneField> createState() => _TogoPhoneFieldState();
}

class _TogoPhoneFieldState extends State<TogoPhoneField> {
  String? _completeNumber;

  @override
  Widget build(BuildContext context) {
    return IntlPhoneField(
      controller: widget.controller,
      initialCountryCode: 'TG', // Togo par défaut
      initialValue: widget.initialValue,
      enabled: widget.enabled,
      onCountryChanged: null, // Désactive le changement de pays
      showCountryFlag: true, // Afficher le drapeau du Togo
      showDropdownIcon: false, // Masquer l'icône de dropdown
      readOnly: false, // Le champ reste éditable pour le numéro
      decoration: InputDecoration(
        labelText: 'Numéro de téléphone',
        hintText: '90123456',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      languageCode: 'fr', // Interface en français
      disableLengthCheck: false, // Active la validation de longueur
      onChanged: (phone) {
        _completeNumber = phone.completeNumber;
        // Mettre à jour le controller avec le numéro complet
        if (widget.controller != null && widget.controller!.text != phone.number) {
          widget.controller!.text = phone.number;
        }
        widget.onChanged?.call(phone.completeNumber);
      },
      validator: (phone) {
        if (phone == null || phone.number.isEmpty) {
          return 'Veuillez entrer votre numéro de téléphone';
        }
        
        // Validation spécifique pour le Togo
        final number = phone.number;
        
        // Le numéro local doit commencer par 7 ou 9 et avoir 8 chiffres
        if (!RegExp(r'^[79]\d{7}$').hasMatch(number)) {
          return 'Format invalide. Ex: 90123456 ou 70123456';
        }
        
        // Appeler le validator personnalisé si fourni
        return widget.validator?.call(phone.completeNumber);
      },
      keyboardType: TextInputType.phone,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }

  // Getter pour récupérer le numéro complet depuis l'extérieur
  String? get completeNumber => _completeNumber;
}

// Extension pour faciliter l'utilisation dans les formulaires
extension TogoPhoneFieldController on TextEditingController {
  String get completePhoneNumber {
    // Si le texte commence déjà par +228, le retourner tel quel
    if (text.startsWith('+228')) {
      return text;
    }
    // Sinon, ajouter le préfixe +228
    return '+228$text';
  }
}
