import 'dart:io';
import 'package:flutter_migrator/src/analyzer/pubspec_checker.dart';
import 'package:test/test.dart';

void main() {
  test('analyzePubspec returns suggested changes for minimal pubspec', () async {
    final temp = Directory.systemTemp.createTempSync('fm_test');
    final pubspec = '''
name: example
environment:
  sdk: ">=2.12.0 <3.0.0"
  flutter: ">=2.5.0"
''';
    final file = File('${temp.path}${Platform.pathSeparator}pubspec.yaml');
    file.writeAsStringSync(pubspec);

    final report = await analyzePubspec(temp, '3.10.0', includePubOutdated: false);

    expect(report.current['sdk'], contains('>=2.12.0'));
    expect(report.current['flutter'], contains('>=2.5.0'));
    expect(report.suggested['flutter']!.toLowerCase(), contains('suggested'));
    expect(report.suggested['sdk']!.toLowerCase(), contains('suggested'));
    temp.deleteSync(recursive: true);
  });

  test('analyzePubspec handles missing pubspec gracefully', () async {
    final temp = Directory.systemTemp.createTempSync('fm_test_');
    final report = await analyzePubspec(temp, '3.10.0');
    expect(report.current['sdk'], isNull);
    expect(report.suggested['flutter'], contains('pubspec.yaml not found'));
    temp.deleteSync(recursive: true);
  });
}
