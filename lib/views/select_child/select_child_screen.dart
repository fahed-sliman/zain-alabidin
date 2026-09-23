import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/select_child/select_child_cubit.dart';
import '../../cubits/select_child/select_child_state.dart';
import 'widgets/child_card_item.dart';
import 'widgets/select_child_header.dart';

class SelectChildScreen extends StatelessWidget {
  const SelectChildScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (_) => SelectChildCubit(),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                isDark
                    ? 'assets/images/login_background_dark.png'
                    : 'assets/images/login_background.png',
              ),
              fit: BoxFit.cover,
              colorFilter: isDark
                  ? ColorFilter.mode(
                Colors.black.withOpacity(0.45),
                BlendMode.darken,
              )
                  : null,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SelectChildHeader(),
                  const SizedBox(height: 32),

                  // Children List with BlocConsumer
                  Expanded(
                    child: BlocConsumer<SelectChildCubit, SelectChildState>(
                      listenWhen: (previous, current) =>
                      current.status == SelectChildStatus.selected,
                      listener: (context, state) {
                        if (state.selectedChild != null) {
                          Navigator.pushNamed(
                            context,
                            '/home',
                            arguments: state.selectedChild,
                          );
                        }
                      },
                      builder: (context, state) {
                        if (state.status == SelectChildStatus.loading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: state.children.length,
                          itemBuilder: (context, index) {
                            final child = state.children[index];
                            return ChildCardItem(
                              child: child,
                              onTap: () {
                                context
                                    .read<SelectChildCubit>()
                                    .selectChild(child);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Bottom Home Indicator Bar
                  Container(
                    width: 134,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC59B27),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}