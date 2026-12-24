import 'package:flashwise/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'flashwise',
    seed: mockSeed,
  );
  runApp(FlashWiseApp(services: services));
}
