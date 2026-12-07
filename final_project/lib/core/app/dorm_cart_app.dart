import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/catalog/data/catalog_repository.dart';
import '../../features/catalog/model/product.dart';
import '../../features/catalog/state/product_detail_notifier.dart';
import '../../features/catalog/ui/product_detail_screen.dart';
import '../../features/plans/model/plan.dart';
import '../../features/plans/ui/plan_form_screen.dart';
import '../../features/settings/state/settings_notifier.dart';
import '../../features/settings/ui/about_screen.dart';
import '../routes.dart';
import 'app_info.dart';
import 'app_theme.dart';
import 'start_screen.dart';

class DormCartApp extends StatelessWidget {
  const DormCartApp({super.key});

  static Route<Object?>? _onGenerateRoute(RouteSettings settings) {
    final Widget? page = switch ((settings.name, settings.arguments)) {
      (Routes.productDetail, final Product p) => ChangeNotifierProvider(
        create: (c) =>
            ProductDetailNotifier(c.read<CatalogRepository>(), p)..refresh(),
        child: const ProductDetailScreen(),
      ),
      (Routes.planForm, final Product p) => PlanFormScreen(
        initial: Plan.draft(productId: p.id, productTitle: p.title),
      ),
      (Routes.planForm, final Plan p) => PlanFormScreen(initial: p),
      (Routes.about, _) => const AboutScreen(),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<Object?>(settings: settings, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsNotifier, bool>((s) => s.darkMode);
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      onGenerateRoute: _onGenerateRoute,
      home: const StartScreen(),
    );
  }
}
