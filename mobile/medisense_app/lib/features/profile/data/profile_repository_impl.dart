import '../../../core/models/user.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<User> update({String? name, String? timezone}) async {
    final result = await _api.patch(
      '/users/me',
      body: <String, dynamic>{
        if (name != null) 'name': name.trim(),
        if (timezone != null) 'timezone': timezone.trim(),
      },
    );
    return User.fromJson(asJsonMap(result.data));
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.put(
      '/users/me/password',
      body: <String, dynamic>{
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
