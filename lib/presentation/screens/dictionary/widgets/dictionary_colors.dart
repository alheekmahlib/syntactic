import 'package:material_ui/material_ui.dart';

/// Colors of the dictionary tab, taken from the app theme so it follows
/// light/dark: cream page, tan label/chips, brown text, soft container.
extension DictionaryColors on BuildContext {
  ColorScheme get _scheme => Theme.of(this).colorScheme;

  Color get dictPage => _scheme.secondary;
  Color get dictBox => _scheme.primaryContainer;
  Color get dictTan => _scheme.surface;
  Color get dictBrown => _scheme.primary;
  Color get dictChip => _scheme.surface.withValues(alpha: 0.28);
  Color get dictText => _scheme.inversePrimary;

  /// Color of text inside brackets ( ) [ ] { } « » in dictionary entries.
  /// Fixed (not from the theme) so it stays distinctive on the cream page.
  /// Change this one line to recolor all bracketed text.
  Color get dictBracket => const Color(0xFF9E5B2E);
}
