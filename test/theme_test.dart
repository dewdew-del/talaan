import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:talaan/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('ground and brand colors match the spec', () {
    expect(talaanTheme().scaffoldBackgroundColor, const Color(0xFFF8F9FC));
    expect(TalaanColors.blue, const Color(0xFF2952CC));
    expect(TalaanColors.primary, const Color(0xFF111827));
  });
}
