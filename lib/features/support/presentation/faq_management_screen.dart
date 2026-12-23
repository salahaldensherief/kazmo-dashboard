import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../art_core/app_strings.dart';
import '../../../art_core/theme/app_color_tokens.dart';
import '../../../art_core/widgets/app_button.dart';
import '../../../art_core/widgets/app_dialog.dart';
import '../../../art_core/widgets/kazmo/kazmo_page_header.dart';
import '../../../art_core/widgets/kazmo/kazmo_stat_tile.dart';
import '../../../art_core/widgets/section_container.dart';
import '../../../art_core/widgets/status_badge.dart';
import '../domain/entities/faq_entity.dart';
import 'support_cubit.dart';
import 'support_state.dart';
import 'widgets/faq_dialog.dart';

class FaqManagementScreen extends StatefulWidget {
  const FaqManagementScreen({super.key});

  @override
  State<FaqManagementScreen> createState() => _FaqManagementScreenState();
}

class _FaqManagementScreenState extends State<FaqManagementScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SupportCubit>().loadFaqs();
  }

  void _openFaqDialog([FaqEntity? faq]) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return FaqDialog(
          faq: faq,
          onSave: (savedFaq) {
            context.read<SupportCubit>().saveFaq(savedFaq);
          },
        );
      },
    );
  }

  void _confirmDelete(String id) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteConfirmation,
      message: AppStrings.deleteFaqConfirm,
      confirmText: AppStrings.delete,
      confirmColor: AppColorTokens.of(context).danger,
    );
    if (confirmed == true && mounted) {
      context.read<SupportCubit>().removeFaq(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocConsumer<SupportCubit, SupportState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus ||
          prev.successMessage != curr.successMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.actionStatus == SupportStatus.success &&
            state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage ?? ''),
              backgroundColor: AppColorTokens.of(context).success,
            ),
          );
        } else if (state.actionStatus == SupportStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? ''),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SingleChildScrollView(
            padding: EdgeInsets.all(24.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KazmoPageHeader(
                  title: AppStrings.faqManagement,
                  subtitle: AppStrings.faqManagementSubtitle,
                  actions: [
                    AppButton(
                      text: AppStrings.addFaq,
                      variant: AppButtonVariant.primary,
                      icon: Icons.add_rounded,
                      onPressed: () => _openFaqDialog(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                KazmoStatStrip(
                  tiles: [
                    KazmoStatTile(
                      label: AppStrings.faqsTitle,
                      value: '${state.faqs.length}',
                      icon: Icons.quiz_outlined,
                      accentColor: AppColorTokens.of(context).accentInk,
                    ),
                    KazmoStatTile(
                      label: AppStrings.active,
                      value: '${state.faqs.where((f) => f.isActive).length}',
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: AppColorTokens.of(context).success,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (state.status == SupportStatus.loading && state.faqs.isEmpty)
                  Center(
                    child: CircularProgressIndicator(color: AppColorTokens.of(context).accentInk),
                  )
                else if (state.faqs.isEmpty)
                  SectionContainer(
                    title: AppStrings.faqTable,
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.r),
                          child: Column(
                            children: [
                              Icon(
                                Icons.help_outline,
                                color: AppColorTokens.of(context).inkMuted,
                                size: 48.r,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                AppStrings.noDataFound,
                                style: TextStyle(
                                  color: AppColorTokens.of(context).ink2,
                                  fontSize: 16.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  SectionContainer(
                    title: '${AppStrings.faqTable} (${state.faqs.length})',
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Table(
                          border: TableBorder.all(
                            color: AppColorTokens.of(context).border,
                            width: 1,
                          ),
                          columnWidths: const {
                            0: FlexColumnWidth(3.0),
                            1: FlexColumnWidth(3.0),
                            2: FlexColumnWidth(1.0),
                            3: FlexColumnWidth(1.0),
                            4: FlexColumnWidth(1.0),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(
                                color: AppColorTokens.of(context).canvas,
                              ),
                              children: [
                                _buildHeaderCell(AppStrings.questionAr),
                                _buildHeaderCell(AppStrings.questionEn),
                                _buildHeaderCell(AppStrings.sortOrderPriority),
                                _buildHeaderCell(AppStrings.status),
                                _buildHeaderCell(AppStrings.actions),
                              ],
                            ),
                            ...state.faqs.map((faq) {
                              return TableRow(
                                children: [
                                  _buildDataCell(faq.questionAr),
                                  _buildDataCell(faq.questionEn),
                                  _buildDataCell(faq.sortOrder.toString()),
                                  TableCell(
                                    verticalAlignment:
                                        TableCellVerticalAlignment.middle,
                                    child: Padding(
                                      padding: EdgeInsets.all(8.r),
                                      child: faq.isActive
                                          ? StatusBadge.success(
                                              AppStrings.active,
                                            )
                                          : StatusBadge.neutral(
                                              AppStrings.inactive,
                                            ),
                                    ),
                                  ),
                                  TableCell(
                                    verticalAlignment:
                                        TableCellVerticalAlignment.middle,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            color: AppColorTokens.of(context).accentInk,
                                          ),
                                          onPressed: () => _openFaqDialog(faq),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.delete_outline,
                                            color: AppColorTokens.of(context).danger,
                                          ),
                                          onPressed: () =>
                                              _confirmDelete(faq.id),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: EdgeInsets.all(12.r),
      child: Text(
        text,
        style: TextStyle(
          color: AppColorTokens.of(context).accentInk,
          fontWeight: FontWeight.bold,
          fontSize: 13.sp,
        ),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Padding(
      padding: EdgeInsets.all(12.r),
      child: Text(
        text,
        style: TextStyle(color: AppColorTokens.of(context).ink, fontSize: 13.sp),
      ),
    );
  }
}
