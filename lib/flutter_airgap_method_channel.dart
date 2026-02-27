import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_airgap_platform_interface.dart';

/// An implementation of [FlutterAirgapPlatform] that uses method channels.
class MethodChannelFlutterAirgap extends FlutterAirgapPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('app.rkz.flutter_airgap');

  @override
  Future<void> show(Uint8List data, String title) async {
    final parameters = {"title": title, "data": base64Encode(data)};
    await methodChannel.invokeMethod("show", parameters);
  }

  @override
  Future<Uint8List?> scan() {
    return methodChannel.invokeMethod<Uint8List>("scan");
  }
}
