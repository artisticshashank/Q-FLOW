// Note: The mobile_scanner package has experimental web support.
// Additional configuration may be required for it to work correctly in a browser.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:q_flow/features/Orga_admin_dashboard/controller/orga_admin_dashboard_controller.dart';
import 'package:q_flow/theme/app_theme.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _handleDetection(BarcodeCapture capture) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final String? qrCodeData = capture.barcodes.first.rawValue;
    if (qrCodeData == null) {
      _showResultDialog(success: false, message: 'Invalid QR Code.');
      return;
    }

    final booking = await ref
        .read(orgaAdminDashboardControllerProvider.notifier)
        .scanAndCheckInBooking(qrCodeData);

    if (booking != null) {
      _showResultDialog(
        success: true,
        message: 'Check-in successful for ${booking.userName}!',
        details:
            '${booking.serviceName} at ${DateFormat('h:mm a').format(booking.slotStartTime)}',
      );
    } else {
      _showResultDialog(
        success: false,
        message: 'Booking not found or already checked in.',
      );
    }
  }

  void _showResultDialog({
    required bool success,
    required String message,
    String? details,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: success ? AppColors.success : AppColors.destructive,
                size: 50,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (details != null) ...[
                const SizedBox(height: 8),
                Text(
                  details,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Go back from scanner screen
                },
                child: const Text('OK'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Customer QR Code')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 600),
          child: MobileScanner(
            controller: _scannerController,
            onDetect: _handleDetection,
          ),
        ),
      ),
    );
  }
}