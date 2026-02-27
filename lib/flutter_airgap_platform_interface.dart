import 'dart:typed_data';

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_airgap_method_channel.dart';

abstract class FlutterAirgapPlatform extends PlatformInterface {
  /// Constructs a FlutterAirgapPlatform.
  FlutterAirgapPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterAirgapPlatform _instance = MethodChannelFlutterAirgap();

  /// The default instance of [FlutterAirgapPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterAirgap].
  static FlutterAirgapPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterAirgapPlatform] when
  /// they register themselves.
  static set instance(FlutterAirgapPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<void> show(Uint8List data, String title) {
    throw UnimplementedError('show() has not been implemented.');
  }

  Future<Uint8List?> scan() {
    throw UnimplementedError('scan() has not been implemented.');
  }
}
