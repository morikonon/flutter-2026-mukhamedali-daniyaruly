import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../trips/trips_count_badge.dart';
import 'catalogue_model.dart';
import 'country_list.dart';
import 'stale_banner.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    context.read<CatalogueModel>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(model.region ?? 'Countries'),
        actions: [
          const TripsCountBadge(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            // поиск уходит в API по Done (а не на каждую букву) — R22
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search countries',
              ),
              onSubmitted: (q) => context.read<CatalogueModel>().search(q),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (model.fromCache) StaleBanner(onRetry: model.load),
          Expanded(child: _body(model)),
        ],
      ),
    );
  }

  Widget _body(CatalogueModel model) {
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(error: e, onRetry: model.load);
    }
    if (model.items.isEmpty) {
      return EmptyView(
        message: 'No countries match "${model.query}".',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: CountryList(countries: model.items),
    );
  }
}
