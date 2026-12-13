import 'core/config/app_config.dart';
import 'main.dart';

Future<void> main() async {
  AppConfig.initProd();
  await runEasyDayApp();
}