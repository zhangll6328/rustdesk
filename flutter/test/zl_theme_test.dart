import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/zl_theme.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

class _ConstZlReader extends StatelessWidget {
  const _ConstZlReader();

  @override
  Widget build(BuildContext context) {
    return Text(context.zl?.id ?? 'classic');
  }
}

void main() {
  test('every palette text pair meets WCAG 4.5:1', () {
    for (final p in zlPalettes) {
      final pairs = <String, List<Color>>{
        'ink/bg': [p.ink, p.bg],
        'inkMuted/bg': [p.inkMuted, p.bg],
        'onAccent/accent': [p.onAccent, p.accent],
        'onHighlight/highlight': [p.onHighlight, p.highlight],
        'mutedOnHighlight/highlight': [p.mutedOnHighlight, p.highlight],
        'onlineInk/online': [p.onlineInk, p.online],
        'mutedOnline/online': [p.mutedOnline, p.online],
        'offlineInk/offline': [p.offlineInk, p.offline],
        'mutedOffline/offline': [p.mutedOffline, p.offline],
      };
      pairs.forEach((name, colors) {
        expect(contrast(colors[0], colors[1]), greaterThanOrEqualTo(4.5),
            reason: '${p.id} $name');
      });
    }
  });

  test('onHighlightAccent stays visible against highlight', () {
    for (final p in zlPalettes) {
      expect(p.onHighlightAccent, isNot(equals(p.highlight)),
          reason: '${p.id} onHighlightAccent must differ from highlight');
    }
    final boarding = zlPalettes.firstWhere((p) => p.id == 'boarding');
    final press = zlPalettes.firstWhere((p) => p.id == 'press');
    expect(contrast(boarding.onHighlightAccent, boarding.highlight),
        greaterThanOrEqualTo(4.5));
    expect(contrast(press.onHighlightAccent, press.highlight),
        greaterThanOrEqualTo(4.5));
  });

  testWidgets('palette card renders at 300 and 320 width', (tester) async {
    for (final p in zlPalettes) {
      for (final width in [300.0, 320.0]) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            backgroundColor: p.bg,
            body: SizedBox(
              width: width,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.highlight,
                        border:
                            Border.all(color: p.border, width: p.borderWidth),
                        borderRadius: BorderRadius.circular(p.radius),
                        boxShadow: p.cardShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                              width: 2, height: 52, color: p.onHighlightAccent),
                          const SizedBox(width: 7),
                          Expanded(
                            child: AutoSizeText('167 677 9604',
                                maxLines: 1,
                                minFontSize: 18,
                                maxFontSize: 30,
                                style: TextStyle(
                                    fontSize: 30, color: p.onHighlight)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull, reason: '${p.id} @$width');
      }
    }
  });

  testWidgets('ZlThemeScope rebuilds const child on same-brightness switch',
      (tester) async {
    ZlThemeState.currentId.value = 'press';
    await tester.pumpWidget(
      ValueListenableBuilder<String>(
        valueListenable: ZlThemeState.currentId,
        builder: (context, _, __) => MaterialApp(
          themeMode: ThemeMode.light,
          home: const Scaffold(body: _ConstZlReader()),
          builder: (context, child) => ZlThemeScope(
            notifier: ZlThemeState.currentId,
            palette: ZlThemeState.current,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
    expect(find.text('press'), findsOneWidget);

    ZlThemeState.currentId.value = 'gummy';
    await tester.pump();
    expect(find.text('gummy'), findsOneWidget);

    ZlThemeState.currentId.value = ZlThemeState.kClassicId;
    await tester.pump();
    expect(find.text('classic'), findsOneWidget);
  });
}
