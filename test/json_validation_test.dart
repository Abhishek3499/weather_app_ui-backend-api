import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Validate JSON files in assets/animations', () {
    final dir = Directory('assets/animations');
    final files = dir.listSync().whereType<File>();
    for (final file in files) {
      if (file.path.endsWith('.json')) {
        final bytes = file.readAsBytesSync();
        final first10 = bytes.take(10).toList();
        print('File: ${file.path}');
        print('  - First 10 bytes: $first10');
        try {
          final content = utf8.decode(bytes);
          final data = json.decode(content) as Map<String, dynamic>;
          print('  - Name (nm): ${data['nm']}');
        } catch (e) {
          print('FAILED to parse: ${file.path}');
          print('Error: $e');
          fail('Failed to parse ${file.path}: $e');
        }
      }
    }
  });
}
