import 'package:flutter/material.dart';

const _icons = <(List<String>, IconData)>[
  (['food', 'restaurant', 'cuisine', 'eat', 'dining'], Icons.restaurant),
  (['cafe', 'coffee'], Icons.local_cafe),
  (['bar', 'pub', 'night'], Icons.nightlife),
  (['sight', 'landmark', 'monument'], Icons.account_balance),
  (['museum', 'histor', 'heritage'], Icons.museum),
  (['architect'], Icons.domain),
  (['art', 'gallery'], Icons.palette),
  (['nature', 'park', 'garden', 'hik'], Icons.park),
  (['sport', 'active', 'bik', 'cycl'], Icons.directions_bike),
  (['shop', 'market'], Icons.shopping_bag),
  (['family', 'kid', 'child'], Icons.family_restroom),
  (['culture', 'theat', 'music'], Icons.theater_comedy),
  (['photo', 'view'], Icons.photo_camera),
];

IconData categoryIcon(String name) {
  final words = name.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true));
  for (final (keys, icon) in _icons) {
    for (final word in words) {
      if (keys.any(word.startsWith)) return icon;
    }
  }
  return Icons.explore;
}
