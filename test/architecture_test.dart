import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task layers keep Flutter and Firebase outside the domain', () {
    for (final layer in ['data', 'domain', 'presentation']) {
      final directory = Directory('lib/features/tasks/$layer');
      for (final file
          in directory.listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final source = file.readAsStringSync();
        if (layer == 'domain') {
          expect(source, isNot(contains('package:')), reason: file.path);
          expect(
            source,
            isNot(matches(r'(\.\./data/|/tasks/data/)')),
            reason: file.path,
          );
          expect(
            source,
            isNot(matches(r'(\.\./presentation/|/tasks/presentation/)')),
            reason: file.path,
          );
        }
        if (layer == 'presentation') {
          expect(
            source,
            isNot(contains('package:cloud_firestore')),
            reason: file.path,
          );
          expect(
            source,
            isNot(matches(r'(\.\./data/|/tasks/data/)')),
            reason: file.path,
          );
        }
        if (layer == 'data') {
          expect(
            source,
            isNot(matches(r'(\.\./presentation/|/tasks/presentation/)')),
            reason: file.path,
          );
        }
      }
    }
  });
}
