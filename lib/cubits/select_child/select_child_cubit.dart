import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/child_model.dart';
import 'select_child_state.dart';

class SelectChildCubit extends Cubit<SelectChildState> {
  SelectChildCubit() : super(const SelectChildState()) {
    loadChildren();
  }

  void loadChildren() {
    emit(state.copyWith(status: SelectChildStatus.loading));

    final dummyChildren = [
      const ChildModel(
        id: '1',
        name: 'أحمد السعيد',
        avatarPath: 'assets/images/child_avatar.png',
        isActive: true,
      ),
      const ChildModel(
        id: '2',
        name: 'عبد الرحمن السعيد',
        avatarPath: 'assets/images/child_avatar.png',
        isActive: false,
      ),
    ];

    emit(state.copyWith(
      status: SelectChildStatus.success,
      children: dummyChildren,
    ));
  }

  void selectChild(ChildModel child) {
    emit(state.copyWith(
      status: SelectChildStatus.selected,
      selectedChild: child,
    ));
  }
}