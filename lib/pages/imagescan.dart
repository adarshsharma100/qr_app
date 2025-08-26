import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class QRScanIconButton extends StatefulWidget {
  // Callback function to handle scan results
  final Function(String) onScanResult;
  
  // Customization options
  final IconData icon;
  final double iconSize;
  final Color iconColor;
  final String tooltip;

  const QRScanIconButton({
    Key? key,
    required this.onScanResult,
    this.icon = Icons.qr_code_scanner,
    this.iconSize = 24.0,
    this.iconColor = Colors.blue,
    this.tooltip = 'Scan QR Code',
  }) : super(key: key);

  @override
  State<QRScanIconButton> createState() => _QRScanIconButtonState();
}

class _QRScanIconButtonState extends State<QRScanIconButton> {
  final ImagePicker _picker = ImagePicker();
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  bool _isLoading = false;

  @override
  void dispose() {
    _barcodeScanner.close();
    super.dispose();
  }

  Future<void> _scanQRFromGallery() async {
    if (_isLoading) return;
    
    try {
      setState(() {
        _isLoading = true;
      });

      // Open image picker
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Process the image for QR code scanning
      final inputImage = InputImage.fromFilePath(image.path);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

      if (barcodes.isEmpty) {
        widget.onScanResult("No QR code found in the image");
      } else {
        final result = barcodes.first.displayValue ?? "Unable to read QR content";
        widget.onScanResult(result);
      }
    } catch (e) {
      widget.onScanResult("Error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: _isLoading 
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              widget.icon,
              size: widget.iconSize,
              color: widget.iconColor,
            ),
      tooltip: widget.tooltip,
      onPressed: _scanQRFromGallery,
    );
  }
}