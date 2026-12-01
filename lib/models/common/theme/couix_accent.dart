import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:material_ui/material_ui.dart';

enum CouixAccent implements EnumWithLabel {
  monochrome('极简黑白'),
  colorOsBlue('ColorOS 蓝'),
  biliPink('哔哩粉'),
  aquamorphic('水生青'),
  ;

  @override
  final String label;
  const CouixAccent(this.label);

  static CouixAccent fromIndex(int index) =>
      index >= 0 && index < values.length ? values[index] : monochrome;

  Color primary(bool dark) => switch (this) {
    monochrome => dark ? const Color(0xFFF5F5F7) : const Color(0xFF16181D),
    colorOsBlue => dark ? const Color(0xFF5C9DFF) : const Color(0xFF0A66FF),
    biliPink => dark ? const Color(0xFFFF85A8) : const Color(0xFFFB7299),
    aquamorphic => dark ? const Color(0xFF42CBB8) : const Color(0xFF0D9488),
  };

  Color onPrimary(bool dark) => switch (this) {
    monochrome => dark ? const Color(0xFF1A1A1E) : Colors.white,
    colorOsBlue => Colors.white,
    biliPink => Colors.white,
    aquamorphic => Colors.white,
  };

  Color primaryContainer(bool dark) => switch (this) {
    monochrome => dark ? const Color(0xFF2B2C32) : const Color(0xFFE8EAF0),
    colorOsBlue => dark ? const Color(0xFF142A4F) : const Color(0xFFE3EEFF),
    biliPink => dark ? const Color(0xFF471B2A) : const Color(0xFFFFE6EE),
    aquamorphic => dark ? const Color(0xFF113532) : const Color(0xFFDDF5F1),
  };

  Color onPrimaryContainer(bool dark) => switch (this) {
    monochrome => dark ? const Color(0xFFF5F5F7) : const Color(0xFF16181D),
    colorOsBlue => dark ? const Color(0xFFB8D4FF) : const Color(0xFF003B99),
    biliPink => dark ? const Color(0xFFFFC2D4) : const Color(0xFF991B45),
    aquamorphic => dark ? const Color(0xFFA7EDE2) : const Color(0xFF065F56),
  };
}
