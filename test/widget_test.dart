import 'package:flutter_test/flutter_test.dart';
import 'package:easy_day/core/config/app_config.dart';
import 'package:easy_day/core/models/task_item.dart';

void main() {
  group('AppConfig environment tests', () {
    test('initDev configures development environment properly', () {
      AppConfig.initDev();
      expect(AppConfig.instance.environment, AppEnvironment.dev);
      expect(AppConfig.instance.appTitle, 'EasyDay Dev');
      expect(AppConfig.instance.enableLogging, isTrue);
      expect(AppConfig.instance.isDev, isTrue);
    });

    test('initProd configures production environment properly', () {
      AppConfig.initProd();
      expect(AppConfig.instance.environment, AppEnvironment.prod);
      expect(AppConfig.instance.appTitle, 'EasyDay');
      expect(AppConfig.instance.enableLogging, isFalse);
      expect(AppConfig.instance.isDev, isFalse);
    });
  });

  group('TaskItem model tests', () {
    test('priorityWeight returns expected numeric weights', () {
      final high = TaskItem(
        id: '1',
        title: 'Test High',
        date: DateTime(2026, 12, 13),
        priority: 'Високий',
      );
      final low = TaskItem(
        id: '2',
        title: 'Test Low',
        date: DateTime(2026, 12, 13),
        priority: 'Низький',
      );

      expect(high.priorityWeight, 3);
      expect(low.priorityWeight, 1);
      expect(high.priorityWeight > low.priorityWeight, isTrue);
    });
  });
}