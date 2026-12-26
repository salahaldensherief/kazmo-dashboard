part of 'lounge_setup_view.dart';

extension _LoungeSetupContent on _LoungeSetupViewState {
  Widget _buildScaffold(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: MultiBlocListener(
        listeners: [
          BlocListener<OnboardingCubit, OnboardingState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) async {
              if (state.status == OnboardingStatus.restored) {
                _restoreFields(state);
              }
              if (state.status == OnboardingStatus.completed) {
                if (context.mounted) {
                  context.read<LoginCubit>().checkInitialAuth();
                }
              } else if (state.status == OnboardingStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: AppText.body(
                      state.errorMessage ?? AppStrings.actionFailed,
                      color: tokens.onAccent,
                    ),
                    backgroundColor: tokens.danger,
                  ),
                );
              }
            },
          ),
          BlocListener<KycCubit, KycState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              if (state.status == KycStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: AppText.body(
                      '${AppStrings.error}: ${state.errorMessage ?? AppStrings.actionFailed}',
                      color: tokens.onAccent,
                    ),
                    backgroundColor: tokens.danger,
                  ),
                );
              }
            },
          ),
        ],
        child: SafeArea(
          child: Center(
            child: Container(
              width: math.min(820, MediaQuery.sizeOf(context).width - 32),
              height: math.max(
                0,
                MediaQuery.sizeOf(context).height -
                    MediaQuery.viewInsetsOf(context).bottom -
                    MediaQuery.paddingOf(context).top -
                    MediaQuery.paddingOf(context).bottom -
                    32,
              ),
              margin: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s24),
              decoration: BoxDecoration(
                color: tokens.surface,
                borderRadius: AppRadiusTokens.dialogBorderRadius,
                border: Border.all(color: tokens.border),
              ),
              child: BlocBuilder<OnboardingCubit, OnboardingState>(
                buildWhen: (previous, current) =>
                    previous.currentStep != current.currentStep ||
                    previous.status != current.status ||
                    previous.reviewNotes != current.reviewNotes,
                builder: (context, state) {
                  final currentStep = state.currentStep;
                  final reviewNotes = state.reviewNotes;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: AbsorbPointer(
                            absorbing:
                                _isSubmitting ||
                                state.status == OnboardingStatus.loading,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(currentStep),
                                if (reviewNotes != null &&
                                    reviewNotes.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsetsDirectional.only(
                                      top: AppSpacingTokens.s16,
                                    ),
                                    padding: const EdgeInsetsDirectional.all(
                                      AppSpacingTokens.s12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tokens.warningSoft,
                                      borderRadius:
                                          AppRadiusTokens.controlBorderRadius,
                                      border: Border.all(
                                        color: tokens.warning.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.feedback_outlined,
                                          size: 18,
                                          color: tokens.warning,
                                        ),
                                        const SizedBox(
                                          width: AppSpacingTokens.s8,
                                        ),
                                        Expanded(
                                          child: Text(
                                            reviewNotes,
                                            style: AppTypographyTokens.body(
                                              color: tokens.warning,
                                              isArabic: isArabic,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: AppSpacingTokens.s16),
                                _buildProgressIndicator(currentStep),
                                const SizedBox(height: AppSpacingTokens.s24),
                                _buildStepContent(currentStep),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacingTokens.s16),
                      Divider(color: tokens.border, height: 1),
                      const SizedBox(height: AppSpacingTokens.s16),
                      _buildActions(currentStep),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
