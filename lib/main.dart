import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/labeled_action_button.dart';
import 'data/repositories/repository_providers.dart';
import 'data/repositories/supabase_repositories.dart';
import 'data/repositories/supabase_storage_service.dart';
import 'features/auth/shop_login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const _SupabaseBootstrapApp());
}

class _SupabaseBootstrapApp extends StatefulWidget {
  const _SupabaseBootstrapApp();

  @override
  State<_SupabaseBootstrapApp> createState() => _SupabaseBootstrapAppState();
}

class _SupabaseBootstrapAppState extends State<_SupabaseBootstrapApp> {
  Future<_LoadedRepos>? _reposFuture;

  @override
  void initState() {
    super.initState();
    if (Supabase.instance.client.auth.currentSession != null) {
      _reposFuture = _loadRepositories();
    }
  }

  Future<_LoadedRepos> _loadRepositories() async {
    final client = Supabase.instance.client;
    final results = await Future.wait([
      SupabaseMenuRepository.create(client),
      SupabaseInventoryRepository.create(client),
      SupabaseOrderRepository.create(client),
      SupabaseInventoryTransactionRepository.create(client),
      SupabaseStorageService.loadGcashQrUrl(),
    ]);

    return _LoadedRepos(
      menu: results[0] as SupabaseMenuRepository,
      inventory: results[1] as SupabaseInventoryRepository,
      orders: results[2] as SupabaseOrderRepository,
      inventoryTx: results[3] as SupabaseInventoryTransactionRepository,
      gcashQrUrl: results[4] as String?,
    );
  }

  void _onSignedIn() {
    setState(() {
      _reposFuture = _loadRepositories();
    });
  }

  void _retryLoad() {
    setState(() {
      _reposFuture = _loadRepositories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session == null || _reposFuture == null) {
      return MaterialApp(
        title: 'Tapsihan POS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: ShopLoginScreen(onSignedIn: _onSignedIn),
      );
    }

    return FutureBuilder<_LoadedRepos>(
      future: _reposFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            title: 'Tapsihan POS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary),
                    SizedBox(height: AppTheme.spacingMd),
                    Text(
                      'Loading menu and inventory...',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return MaterialApp(
            title: 'Tapsihan POS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Could not load shop data. Check your Wi-Fi connection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ink,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                        LabeledActionButton(
                          label: 'Try Again',
                          icon: Icons.refresh,
                          variant: ActionButtonVariant.primary,
                          minHeight: AppTheme.primaryButtonHeight,
                          expand: true,
                          onPressed: _retryLoad,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final repos = snapshot.data!;
        return ProviderScope(
          overrides: [
            menuRepositoryProvider.overrideWithValue(repos.menu),
            inventoryRepositoryProvider.overrideWithValue(repos.inventory),
            orderRepositoryProvider.overrideWithValue(repos.orders),
            inventoryTransactionRepositoryProvider.overrideWithValue(
              repos.inventoryTx,
            ),
            initialGcashQrPathProvider.overrideWithValue(repos.gcashQrUrl),
          ],
          child: const TapsihanApp(),
        );
      },
    );
  }
}

class _LoadedRepos {
  final SupabaseMenuRepository menu;
  final SupabaseInventoryRepository inventory;
  final SupabaseOrderRepository orders;
  final SupabaseInventoryTransactionRepository inventoryTx;
  final String? gcashQrUrl;

  const _LoadedRepos({
    required this.menu,
    required this.inventory,
    required this.orders,
    required this.inventoryTx,
    this.gcashQrUrl,
  });
}
