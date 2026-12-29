import 'package:flutter/services.dart';

/// What the phone says about itself, for the result. Nothing in it tells who the person is.
class Phone {
  const Phone({this.name = 'unknown phone', this.system = '', this.memory, this.heat});
  final String name, system;

  /// Memory that the app holds now, in megabytes.
  final int? memory;

  /// How hot the phone says it is: 0 is cool, 3 and more is severe.
  final int? heat;

  static const _channel = MethodChannel('emd/phone');

  static Future<Phone> ask() async {
    try {
      final all = await _channel.invokeMapMethod<String, Object?>('about') ?? const {};
      return Phone(
        name: all['name'] as String? ?? 'unknown phone',
        system: all['system'] as String? ?? '',
        memory: all['memory'] as int?,
        heat: all['heat'] as int?,
      );
    } on MissingPluginException {
      return const Phone(name: 'browser');
    } on PlatformException {
      return const Phone();
    }
  }
}
