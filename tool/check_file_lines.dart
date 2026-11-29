import 'dart:io';

const int maxLines = 100;
const List<String> roots = <String>[
  'lib',
  'test',
  'integration_test',
  'android/app/src/main/kotlin',
  'ios/Runner',
  'ios/RunnerTests',
];
const Set<String> extensions = <String>{'.dart', '.kt', '.swift'};
const List<String> generatedSuffixes = <String>[
  '.g.dart',
  '.freezed.dart',
  '.config.dart',
  '.mocks.dart',
];

bool isGenerated(String path) {
  final name = path.split(Platform.pathSeparator).last;
  if (generatedSuffixes.any(name.endsWith)) return true;
  return path.contains(
    '${Platform.pathSeparator}generated${Platform.pathSeparator}',
  );
}

int countCodeLines(String source) {
  final withoutBlocks = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  return withoutBlocks
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('//'))
      .length;
}

void main() {
  final violations = <String>[];
  var checked = 0;
  for (final root in roots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (!extensions.any(path.endsWith)) continue;
      if (isGenerated(path)) continue;
      checked++;
      final count = countCodeLines(entity.readAsStringSync());
      if (count > maxLines) violations.add('$path: $count code lines');
    }
  }
  stdout.writeln('Checked $checked source files (limit $maxLines code lines).');
  if (violations.isEmpty) {
    stdout.writeln('All files comply.');
    return;
  }
  stderr.writeln('Files exceeding $maxLines code lines:');
  for (final violation in violations) {
    stderr.writeln('  $violation');
  }
  exitCode = 1;
}
