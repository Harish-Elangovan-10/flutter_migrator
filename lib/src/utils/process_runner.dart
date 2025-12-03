import 'dart:async';
import 'dart:convert';
import 'dart:io';

class CommandResult {
  final int exitCode;
  final String stdout;
  final String stderr;

  const CommandResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  bool get success => exitCode == 0;
}

Future<CommandResult> runCommand(
  List<String> cmd, {
  Directory? workingDirectory,
  bool verbose = false,
  Duration? timeout,
}) async {
  if (cmd.isEmpty) throw ArgumentError('cmd must not be empty.');

  final executable = cmd.first;
  final args = cmd.length > 1 ? cmd.sublist(1) : <String>[];

  try {
    final process = await Process.start(
      executable,
      args,
      workingDirectory: workingDirectory?.path,
      runInShell: false,
    );

    final stdoutBuffer = StringBuffer();
    final stderrBuffer = StringBuffer();

    final stdoutSub = process.stdout.transform(utf8.decoder).listen((chunk) {
      stdoutBuffer.write(chunk);
      if (verbose) stdout.write(chunk);
    });

    final stderrSub = process.stderr.transform(utf8.decoder).listen((chunk) {
      stderrBuffer.write(chunk);
      if (verbose) stderr.write(chunk);
    });

    late int exitCode;
    if (timeout != null) {
      exitCode = await process.exitCode.timeout(
        timeout,
        onTimeout: () {
          try {
            process.kill();
          } catch (_) {}
          return -1;
        },
      );
    } else {
      exitCode = await process.exitCode;
    }

    await stdoutSub.cancel();
    await stderrSub.cancel();

    return CommandResult(
      exitCode: exitCode,
      stdout: stdoutBuffer.toString(),
      stderr: stderrBuffer.toString(),
    );
  } on ProcessException catch(error) {
    return CommandResult(
      exitCode: -2,
      stdout: '',
      stderr: 'ProcessException: ${error.message}',
    );
  } catch (error) {
    return CommandResult(
      exitCode: -3,
      stdout: '',
      stderr: 'Error running command: $error',
    );
  }
}