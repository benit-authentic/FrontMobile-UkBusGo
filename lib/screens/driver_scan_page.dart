import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/validation_service.dart';

class DriverScanPage extends StatefulWidget {
  const DriverScanPage({super.key});

  @override
  State<DriverScanPage> createState() => _DriverScanPageState();
}

class _DriverScanPageState extends State<DriverScanPage> {
  final _qrController = TextEditingController();
  MobileScannerController? scannerController;
  bool _isProcessing = false;
  String? _scanResult;
  ScanResultStatus? _resultStatus;
  bool _useCamera = true;

  @override
  void initState() {
    super.initState();
    ValidationService.init();
    if (_useCamera) {
      scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    scannerController?.dispose();
    _qrController.dispose();
    super.dispose();
  }

  Future<void> _processQRCode(String qrCode) async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
      _scanResult = null;
      _resultStatus = null;
    });

    try {
      // Pause the camera if using camera mode
      if (_useCamera && scannerController != null) {
        await scannerController!.stop();
      }
      
      final result = await ValidationService.validateTicket(qrCode);
      
      setState(() {
        _scanResult = result['message'];
        if (result['success'] == true && result['isValid'] == true) {
          _resultStatus = ScanResultStatus.valid;
        } else if (result['message'].toString().toLowerCase().contains('ticket')) {
          _resultStatus = ScanResultStatus.insufficientTickets;
        } else if (result['message'].toString().toLowerCase().contains('solde')) {
          _resultStatus = ScanResultStatus.insufficientBalance;
        } else {
          _resultStatus = ScanResultStatus.invalid;
        }
      });

      // Show snackbar for result
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['success'] == true ? '✅ ${result['message']}' : '❌ ${result['message']}'
            ),
            backgroundColor: result['success'] == true ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // Auto return on success after 2 seconds
      if (result['success'] == true) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      setState(() {
        _scanResult = 'Erreur de scan: $e';
        _resultStatus = ScanResultStatus.error;
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _scanResult = null;
      _resultStatus = null;
    });
    if (_useCamera && scannerController != null) {
      await scannerController!.start();
    }
  }

  Future<void> _validateManualInput() async {
    if (_qrController.text.trim().isEmpty) return;
    await _processQRCode(_qrController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          // Instructions avec bouton de basculement
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _useCamera 
                        ? 'Placez le QR code de l\'étudiant au centre du cadre'
                        : 'Collez le contenu du QR code dans le champ ci-dessous',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _useCamera ? Icons.keyboard : Icons.camera_alt,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    setState(() {
                      _useCamera = !_useCamera;
                      _scanResult = null;
                      _resultStatus = null;
                    });
                    // Reinitialize scanner controller when switching to camera mode
                    if (_useCamera && scannerController == null) {
                      scannerController = MobileScannerController();
                    } else if (!_useCamera) {
                      scannerController?.dispose();
                      scannerController = null;
                    }
                  },
                  tooltip: _useCamera ? 'Saisie manuelle' : 'Utiliser la caméra',
                ),
              ],
            ),
          ),
          
          // QR Scanner or Manual Input
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              child: _useCamera 
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: MobileScanner(
                        controller: scannerController,
                        onDetect: (BarcodeCapture capture) {
                          if (_isProcessing) return;
                          final String? code = capture.barcodes.firstOrNull?.rawValue;
                          if (code != null) {
                            _processQRCode(code);
                          }
                        },
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_2,
                            size: 80,
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _qrController,
                            decoration: InputDecoration(
                              labelText: 'Contenu QR Code',
                              hintText: '{"id":"...","balance":...,"ts":...}',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Icons.qr_code),
                            ),
                            maxLines: 4,
                            enabled: !_isProcessing,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : _validateManualInput,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isProcessing
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Valider le ticket',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          
          // Result section
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  if (_isProcessing && _useCamera)
                    Column(
                      children: [
                        CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Validation en cours...',
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    )
                  else if (_scanResult != null)
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _getResultColor().withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getResultColor().withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getResultIcon(),
                                    color: _getResultColor(),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _scanResult!,
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                        color: _getResultColor(),
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                              if (_resultStatus == ScanResultStatus.valid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Retour automatique dans 2 secondes...',
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: _getResultColor().withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_resultStatus != ScanResultStatus.valid) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _scanAgain,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _useCamera ? 'Scanner à nouveau' : 'Réessayer',
                                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  else
                    Column(
                      children: [
                        Icon(
                          Icons.qr_code_scanner,
                          size: 40,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _useCamera 
                              ? 'Scannez le QR code d\'un étudiant'
                              : 'Saisissez le contenu du QR code',
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getResultColor() {
    switch (_resultStatus) {
      case ScanResultStatus.valid:
        return Colors.green;
      case ScanResultStatus.invalid:
        return Colors.red;
      case ScanResultStatus.insufficientBalance:
        return Colors.orange;
      case ScanResultStatus.insufficientTickets:
        return Colors.red;
      case ScanResultStatus.error:
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _getResultIcon() {
    switch (_resultStatus) {
      case ScanResultStatus.valid:
        return Icons.check_circle;
      case ScanResultStatus.invalid:
        return Icons.cancel;
      case ScanResultStatus.insufficientBalance:
        return Icons.account_balance_wallet;
      case ScanResultStatus.insufficientTickets:
        return Icons.confirmation_number_outlined;
      case ScanResultStatus.error:
        return Icons.error;
      default:
        return Icons.qr_code_scanner;
    }
  }
}

enum ScanResultStatus {
  valid,
  invalid,
  insufficientBalance,
  insufficientTickets,
  error,
}
