import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class GQr extends StatefulWidget {
  const GQr({super.key});
  @override
  State<GQr> createState() => _GQrState();
}

class _GQrState extends State<GQr> {
  final TextEditingController _textController = TextEditingController();
  final ScreenshotController _screenshotController = ScreenshotController();
  String qrData = '';
  String selectedType = 'text';
  final Map<String, TextEditingController> _controller = {
    'name': TextEditingController(),
    'phone': TextEditingController(),
    'email': TextEditingController(),
    'url': TextEditingController(),
  };
  String _genarteQRData() {
    switch (selectedType) {
      case 'contact':
        return '''BEGIN:VCARD
    VERSION: 3.0
    FN:${_controller['name']?.text}
    TEL:${_controller['phone']?.text}
    EMAIL:${_controller['email']?.text}
    END:VCARD''';

      case 'url':
        String url = _controller['url']?.text ?? '';
        if (!url.startsWith('http://') && !url.startsWith('https://')) {
          url = 'https://$url';
        }
        return url;

      default:
        return _textController.text;
    }
  }

  Future<void> _shareQRCode() async {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = '${directory.path}/qr_code.png';
    final capture = await _screenshotController.capture();
    if (capture == null) return null;

    File imageFile = File(imagePath);
    await imageFile.writeAsBytes(capture);
    await Share.shareXFiles([XFile(imagePath)], text: "Genarated Qr");
  }

  _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ), // OutlineInputBorder
        ), // InputDecoration
        onChanged: (_) {
          setState(() {
            qrData = _genarteQRData();
          });
        },
      ),
    );
  }

  Widget _buildInputFields() {
    switch (selectedType) {
      case 'contact':
        return Column(
          children: [
            _buildTextField(_controller['name']!, "Name"),
            _buildTextField(_controller['phone']!, "Phone"),
            _buildTextField(_controller['email']!, "Email"),
          ],
        );

      case 'url':
        return _buildTextField(_controller['url']!, "URL");
      default:
        return TextField(
          controller: _textController,
          decoration: InputDecoration(
            labelText: "Enter Text",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (value) {
            setState(() {
              qrData = value;
            });
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text(
          'Genarate Qr',
          style: TextStyle(
              fontSize: 30,
              color: Color.fromARGB(255, 0, 0, 0),
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Card(
                color: const Color.fromARGB(255, 255, 255, 255),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: EdgeInsets.all(0.8),
                  child: Column(children: [
                    SegmentedButton<String>(
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black,
                        selectedForegroundColor: Colors.white,
                        selectedBackgroundColor: Colors.red.shade400,
                      ),
                      selected: {selectedType},
                      onSelectionChanged: (Set<String> selection) {
                        setState(() {
                          selectedType = selection.first;
                          qrData = '';
                        });
                      },
                      segments: const [
                        ButtonSegment(
                          value: 'text',
                          label: Text("Text"),
                          icon: Icon(Icons.text_fields),
                        ),
                        ButtonSegment(
                          value: 'url',
                          label: Text("Url"),
                          icon: Icon(Icons.text_fields),
                        ),
                        ButtonSegment(
                          value: 'contact',
                          label: Text("Contact"),
                          icon: Icon(Icons.text_fields),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    _buildInputFields(),
                  ]),
                ),
              ),
              SizedBox(
                height: 24,
              ),
              if (qrData.isNotEmpty)
                Column(
                  children: [
                    Card(
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Screenshot(
                              controller: _screenshotController,
                              child: Container(
                                color: Colors.white,
                                padding: EdgeInsets.all(16),
                                child: QrImageView(
                                  data: qrData,
                                  version: QrVersions.auto,
                                  size: 300,
                                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    ElevatedButton.icon(
                        onPressed: _shareQRCode,
                        icon: Icon(
                          Icons.share,
                          color: Colors.white,
                        ),
                        label: Text("Share",
                            style:
                                TextStyle(color: Colors.white, fontSize: 20)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ))),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }
}
