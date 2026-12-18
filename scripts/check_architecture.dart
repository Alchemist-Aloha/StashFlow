import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

final _generated = RegExp(r'\.(g|freezed|graphql|mocks)\.dart$');

Iterable<String> _dependencies(File file) sync* {
  final unit = parseString(
    content: file.readAsStringSync(),
    path: file.path,
  ).unit;
  for (final directive in unit.directives.whereType<UriBasedDirective>()) {
    yield directive.uri.stringValue!;
    if (directive is NamespaceDirective) {
      for (final variant in directive.configurations) {
        yield variant.uri.stringValue!;
      }
    }
  }
}

String? _violation(String source, String dependency) {
  final uri = Uri.parse(dependency);
  const app = 'package:stash_app_flutter/';
  final String target;
  if (dependency.startsWith(app)) {
    target = p.url.normalize('lib/${dependency.substring(app.length)}');
  } else if (!uri.hasScheme) {
    target = p.url.normalize(p.url.join(p.url.dirname(source), uri.path));
  } else {
    return null;
  }
  if (source.startsWith('packages/') && target.startsWith('lib/')) {
    return 'Standalone packages cannot depend on StashFlow';
  }
  if (source.startsWith('lib/core/') && target.startsWith('lib/features/')) {
    return 'Core cannot depend on features';
  }
  if ((source.startsWith('lib/core/') || source.startsWith('lib/features/')) &&
      (target.startsWith('lib/app/') || target == 'lib/main.dart')) {
    return 'Only the application can depend on application composition';
  }
  if (source.contains('/domain/') && target.contains('/presentation/')) {
    return 'Domain cannot depend on presentation';
  }
  return null;
}

/// Checks authored libraries from the repository root, including conditional URIs.
void main() {
  final roots = [
    Directory('lib'),
    for (final package in Directory(
      'packages',
    ).listSync().whereType<Directory>())
      if (File(p.join(package.path, 'pubspec.yaml')).existsSync())
        Directory(p.join(package.path, 'lib')),
  ];
  for (final root in roots) {
    for (final file
        in root
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()) {
      final source = p.toUri(file.path).path;
      if (!source.endsWith('.dart') ||
          _generated.hasMatch(source) ||
          source.startsWith('lib/l10n/app_localizations')) {
        continue;
      }
      for (final dependency in _dependencies(file)) {
        final violation = _violation(source, dependency);
        if (violation != null) {
          stderr.writeln('$source → $dependency: $violation');
          exitCode = 1;
        }
      }
    }
  }
}
