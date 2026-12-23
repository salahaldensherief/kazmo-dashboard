import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/lounge_cubit.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/lounge_state.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/widgets/add_lounge_dialog.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return KazmoPageHeader(
      title: AppStrings.loungeAdministrators,
      subtitle: AppStrings.manageAdminsDesc,
      actions: [
        AppButton(
          text: AppStrings.createLoungeAndOwner,
          icon: Icons.add_rounded,
          onPressed: () => _showAddLoungeAndOwnerDialog(context),
        ),
      ],
    );
  }

  void _showAddLoungeAndOwnerDialog(BuildContext context) {
    final cubit = context.read<LoungeCubit>();
    showDialog(
      context: context,
      builder: (diagContext) => BlocConsumer<LoungeCubit, LoungeState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.status == LoungeStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? AppStrings.error),
                backgroundColor: AppColorTokens.of(context).danger,
              ),
            );
          }
        },
        builder: (context, state) {
          return AddLoungeDialog(
            isLoading: state.status == LoungeStatus.loading,
            onSave:
                ({
                  required String loungeName,
                  String? address,
                  String? phone,
                  required String ownerName,
                  required String ownerEmail,
                  String? ownerPhone,
                  String? ownerPassword,
                }) async {
                  return await cubit.createLoungeWithOwner(
                    loungeName: loungeName,
                    address: address,
                    phone: phone,
                    ownerName: ownerName,
                    ownerEmail: ownerEmail,
                    ownerPhone: ownerPhone,
                    ownerPassword: ownerPassword,
                  );
                },
          );
        },
      ),
    );
  }
}
