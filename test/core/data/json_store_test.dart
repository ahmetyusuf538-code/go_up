import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_up/core/data/json_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    JsonStore.clearCache();
  });

  tearDown(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  group('JsonStore', () {
    test('put then get returns the same item', () async {
      await JsonStore.put('sessions', 1, {'id': 1, 'name': 'A'});
      final item = await JsonStore.get('sessions', 1);
      expect(item, {'id': 1, 'name': 'A'});
    });

    test('sequential reads return consistent data after write', () async {
      await JsonStore.put('sessions', 1, {'id': 1, 'name': 'A'});
      final first = await JsonStore.getAll('sessions');
      final second = await JsonStore.getAll('sessions');
      expect(first, hasLength(1));
      expect(second, hasLength(1));
      expect(first.first['name'], 'A');
      expect(second.first['name'], 'A');
    });

    test('multiple collections coexist', () async {
      await JsonStore.put('sessions', 1, {'id': 1});
      await JsonStore.put('logs', 1, {'id': 1});
      final sessions = await JsonStore.getAll('sessions');
      final logs = await JsonStore.getAll('logs');
      expect(sessions, hasLength(1));
      expect(logs, hasLength(1));
    });

    test('delete removes item and subsequent get returns null', () async {
      await JsonStore.put('sessions', 1, {'id': 1});
      await JsonStore.delete('sessions', 1);
      final item = await JsonStore.get('sessions', 1);
      expect(item, isNull);
    });

    test('putAll replaces collection contents', () async {
      await JsonStore.put('sessions', 1, {'id': 1, 'name': 'Old'});
      await JsonStore.putAll('sessions', [
        {'id': '2', 'name': 'New'},
      ], (e) => e['id'] as String);
      final all = await JsonStore.getAll('sessions');
      expect(all, hasLength(1));
      expect(all.first['name'], 'New');
    });
  });
}
