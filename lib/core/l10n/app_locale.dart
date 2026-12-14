import 'dart:ui';

/// Supported display languages for Pipe Bloom.
enum AppLocale {
  /// English (`en`).
  en('en', 'English'),

  /// Indonesian (`id`).
  id('id', 'Bahasa Indonesia');

  /// Creates an [AppLocale] with ISO [code] and [nativeName].
  const AppLocale(this.code, this.nativeName);

  /// Two-letter language code.
  final String code;

  /// Human-readable name shown in the language picker.
  final String nativeName;

  /// Converts to a Flutter [Locale].
  Locale toFlutterLocale() => Locale(code);
}
