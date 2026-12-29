import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'parts.dart';

/// The camera, until it reads a code. Closes with the code's text.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  late final MobileScannerController _camera;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // On the web, the decoder is served with the app and works in every
    // browser. A phone uses its own.
    MobileScannerPlatform.instance
      ..setWebBarcodeReader(WebBarcodeReader.zxingWasm)
      ..setBarcodeLibraryScriptUrl(
        Uri.base.resolve('zxing/reader.js').toString(),
      );
    _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _read(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (_done || code == null || code.isEmpty) return;
    _done = true;
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.scanQr,
      maxWidth: 520,
      children: [
        Text(texts.scanHelp, textAlign: TextAlign.center),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              controller: _camera,
              onDetect: _read,
              errorBuilder: (_, _) => ColoredBox(
                color: BomboColors.bomboPale,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      texts.cameraFailed,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
