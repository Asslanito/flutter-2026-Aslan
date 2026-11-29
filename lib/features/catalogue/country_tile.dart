import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile(this.country, {super.key});
  final Country country;
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(country.name.common),
    subtitle: Text(country.region),
    trailing: Text(country.code),
    onTap: () =>
        Navigator.pushNamed(context, Routes.detail, arguments: country),
  );
}
