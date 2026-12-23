import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'app.dart';
import 'data/repositories/local_json_repositories.dart';
import 'data/repositories/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final docsDir = await getApplicationDocumentsDirectory();

  final menuRepo = await LocalMenuRepository.create(docsDir);
  final inventoryRepo = await LocalInventoryRepository.create(docsDir);
  final orderRepo = await LocalOrderRepository.create(docsDir);
  final inventoryTxRepo = await LocalInventoryTransactionRepository.create(
    docsDir,
  );

  runApp(
    ProviderScope(
      overrides: [
        menuRepositoryProvider.overrideWithValue(menuRepo),
        inventoryRepositoryProvider.overrideWithValue(inventoryRepo),
        orderRepositoryProvider.overrideWithValue(orderRepo),
        inventoryTransactionRepositoryProvider.overrideWithValue(
          inventoryTxRepo,
        ),
      ],
      child: const TapsihanApp(),
    ),
  );
}
