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
                              width: 2, height: 52, color: p.accent),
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
}
