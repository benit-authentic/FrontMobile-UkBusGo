import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../providers/user_session_provider.dart';
import '../services/transaction_service.dart';

class StudentBuyTicketsPage extends ConsumerStatefulWidget {
  const StudentBuyTicketsPage({super.key});

  @override
  ConsumerState<StudentBuyTicketsPage> createState() =>
      _StudentBuyTicketsPageState();
}

class _StudentBuyTicketsPageState extends ConsumerState<StudentBuyTicketsPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');

  bool _isLoading = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(_updateQuantity);
  }

  @override
  void dispose() {
    _quantityController.removeListener(_updateQuantity);
    _quantityController.dispose();
    super.dispose();
  }

  void _updateQuantity() {
    final quantity = int.tryParse(_quantityController.text);
    if (quantity != null && quantity > 0) {
      setState(() {
        _quantity = quantity;
      });
    } else if (_quantityController.text.isEmpty) {
      setState(() {
        _quantity = 0;
      });
    }
  }

  Future<void> _handlePurchase(User user) async {
    if (!_formKey.currentState!.validate()) return;

    // Fenêtre de confirmation avant paiement
    final confirmed = await _showConfirmationDialog();
    if (!confirmed) return;

    // Fermer le clavier immédiatement après la confirmation
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await TransactionService.buyTickets(
        _quantity,
      );

      // Refresh user data after purchase
      ref.invalidate(currentUserProvider);
      ref.invalidate(userBalanceProvider);
      ref.invalidate(userTicketsProvider);

      if (result != null) {
        // Réinitialiser le formulaire après un achat réussi
        _resetForm();
        
        // Forcer la mise à jour de l'UI
        await Future.delayed(const Duration(milliseconds: 100));
        
        // Après achat, on veut afficher un résumé (tickets et solde)
        ref.invalidate(userTicketsProvider);
        final tickets = await ref.read(userTicketsProvider.future);
        final balanceValue = await ref.read(userBalanceProvider.future);
        if (!mounted) return;
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            title: Text(
              'Achat réussi !',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Vos tickets ont été achetés avec succès.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.confirmation_number, color: Colors.green),
                    const SizedBox(width: 8),
                    Text('Tickets actuels : ', style: Theme.of(context).textTheme.bodyMedium),
                    Text('$tickets', style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.account_balance_wallet, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Solde restant : ', style: Theme.of(context).textTheme.bodyMedium),
                    Text('${balanceValue.toStringAsFixed(0)} F', style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  // Retirer le focus et fermer le clavier
                  FocusScope.of(context).unfocus();
                  // Double vérification de la réinitialisation après fermeture du dialog
                  Future.delayed(const Duration(milliseconds: 200), () {
                    if (mounted) {
                      _resetForm();
                      // S'assurer que le clavier est vraiment fermé
                      FocusScope.of(context).unfocus();
                    }
                  });
                },
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        _showErrorDialog('Solde insuffisant pour cet achat');
      }
    } catch (e) {
      _showErrorDialog('Une erreur est survenue: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _showConfirmationDialog() async {
    final double total = _quantity * TransactionService.ticketPrice;
    
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: Icon(
          Icons.help_outline,
          color: Theme.of(context).colorScheme.primary,
          size: 48,
        ),
        title: Text(
          'Confirmation de paiement',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Voulez-vous vraiment payer $_quantity ticket${_quantity > 1 ? 's' : ''} ?',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Montant total :',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${total.toStringAsFixed(0)} F CFA',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: Theme.of(context).colorScheme.outline,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: Text(
              'Confirmer',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  void _resetForm() {
    if (mounted) {
      // Retirer le focus du champ actuel pour fermer le clavier
      FocusScope.of(context).unfocus();
      
      setState(() {
        _quantityController.text = '1';
        _quantity = 1;
      });
      
      // Force la reconstruction du widget pour s'assurer que les changements sont visibles
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // S'assurer une dernière fois que le focus est retiré
          FocusScope.of(context).unfocus();
          setState(() {});
        }
      });
    }
  }


  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: Icon(
          Icons.error,
          color: Theme.of(context).colorScheme.error,
          size: 64,
        ),
        title: Text(
          'Erreur',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentData = ref.watch(currentUserProvider);
    final balance = ref.watch(userBalanceProvider);
    final double total = _quantity * TransactionService.ticketPrice;

    return studentData.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Erreur: $err')),
      data: (user) {
        if (user == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                "Utilisateur non trouvé. Veuillez vous reconnecter.",
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildBalanceCard(context, balance),
                  const SizedBox(height: 24),
                  _buildTicketPriceCard(context),
                  const SizedBox(height: 32),
                  _buildQuantityInput(context),
                  const SizedBox(height: 24),
                  _buildTotalSection(context, total),
                  const SizedBox(height: 32),
                  _buildPurchaseButton(context, user, total),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBalanceCard(
      BuildContext context, AsyncValue<double> balance) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.account_balance_wallet,
              color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solde actuel',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                balance.when(
                  data: (value) => Text(
                    '${value.toStringAsFixed(0)} F CFA',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  loading: () => const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (e, s) => const Text('Erreur',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketPriceCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.confirmation_number,
              color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '1 Ticket = ${TransactionService.ticketPrice.toStringAsFixed(0)} F CFA',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityInput(BuildContext context) {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: 'Quantité de tickets',
        prefixIcon:
            Icon(Icons.shopping_cart, color: Theme.of(context).colorScheme.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer une quantité';
        }
        final quantity = int.tryParse(value);
        if (quantity == null || quantity < 1) {
          return 'La quantité doit être au moins 1';
        }
        return null;
      },
    );
  }

  Widget _buildTotalSection(BuildContext context, double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total à payer',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${total.toStringAsFixed(0)} F CFA',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseButton(BuildContext context, User user, double total) {
    final currentBalance = ref.watch(userBalanceProvider).asData?.value ?? 0;
    final canAfford = total <= currentBalance && total > 0;
    final isDisabled = _isLoading || !canAfford;

    return Column(
      children: [
        // Message d'information si le bouton est désactivé
        if (isDisabled && !_isLoading && total > currentBalance) ...[
          Container(
            width: double.infinity,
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
                  Icons.warning_amber,
                  color: Theme.of(context).colorScheme.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Solde insuffisant. Il vous manque ${(total - currentBalance).toStringAsFixed(0)} F CFA.',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        ElevatedButton.icon(
          onPressed: isDisabled ? null : () => _handlePurchase(user),
          icon: _isLoading
              ? const SizedBox(
                  width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.payment),
          label: Text(_isLoading ? 'Traitement...' : 'Procéder au paiement'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            disabledBackgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
            disabledForegroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
          ),
        ),
      ],
    );
  }
}
