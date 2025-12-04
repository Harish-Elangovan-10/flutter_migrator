import 'dart:io';
import 'package:yaml/yaml.dart';

import '../utils/process_runner.dart';

class PubspecReport {
  final Map<String, String?> current;
  final Map<String, String?> suggested;
  final String? pubOutdatedRaw;

  PubspecReport({
    required this.current,
    required this.suggested,
    this.pubOutdatedRaw,
  });

  Map<String, dynamic> toJson() => {
    'current': current,
    'suggested': suggested,
    'pub_outdated_raw': pubOutdatedRaw,
  };
}

Future<PubspecReport> analyzePubspec(
  Directory projectDir,
  String targetFlutterVersion, {
  bool includePubOutdated = false,
  bool verbose = false,
}) async {
  final pubspecFile = File('${projectDir.path}${Platform.pathSeparator}pubspec.yaml');

  if (!pubspecFile.existsSync()) {
    return PubspecReport(
      current: {'sdk': null, 'flutter': null},
      suggested: {
        'sdk': 'pubspec.yaml not found',
        'flutter': 'pubspec.yaml not found',
      },
      pubOutdatedRaw: null,
    );
  }

  final content = pubspecFile.readAsStringSync();
  final yaml = loadYaml(content);

  String? sdkConstraint;
  String? flutterConstraint;

  if (yaml is YamlMap && yaml.containsKey('environment')) {
    final env = yaml['environment'];
    if (env is YamlMap) {
      if (env.containsKey('sdk')) sdkConstraint = env['sdk']?.toString();
      if (env.containsKey('flutter')) flutterConstraint = env['flutter']?.toString();
    }
  }

  final suggested = <String, String>{};

  suggested['flutter'] = _proposeFlutterConstraint(flutterConstraint, targetFlutterVersion);
  suggested['sdk'] = _proposeSdkSuggestion(sdkConstraint, targetFlutterVersion);

  String? pubOutdatedOutput;
  if (includePubOutdated) {
    final res = await runCommand(['flutter', 'pub', 'outdated'], workingDirectory: projectDir, verbose: verbose, timeout: Duration(seconds: 30));
    if (res.exitCode == 0) pubOutdatedOutput = res.stdout.trim();
    else pubOutdatedOutput = (res.stderr.trim().isNotEmpty) ? res.stderr.trim() : null;
  }

  return PubspecReport(
    current: {'sdk': sdkConstraint, 'flutter': flutterConstraint},
    suggested: suggested,
    pubOutdatedRaw: pubOutdatedOutput,
  );
}

String _proposeFlutterConstraint(String? flutterConstraint, String target) {
  if (flutterConstraint == null || flutterConstraint.trim().isEmpty) {
    return 'Suggested: add `flutter: \'>=$target\'` to environment (manual review required).';
  }

  if (flutterConstraint.contains('>=')) {
    final numeric = flutterConstraint.replaceAll(RegExp(r'[^\d.]'), '');
    
    if (numeric.contains(target.replaceAll(RegExp(r'[^\d.]'), ''))) {
      return 'Suggested: verify current flutter constraint ($flutterConstraint) allows $target.';
    }
  }

  return 'Suggested: review flutter constraint ($flutterConstraint) for compatibility with $target.';
}


String _proposeSdkSuggestion(String? sdkConstraint, String targetFlutterVersion) {
  if (sdkConstraint == null || sdkConstraint.trim().isEmpty) {
    return 'Suggested: review Dart SDK constraint when upgrading to Flutter $targetFlutterVersion.';
  }
  return 'Suggested: review Dart SDK constraint ($sdkConstraint) when upgrading to Flutter $targetFlutterVersion.';
}
