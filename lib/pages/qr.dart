import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qr_scanner_overlay/qr_scanner_overlay.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class Qr extends StatefulWidget {
  const Qr({super.key});
  @override
  State<Qr> createState() => _QrState();
}

class _QrState extends State<Qr> {
  File? _selectedImage;
  bool _isPressed = false;
  bool isFlashOn = false;
  bool isFrontCamera = false;
  bool isScanCompleted = false;
  String? lastScannedCode; // Added to store the last scanned code
  MobileScannerController Cameracontroller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    returnImage: true,
  );
  final ScreenshotController _screenshotController = ScreenshotController();

  void closeScreen() {
    isScanCompleted = false;
  }

  Future<void> _shareQRCode() async {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = '${directory.path}/qr_code.png';
    final capture = await _screenshotController.capture();
    if (capture == null) return;

    File imageFile = File(imagePath);
    await imageFile.writeAsBytes(capture);

    // Modified share functionality to include both image and text
    await Share.shareXFiles(
      [XFile(imagePath)],
      text: "${lastScannedCode ?? 'No content'}\n\n QR by JustScan",
    );
  }

  void _showScannedResult(String code) {
    lastScannedCode = code; // Store the scanned code
    showModalBottomSheet(
      scrollControlDisabledMaxHeightRatio: MediaQuery.of(context).size.height,
      context: context,
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      builder: (context) {
        return Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: Column(
            children: [
              Container(
                alignment: Alignment.bottomCenter,
                width: MediaQuery.of(context).size.width,
                height: 100,
                decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 195, 195, 195),
                    borderRadius: BorderRadius.circular(30)),
                child: Text(
                  "Scanned QR & Link",
                  style: TextStyle(
                      color: const Color.fromARGB(255, 0, 0, 0),
                      fontSize: 25,
                      fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 20),
              Container(
                child: Column(
                  children: [
                    Screenshot(
                      controller: _screenshotController,
                      child: Container(
                        color: Colors.white,
                        padding: EdgeInsets.all(8),
                        child: QrImageView(
                          data: code,
                          version: QrVersions.auto,
                          size: 200,
                          errorCorrectionLevel: QrErrorCorrectLevel.H,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      code,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: const Color.fromARGB(221, 26, 89, 250),
                          fontSize: 20),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: code));
                        },
                        icon: Icon(Icons.copy_all, color: Colors.white),
                        label: Text("Copy",
                            style:
                                TextStyle(color: Colors.white, fontSize: 20)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ))),
                    SizedBox(height: 5),
                    ElevatedButton.icon(
                        onPressed: _shareQRCode,
                        icon: Icon(Icons.share, color: Colors.white),
                        label: Text("Share",
                            style:
                                TextStyle(color: Colors.white, fontSize: 20)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ))),
                    SizedBox(height: 5),
                    ElevatedButton.icon(
                        onPressed: () {
                          launchUrl(Uri.parse(code));
                        },
                        icon: Icon(Icons.link, color: Colors.white),
                        label: Text("Open Link",
                            style:
                                TextStyle(color: Colors.white, fontSize: 20)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() => closeScreen());
  }

  Future _pickImagefromGallery() async {
    final returnfile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (returnfile == null) return;

    setState(() {
      _selectedImage = File(returnfile.path);
    });

    final barcodeCapture = await Cameracontroller.analyzeImage(returnfile.path);
    if (barcodeCapture != null && barcodeCapture.barcodes.isNotEmpty) {
      String code = barcodeCapture.barcodes.first.rawValue ?? "---";
      _showScannedResult(code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No QR code found in the selected image')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text(
          'Scanner',
          style: TextStyle(
              fontSize: 25,
              color: const Color.fromARGB(255, 0, 0, 0),
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isFlashOn = !isFlashOn;
              });
              Cameracontroller.toggleTorch();
            },
            icon: Icon(
              Icons.flash_on,
              color: isFlashOn ? Colors.white : Colors.black,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                isFrontCamera = !isFrontCamera;
              });
              Cameracontroller.switchCamera();
            },
            icon: Icon(
              Icons.flip_camera_android,
              color: isFrontCamera ? Colors.white : Colors.black,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _isPressed = true;
              });
              _pickImagefromGallery();
            },
            icon: Icon(
              Icons.add_photo_alternate_rounded,
              color: Colors.black,
            ),
          )
        ],
      ),
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      body: Padding(
        padding: const EdgeInsets.all(0),
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Stack(
                children: [
                  MobileScanner(
                    controller: Cameracontroller,
                    onDetect: (barcodeCapture) {
                      if (!isScanCompleted) {
                        isScanCompleted = true;
                        String code =
                            barcodeCapture.barcodes.first.rawValue ?? "---";
                        _showScannedResult(code);
                      }
                    },
                  ),
                  QRScannerOverlay(
                    overlayColor: Colors.red,
                    borderColor: const Color.fromARGB(255, 0, 0, 0),
                    borderRadius: 30,
                    borderStrokeWidth: 10,
                    scanAreaWidth: 300,
                    scanAreaHeight: 300,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: MediaQuery.of(context).size.width,
                color: Colors.red,
                child: Column(
                  children: [
                    Text(
                      "Scan Any Qr",
                      style: TextStyle(fontSize: 30, color: Colors.black),
                    ),
                    SizedBox(height: 90),
                    Text(
                      "Created By",
                      style: TextStyle(fontSize: 15, color: Colors.black),
                    ),
                    Text(
                      "Adarsh Sharma",
                      style: TextStyle(fontSize: 15, color: Colors.black),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
