import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/validation_service.dart';

class DriverScanPage extends StatefulWidget {
  const DriverScanPage({super.key});

  @override
  State<DriverScanPage> createState() => _DriverScanPageState();
}


class _DriverScanPageState extends State<DriverScanPage> with WidgetsBindingObserver {
  MobileScannerController? scannerController;
  bool _isProcessing = false;
  String? _scanResult;
  ScanResultStatus? _resultStatus;
  bool _cameraInitializationFailed = false;
  int _initializationRetries = 0;
  static const int _maxRetries = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ValidationService.init();
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scannerController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    if (_initializationRetries >= _maxRetries) {
      if (mounted) {
        setState(() {
          _cameraInitializationFailed = true;
        });
      }
      return;
    }

    try {
      _initializationRetries++;
      scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
      );
      await scannerController!.start();
      
      // Mettre à jour l'UI une fois la caméra initialisée
      if (mounted) {
        setState(() {
          _cameraInitializationFailed = false;
          _initializationRetries = 0;
        });
      }
    } catch (e) {
      print('Erreur initialisation caméra (tentative $_initializationRetries/$_maxRetries): $e');
      // Réessayer après un délai
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) {
        _initializeCamera();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (scannerController == null) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      scannerController!.stop();
    } else if (state == AppLifecycleState.resumed) {
      scannerController!.start();
    }
  }

  Future<void> _processQRCode(String qrCode) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _scanResult = null;
      _resultStatus = null;
    });
    try {
      // Pause the camera during processing
      if (scannerController != null) {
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
      } else {
        // Redémarrer la caméra après un échec
        if (scannerController != null) {
          await scannerController!.start();
        }
      }
    } catch (e) {
      setState(() {
        _scanResult = 'Erreur de scan: $e';
        _resultStatus = ScanResultStatus.error;
      });
      if (scannerController != null) {
        await scannerController!.start();
      }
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
    if (scannerController == null) {
      await _initializeCamera();
    } else {
      await scannerController!.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          // Instructions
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
                    'Placez le QR code de l\'étudiant au centre du cadre',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // QR Scanner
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: scannerController != null && !_cameraInitializationFailed
                    ? MobileScanner(
                        controller: scannerController,
                        onDetect: (BarcodeCapture capture) {
                          if (_isProcessing) return;
                          final String? code = capture.barcodes.firstOrNull?.rawValue;
                          if (code != null) {
                            _processQRCode(code);
                          }
                        },
                      )
                    : Container(
                        color: Colors.black,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_cameraInitializationFailed) ...[
                                Icon(
                                  Icons.camera_alt_outlined,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  size: 48,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Impossible d\'accéder à la caméra',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Vérifiez les permissions',
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _cameraInitializationFailed = false;
                                      _initializationRetries = 0;
                                    });
                                    _initializeCamera();
                                  },
                                  child: const Text('Réessayer'),
                                ),
                              ] else ...[
                                const CircularProgressIndicator(color: Colors.white),
                                const SizedBox(height: 16),
                                Text(
                                  'Initialisation de la caméra...',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tentative $_initializationRetries/$_maxRetries',
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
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
                  if (_isProcessing)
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
                                'Scanner à nouveau',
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
                          'Scannez le QR code d\'un étudiant',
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
