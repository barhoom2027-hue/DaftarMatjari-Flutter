import 'package:flutter_test/flutter_test.dart';
import 'package:daftar_matjari/core/theme/app_theme.dart';

void main() {
  test('brand theme exposes the expected store palette', () {
    expect(AppTheme.emerald.toARGB32(), 0xFF0F5B4C);
    expect(AppTheme.gold.toARGB32(), 0xFFD6A84F);
    expect(AppTheme.light.useMaterial3, isTrue);
  });
}
