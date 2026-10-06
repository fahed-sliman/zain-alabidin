import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/storage_service.dart';
import '../../models/child_model.dart';
import 'select_child_state.dart';

class SelectChildCubit extends Cubit<SelectChildState> {
  final StorageService? _storageService;

  SelectChildCubit({StorageService? storageService})
      : _storageService = storageService,
        super(const SelectChildState()) {
    loadChildren();
  }

  void loadChildren() {
    emit(state.copyWith(status: SelectChildStatus.loading));

    emit(state.copyWith(
      status: SelectChildStatus.success,
      children: ChildModel.mockChildren,
    ));
  }

  Future<void> selectChild(ChildModel child) async {
    if (_storageService != null) {
      await _storageService.setSelectedChildId(child.id);
    }
    emit(state.copyWith(
      status: SelectChildStatus.selected,
      selectedChild: child,
    ));
  }
}