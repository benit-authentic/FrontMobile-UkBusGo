import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import '../utils/validators.dart';
import '../utils/error_utils.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/togo_phone_field.dart';
import 'main_student_screen.dart';
import 'driver_main_page.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthPage extends ConsumerStatefulWidget {
  final String userType;
  const AuthPage({super.key, required this.userType});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _completePhoneNumber; // Stocker le numéro complet

  @override
  void initState() {
    super.initState();
    // Les chauffeurs sont toujours en mode connexion
    if (widget.userType == 'driver') {
      _isLogin = true;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // Évaluer la sécurité du mot de passe
  String _getPasswordStrength(String password) {
    if (password.isEmpty) return '';
    
    int score = 0;
    
    // Longueur
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    
    // Minuscules et majuscules
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    
    // Chiffres
    if (password.contains(RegExp(r'[0-9]'))) score++;
    
    // Caractères spéciaux
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;
    
    if (score <= 2) return 'Faible';
    if (score <= 4) return 'Moyen';
    return 'Fort';
  }

  Color _getPasswordStrengthColor(String strength) {
    switch (strength) {
      case 'Faible':
        return Colors.red;
      case 'Moyen':
        return Colors.orange;
      case 'Fort':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final isConnected = await UserService.testConnection();
      setState(() {
        _errorMessage = isConnected 
            ? 'Connexion au serveur réussie ✅' 
            : 'Impossible de se connecter au serveur ❌';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur de test de connexion: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      User? user;
      if (_isLogin) {
        // Connexion - utiliser le numéro complet
        user = await UserService.login(
          _completePhoneNumber ?? _phoneController.completePhoneNumber,
          _passwordController.text,
          widget.userType,
          ref,
        );
        if (user == null) {
          setState(() {
            _errorMessage = 'Numéro de téléphone ou mot de passe incorrect. Vérifiez vos identifiants.';
          });
          return;
        }
      } else {
        // Inscription - utiliser le numéro complet
        final result = await UserService.register(
          phone: _completePhoneNumber ?? _phoneController.completePhoneNumber,
          password: _passwordController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          userType: widget.userType,
        );
        
        if (result is User) {
          // Inscription réussie, rediriger vers la page de connexion
          setState(() {
            _errorMessage = null;
          });
          
          // Afficher un message de succès et basculer vers le mode connexion
          if (mounted) {
            CustomSnackBar.showSuccess(
              context: context,
              message: 'Compte créé avec succès ! Vous pouvez maintenant vous connecter.',
            );
            
            // Basculer vers le mode connexion après un petit délai
            await Future.delayed(Duration(milliseconds: 500));
            setState(() {
              _isLogin = true;
              _firstNameController.clear();
              _lastNameController.clear();
            });
          }
          return;
        } else if (result is String) {
          setState(() {
            _errorMessage = ErrorUtils.parseBackendError(result);
          });
          return;
        } else {
          setState(() {
            _errorMessage = 'Erreur lors de l\'inscription. Veuillez réessayer.';
          });
          return;
        }
      }
      
      // Vérification que l'utilisateur existe bien côté backend
      final userCheck = await UserService.getCurrentUser(ref);
      if (userCheck == null) {
        setState(() {
          _errorMessage = "Impossible de récupérer votre profil. Veuillez réessayer.";
        });
        return;
      }
      
      // Petit délai pour s'assurer que les providers sont synchronisés
      await Future.delayed(const Duration(milliseconds: 200));
      
      _navigateToMainScreen(userCheck);
    } on Exception catch (e) {
      setState(() {
        _errorMessage = ErrorUtils.parseBackendError(e.toString());
      });
    } catch (e) {
      setState(() {
        _errorMessage = ErrorUtils.parseBackendError(e);
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToMainScreen(User user) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => user.type == UserType.student
            ? const MainStudentScreen()
            : const DriverMainPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0), // Moins de padding en haut
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userType == 'driver' ? 'Connexion' : (_isLogin ? 'Connexion' : 'Inscription'),
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.userType == 'student' ? 'Espace étudiant' : 'Espace chauffeur',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 32),
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 20), // Padding en bas
                    child: Column(
                      children: [
                        const SizedBox(height: 16), // Espace en haut pour éviter que les champs soient cachés
                        if (!_isLogin && widget.userType == 'student') ...[
                          TextFormField(
                            controller: _lastNameController,
                            inputFormatters: [NameInputFormatter()],
                            decoration: InputDecoration(
                              labelText: 'Nom',
                              hintText: 'Ex: Dupont',
                              hintStyle: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                            validator: (value) => Validators.validateName(value, 'nom'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _firstNameController,
                            inputFormatters: [NameInputFormatter()],
                            decoration: InputDecoration(
                              labelText: 'Prénom',
                              hintText: 'Ex: Jean-Paul',
                              hintStyle: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                            validator: (value) => Validators.validateName(value, 'prénom'),
                          ),
                          const SizedBox(height: 16),
                        ],
                        TogoPhoneField(
                          controller: _phoneController,
                          onChanged: (completeNumber) {
                            _completePhoneNumber = completeNumber;
                          },
                          validator: (completeNumber) {
                            if (completeNumber == null || completeNumber.isEmpty) {
                              return 'Veuillez entrer votre numéro de téléphone';
                            }
                            
                            // Validation supplémentaire si nécessaire
                            if (!completeNumber.startsWith('+228')) {
                              return 'Numéro invalide';
                            }
                            
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Champ mot de passe avec indicateur de sécurité
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              onChanged: (value) {
                                if (!_isLogin) {
                                  setState(() {}); // Pour mettre à jour l'indicateur de sécurité
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Mot de passe',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                              validator: (value) => Validators.validatePassword(value, isLogin: _isLogin),
                            ),
                            // Indicateur de sécurité du mot de passe (seulement lors de l'inscription)
                            if (!_isLogin && _passwordController.text.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    'Sécurité: ',
                                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _getPasswordStrengthColor(_getPasswordStrength(_passwordController.text)).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getPasswordStrengthColor(_getPasswordStrength(_passwordController.text)).withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      _getPasswordStrength(_passwordController.text),
                                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                        color: _getPasswordStrengthColor(_getPasswordStrength(_passwordController.text)),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        // Champ confirmation mot de passe (seulement lors de l'inscription)
                        if (!_isLogin && widget.userType == 'student') ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            decoration: InputDecoration(
                              labelText: 'Confirmer le mot de passe',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword = !_obscureConfirmPassword;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (!_isLogin) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez confirmer votre mot de passe';
                                }
                                if (value != _passwordController.text) {
                                  return 'Les mots de passe ne correspondent pas';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleAuth,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Theme.of(context).colorScheme.onPrimary,
                                    ),
                                  )
                                : Text(
                                    _isLogin ? 'Se connecter' : 'S\'inscrire',
                                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 32), // Plus d'espace après le bouton
                        // Bouton de test de connectivité (mode debug)
                        if (widget.userType == 'student') // Afficher seulement pour les étudiants en debug
                          TextButton.icon(
                            onPressed: _isLoading ? null : _testConnection,
                            icon: const Icon(Icons.network_check, size: 16),
                            label: const Text('Tester la connexion'),
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        // Afficher le bouton de bascule seulement pour les étudiants
                        if (widget.userType == 'student')
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isLogin = !_isLogin;
                                _errorMessage = null;
                                // Vider les champs lors du basculement
                                _firstNameController.clear();
                                _lastNameController.clear();
                                _confirmPasswordController.clear();
                              });
                            },
                            child: RichText(
                              text: TextSpan(
                                style: Theme.of(context).textTheme.bodyMedium,
                                children: [
                                  TextSpan(
                                    text: _isLogin ? 'Pas de compte ? ' : 'Déjà un compte ? ',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  TextSpan(
                                    text: _isLogin ? 'S\'inscrire' : 'Se connecter',
                                    style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
