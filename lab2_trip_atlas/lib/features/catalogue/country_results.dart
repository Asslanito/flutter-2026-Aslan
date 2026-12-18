import 'package:flutter/material.dart';

import 'catalogue_model.dart';
import 'country_tile.dart';

class CountryResults extends StatelessWidget {
  const CountryResults({super.key, required this.model});
  final CatalogueModel model;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: model.load,
    child: LayoutBuilder(
      builder: (_, size) {
        if (size.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 380,
              mainAxisExtent: 80,
            ),
            itemCount: model.items.length,
            itemBuilder: (_, i) => CountryTile(model.items[i]),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: model.items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) => CountryTile(model.items[i]),
        );
      },
    ),
  );
}
