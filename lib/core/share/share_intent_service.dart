import 'dart:async';

import 'package:flutter/services.dart';

/// Unified bridge for explicit OS share intents (`ACTION_SEND` on Android,
/// future Share Extension + App Group on iOS).
class ShareIntentService {
  new({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'com.familyshield.app/share';
  final MethodChannel _channel;
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get sharedTextStream => _controller.stream;

  void startListening() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText') {
        final raw = call.arguments;
        if (raw is String) {
          final cleaned = raw.trim();
          if (cleaned.isNotEmpty) {
            _controller.add(cleaned);
          }
        }
      }
    });
  }

  Future<String?> consumeInitialSharedText() async {
    try {
      final raw = await _channel.invokeMethod<String>('getInitialSharedText');
      final cleaned = raw?.trim();
      if (cleaned == null || cleaned.isEmpty) return null;
      return cleaned;
    } on MissingPluginException {
      // Safe fallback in unit tests or platforms without the native bridge yet.
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _controller.close();
  }
}
