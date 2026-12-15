import 'package:flutter/foundation.dart';

import '../features/explore/data/explore_filter.dart';

class ExploreRequest {
  const ExploreRequest(this.filter, {this.cityId});

  final ExploreFilter filter;
  final int? cityId;
}

class ExploreLink extends ChangeNotifier {
  static final ExploreLink instance = ExploreLink();

  ExploreRequest? _pending;

  void open(ExploreFilter filter, {int? cityId}) {
    _pending = ExploreRequest(filter, cityId: cityId);
    notifyListeners();
  }

  ExploreRequest? take() {
    final request = _pending;
    _pending = null;
    return request;
  }
}
