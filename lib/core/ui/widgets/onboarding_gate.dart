import 'package:flutter/foundation.dart';

import '../../storage/cache_store.dart';

class OnboardingGate extends ChangeNotifier {
  OnboardingGate(this._cache);

  static const String _key = 'settings.onboardingCompleted';

  final CacheStore _cache;
  bool _completed = false;

  bool get isCompleted => _completed;

  Future<void> load() async {
    final CachedValue? cached = await _cache.read(_key);
    _completed = cached?.value == true;
    notifyListeners();
  }

  Future<void> complete() async {
    if (_completed) return;
    _completed = true;
    notifyListeners();
    await _cache.write(_key, true);
  }
}
