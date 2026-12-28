import 'package:flutter/material.dart';

/// ZLDesk theme packs: self-contained skins for the desktop home.
///
/// Each pack carries its own brightness, which drives the app ThemeMode
/// while selected, so upstream widgets (dialogs, settings, remote
/// toolbar) stay consistent with the home screen. The `classic` option
/// is not a pack: it returns null here and every widget falls back to
/// the existing ZLDesk look and theme handling.
///
/// All text/background pairs below were contrast-checked at >= 4.5:1.
/// Muted text uses solid colors from the table, never withOpacity.
class ZlPalette {
  final String id;
  final String name;
  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color border;
  final Color ink;
  final Color inkMuted;
  final Color accent;
  final Color onAccent;
  final Color highlight;
  final Color onHighlight;
  final Color mutedOnHighlight;
  final Color? highlightAccent;
  final Color online;
  final Color onlineInk;
  final Color mutedOnline;
  final Color offline;
  final Color offlineInk;
  final Color mutedOffline;
  final double radius;
  final double borderWidth;
  final bool hardShadow;
  final Offset shadowOffset;
  final List<Color>? highlightGradient;

  const ZlPalette({
    required this.id,
    required this.name,
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.border,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.highlight,
    required this.onHighlight,
    required this.mutedOnHighlight,
    this.highlightAccent,
    required this.online,
    required this.onlineInk,
    required this.mutedOnline,
    required this.offline,
    required this.offlineInk,
    required this.mutedOffline,
    required this.radius,
    required this.borderWidth,
    this.hardShadow = false,
    this.shadowOffset = const Offset(4, 4),
    this.highlightGradient,
  });

  /// High-contrast accent for bars/needles drawn on top of [highlight].
  /// Avoids invisible marks when a palette sets [accent] == [highlight]
  /// (e.g. `boarding` and `press`).
  Color get onHighlightAccent =>
      highlightAccent ?? (accent == highlight ? onHighlight : accent);

  List<BoxShadow>? get cardShadow => hardShadow
      ? [BoxShadow(color: border, offset: shadowOffset, blurRadius: 0)]
      : null;
}

const List<ZlPalette> zlPalettes = [
  ZlPalette(
    id: 'radio',
    name: '调频电台',
    brightness: Brightness.light,
    bg: Color(0xFFF7F0DD),
    surface: Color(0xFFFFF8EA),
    border: Color(0xFF4A2E1B),
    ink: Color(0xFF2B1A10),
    inkMuted: Color(0xFF5A4B40),
    accent: Color(0xFFB33A1F),
    onAccent: Color(0xFFFFF8EA),
    highlight: Color(0xFFF2A33C),
    onHighlight: Color(0xFF2B1A10),
    mutedOnHighlight: Color(0xFF57381A),
    online: Color(0xFFF2A33C),
    onlineInk: Color(0xFF2B1A10),
    mutedOnline: Color(0xFF57381A),
    offline: Color(0xFFD8CBB2),
    offlineInk: Color(0xFF2B1A10),
    mutedOffline: Color(0xFF514134),
    radius: 16,
    borderWidth: 2,
    highlightGradient: [Color(0xFFF8C56B), Color(0xFFF2A33C)],
  ),
  ZlPalette(
    id: 'radio_night',
    name: '夜航电台',
    brightness: Brightness.dark,
    bg: Color(0xFF1C130D),
    surface: Color(0xFF2B1E15),
    border: Color(0xFF9A7350),
    ink: Color(0xFFF6ECDD),
    inkMuted: Color(0xFFC9BFB1),
    accent: Color(0xFFE06A38),
    onAccent: Color(0xFF1C130D),
    highlight: Color(0xFFE8963A),
    onHighlight: Color(0xFF23140A),
    mutedOnHighlight: Color(0xFF3B2410),
    online: Color(0xFFE8963A),
    onlineInk: Color(0xFF23140A),
    mutedOnline: Color(0xFF3B2410),
    offline: Color(0xFF5C4733),
    offlineInk: Color(0xFFF6ECDD),
    mutedOffline: Color(0xFFE4D8C9),
    radius: 16,
    borderWidth: 2,
  ),
  ZlPalette(
    id: 'boarding',
    name: '登机出发',
    brightness: Brightness.light,
    bg: Color(0xFFF3EAD8),
    surface: Color(0xFFFFFAF0),
    border: Color(0xFF14213D),
    ink: Color(0xFF14213D),
    inkMuted: Color(0xFF4A5568),
    accent: Color(0xFF14213D),
    onAccent: Color(0xFFFFFAF0),
    highlight: Color(0xFF14213D),
    onHighlight: Color(0xFFF5C518),
    mutedOnHighlight: Color(0xFFD8DEE9),
    highlightAccent: Color(0xFFF5C518),
    online: Color(0xFF14213D),
    onlineInk: Color(0xFFFFFAF0),
    mutedOnline: Color(0xFFC9D2E0),
    offline: Color(0xFFE7DCC3),
    offlineInk: Color(0xFF14213D),
    mutedOffline: Color(0xFF5A5344),
    radius: 10,
    borderWidth: 1.5,
  ),
  ZlPalette(
    id: 'floorplan',
    name: '空间平面图',
    brightness: Brightness.light,
    bg: Color(0xFFF1EAD9),
    surface: Color(0xFFFBF7EC),
    border: Color(0xFF2B2620),
    ink: Color(0xFF2B2620),
    inkMuted: Color(0xFF5C554B),
    accent: Color(0xFF9E3E1D),
    onAccent: Color(0xFFFFF7EA),
    highlight: Color(0xFFE9DCC3),
    onHighlight: Color(0xFF2B2620),
    mutedOnHighlight: Color(0xFF5C554B),
    online: Color(0xFF9E3E1D),
    onlineInk: Color(0xFFFFF7EA),
    mutedOnline: Color(0xFFF3D9CE),
    offline: Color(0xFFDCD2BC),
    offlineInk: Color(0xFF2B2620),
    mutedOffline: Color(0xFF5C554B),
    radius: 6,
    borderWidth: 2,
  ),
  ZlPalette(
    id: 'orbital',
    name: '深空控制台',
    brightness: Brightness.dark,
    bg: Color(0xFF08151D),
    surface: Color(0xFF0E1F29),
    border: Color(0xFF337386),
    ink: Color(0xFFE6F7F5),
    inkMuted: Color(0xFFB6C7C8),
    accent: Color(0xFF5FE0CF),
    onAccent: Color(0xFF04231F),
    highlight: Color(0xFF12303B),
    onHighlight: Color(0xFFE6F7F5),
    mutedOnHighlight: Color(0xFFCDDFDF),
    online: Color(0xFF5FE0CF),
    onlineInk: Color(0xFF04231F),
    mutedOnline: Color(0xFF0F3A34),
    offline: Color(0xFF3A4B52),
    offlineInk: Color(0xFFD7E3E6),
    mutedOffline: Color(0xFFC4D1D4),
    radius: 12,
    borderWidth: 1.5,
  ),
  ZlPalette(
    id: 'press',
    name: '信号印刷所',
    brightness: Brightness.light,
    bg: Color(0xFFF2EEE4),
    surface: Color(0xFFFFFDF7),
    border: Color(0xFF111111),
    ink: Color(0xFF111111),
    inkMuted: Color(0xFF454544),
    accent: Color(0xFFF24A1E),
    onAccent: Color(0xFF111111),
    highlight: Color(0xFFF24A1E),
    onHighlight: Color(0xFF111111),
    mutedOnHighlight: Color(0xFF2C1813),
    highlightAccent: Color(0xFF111111),
    online: Color(0xFFF24A1E),
    onlineInk: Color(0xFF111111),
    mutedOnline: Color(0xFF2C1813),
    offline: Color(0xFFE3DDD0),
    offlineInk: Color(0xFF111111),
    mutedOffline: Color(0xFF2A2928),
    radius: 2,
    borderWidth: 2,
    hardShadow: true,
    shadowOffset: Offset(4, 4),
  ),
  ZlPalette(
    id: 'gummy',
    name: '软糖控制器',
    brightness: Brightness.light,
    bg: Color(0xFFFBE7A2),
    surface: Color(0xFFFFF7E3),
    border: Color(0xFF2B2A26),
    ink: Color(0xFF22211E),
    inkMuted: Color(0xFF535049),
    accent: Color(0xFFF0562E),
    onAccent: Color(0xFF22211E),
    highlight: Color(0xFF1F6B4F),
    onHighlight: Color(0xFFFFF7E3),
    mutedOnHighlight: Color(0xFFE4E6D1),
    online: Color(0xFF23734A),
    onlineInk: Color(0xFFFFF7E3),
    mutedOnline: Color(0xFFE5E7D1),
    offline: Color(0xFFF6CFC4),
    offlineInk: Color(0xFF22211E),
    mutedOffline: Color(0xFF3B3632),
    radius: 18,
    borderWidth: 2.5,
    hardShadow: true,
    shadowOffset: Offset(0, 4),
  ),
];

class ZlThemeState {
  static const String kOptionKey = 'zl_theme';
  static const String kClassicId = 'classic';
  static const String kDefaultId = 'radio';

  static final ValueNotifier<String> currentId =
      ValueNotifier<String>(kDefaultId);

  /// Null means classic RustDesk: no pack takes over.
  static ZlPalette? get current {
    for (final p in zlPalettes) {
      if (p.id == currentId.value) return p;
    }
    return null;
  }

  static ThemeMode? get themeModeOverride {
    final p = current;
    if (p == null) return null;
    return p.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  }

  /// Persistence hooks, wired in main.dart to the local-option store
  /// (bind.mainGetLocalOption/mainSetLocalOption) so this file stays
  /// free of FFI imports and unit-testable.
  static String Function(String key)? optionGetter;
  static Future<void> Function(String key, String value)? optionSetter;

  static void load() {
    final v = optionGetter?.call(kOptionKey) ?? '';
    if (v == kClassicId || zlPalettes.any((p) => p.id == v)) {
      currentId.value = v;
    } else {
      currentId.value = kDefaultId;
    }
    ZlLayoutState.load();
  }

  static Future<void> select(String id) async {
    await optionSetter?.call(kOptionKey, id);
    currentId.value = id;
  }
}

/// True structural desktop layout modes (distinct UX & widgets, not just colors).
enum ZlLayoutMode {
  hardware('hardware', '硬件台'),
  spatial('spatial', '星图'),
  neopop('neopop', '波普'),
  classic('classic', '经典');

  final String id;
  final String label;
  const ZlLayoutMode(this.id, this.label);

  static ZlLayoutMode fromId(String? raw) {
    for (final m in ZlLayoutMode.values) {
      if (m.id == raw) return m;
    }
    return ZlLayoutMode.hardware;
  }
}

class ZlLayoutState {
  static const String kOptionKey = 'zl_layout_mode';
  static final ValueNotifier<ZlLayoutMode> currentMode =
      ValueNotifier<ZlLayoutMode>(ZlLayoutMode.hardware);

  static void load() {
    final v = ZlThemeState.optionGetter?.call(kOptionKey) ?? '';
    currentMode.value = ZlLayoutMode.fromId(v.isEmpty ? 'hardware' : v);
  }

  static Future<void> select(ZlLayoutMode mode) async {
    await ZlThemeState.optionSetter?.call(kOptionKey, mode.id);
    currentMode.value = mode;
  }
}

/// Propagates theme changes to descendants even under `const` pages and
/// same-brightness theme switches where `ThemeMode` does not change.
class ZlThemeScope extends InheritedNotifier<ValueNotifier<String>> {
  final ZlPalette? palette;

  const ZlThemeScope({
    Key? key,
    required ValueNotifier<String> notifier,
    required this.palette,
    required Widget child,
  }) : super(key: key, notifier: notifier, child: child);

  @override
  bool updateShouldNotify(ZlThemeScope oldWidget) {
    return oldWidget.palette?.id != palette?.id ||
        super.updateShouldNotify(oldWidget);
  }
}

extension ZlThemeX on BuildContext {
  ZlPalette? get zl {
    final scope = dependOnInheritedWidgetOfExactType<ZlThemeScope>();
    return scope != null ? scope.palette : ZlThemeState.current;
  }
}
