import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/cache_store.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required this._cache}) : super(ThemeMode.system);

  static const String _key = 'settings.themeMode';

  final CacheStore _cache;

  Future<void> load() async {
    final cached = await _cache.read(_key);
    final value = cached?.asMap['mode'];
    if (value is! String) return;
    for (final mode in ThemeMode.values) {
      if (mode.name == value) {
        emit(mode);
        return;
      }
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _cache.write(_key, <String, dynamic>{'mode': mode.name});
  }
}
