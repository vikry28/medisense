import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/user.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../domain/profile_repository.dart';

class ProfileState {
  const ProfileState({this.user, this.saving = false, this.error, this.info});

  final User? user;
  final bool saving;
  final String? error;
  final String? info;

  ProfileState copyWith({
    User? user,
    bool? saving,
    String? error,
    bool clearError = false,
    String? info,
    bool clearInfo = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
      info: clearInfo ? null : (info ?? this.info),
    );
  }
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this._repository,
    required this._onUserUpdated,
    User? initialUser,
  }) : super(ProfileState(user: initialUser));

  final ProfileRepository _repository;
  final void Function(User user) _onUserUpdated;

  void syncUser(User user) {
    if (isClosed) return;
    emit(state.copyWith(user: user));
  }

  Future<bool> update({String? name, String? timezone}) async {
    if (isClosed || state.saving) return false;
    emit(state.copyWith(saving: true, clearError: true, clearInfo: true));
    try {
      final User user = await _repository.update(
        name: name,
        timezone: timezone,
      );
      if (isClosed) return true;
      _onUserUpdated(user);
      emit(state.copyWith(user: user, saving: false, info: 'Profile updated.'));
      return true;
    } on Object catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          saving: false,
          error: describeError(
            error,
            fallback: 'Could not update your profile.',
          ),
        ),
      );
      return false;
    }
  }

  void clearFeedback() {
    if (isClosed || (state.error == null && state.info == null)) return;
    emit(state.copyWith(clearError: true, clearInfo: true));
  }
}
