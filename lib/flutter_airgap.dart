import 'dart:typed_data';

import 'flutter_airgap_platform_interface.dart';

class FlutterAirgap {
  Future<Uint8List?> scan() {
    return FlutterAirgapPlatform.instance.scan();
  }

  Future<void> show(Uint8List data, String title) async {
    return FlutterAirgapPlatform.instance.show(data, title);
  }
}
