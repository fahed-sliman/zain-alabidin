import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/app_router.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../app/injection.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/student_repository.dart';
import '../../cubits/select_child/select_child_cubit.dart';
import '../../cubits/select_child/select_child_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/background_scaffold.dart';
import '../shared/widgets/gold_bottom_bar.dart';
import '../shared/widgets/logo_header.dart';
import 'widgets/child_card_item.dart';

class SelectChildScreen extends StatelessWidget {
  const SelectChildScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SelectChildCubit(
        studentRepository: getIt<StudentRepository>(),
        storageService: context.read<StorageService>(),
        authService: getIt<AuthService>(),
      ),
      child: BackgroundScaffold(
        showBackground: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24),
          child: Column(
            children: [
              const LogoHeader(
                title: AppStrings.selectChildTitle,
                subtitle: AppStrings.selectChildSubtitle,
              ),
              const SizedBox(height: AppDimensions.p32),

              // Children List with BlocConsumer
              Expanded(
                child: BlocConsumer<SelectChildCubit, SelectChildState>(
                  listenWhen: (previous, current) =>
                      current.status == SelectChildStatus.selected,
                  listener: (context, state) {
                    if (state.selectedChild != null) {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.home,
                        arguments: state.selectedChild,
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state.status == SelectChildStatus.loading) {
                      return const AppLoading();
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.children.length,
                      itemBuilder: (context, index) {
                        final child = state.children[index];
                        return ChildCardItem(
                          child: child,
                          onTap: () {
                            context.read<SelectChildCubit>().selectChild(child);
                          },
                        );
                      },
                    );
                  },
                ),
              ),

              const GoldBottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}
