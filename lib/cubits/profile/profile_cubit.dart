import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/storage_service.dart';
import '../../models/child_model.dart';
import '../../models/parent_model.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final StorageService? _storageService;

  ProfileCubit({StorageService? storageService})
      : _storageService = storageService,
        super(const ProfileState()) {
    loadProfile();
  }

  void loadProfile() {
    emit(state.copyWith(status: ProfileStatus.loading));

    final storedName = _storageService?.parentName ?? '';
    final storedEmail = _storageService?.parentEmail ?? '';
    final storedDate = _storageService?.registrationDate ?? '';

    final childId = _storageService?.selectedChildId;
    final selectedChild = (childId != null && childId.isNotEmpty)
        ? ChildModel.mockById(childId)
        : null;

    emit(state.copyWith(
      status: ProfileStatus.success,
      parent: ParentModel(
        name: storedName.isEmpty ? ParentModel.defaultName : storedName,
        email: storedEmail,
        registrationDate: storedDate,
      ),
      children: ChildModel.mockChildren,
      selectedChild:
          selectedChild ??
          (ChildModel.mockChildren.isEmpty
              ? null
              : ChildModel.mockChildren.first),
    ));
  }

  Future<void> switchChild(ChildModel child) async {
    await _storageService?.setSelectedChildId(child.id);
    emit(state.copyWith(
      status: ProfileStatus.childChanged,
      selectedChild: child,
    ));
  }

  Future<void> logout() async {
    await _storageService?.clearSession();
    emit(const ProfileState(status: ProfileStatus.loggedOut));
  }
}
