import '../../../core/models/user.dart';

abstract class ProfileRepository {
  Future<User> update({String? name, String? timezone});

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
