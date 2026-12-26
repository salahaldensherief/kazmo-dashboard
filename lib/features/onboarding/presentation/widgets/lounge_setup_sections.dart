part of 'lounge_setup_view.dart';

extension _LoungeSetupSections on _LoungeSetupViewState {
  Widget _buildHeader(int currentStep) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          child: Image.asset(
            AssetsManager.logo,
            width: 44,
            height: 44,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.sports_esports_rounded,
              color: tokens.accentInk,
              size: 32,
            ),
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.loungeSetupWelcome,
                style: AppTypographyTokens.heading(
                  color: tokens.ink,
                  isArabic: isArabic,
                ).copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              Text(
                AppStrings.loungeSetupSubtitle,
                style: AppTypographyTokens.body(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s8),
        KazmoTag(
          label: '${currentStep + 1} / $_totalSteps',
          tone: KazmoTone.accent,
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(int currentStep) {
    final tokens = AppColorTokens.of(context);
    return Row(
      children: List.generate(_totalSteps, (index) {
        final isActive = index <= currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 6,
            margin: const EdgeInsetsDirectional.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: isActive ? tokens.accent : tokens.border,
              borderRadius: AppRadiusTokens.pillBorderRadius,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStepContent(int currentStep) {
    final admin = context.read<LoginCubit>().state.user;
    final loungeId = admin?.loungeId ?? 'temp-id';
    final cubit = context.read<OnboardingCubit>();

    switch (currentStep) {
      case 0:
        return VenueTypeStep(
          isChain: _isChain,
          onTypeChanged: (val) {
            _changeVenueType(val);
            _onFieldChanged();
          },
          brandNameController: _brandNameController,
          branchesCountController: _branchesCountController,
          branchNameController: _branchNameController,
        );
      case 1:
        return BasicInfoStep(
          nameController: _nameController,
          nameEnController: _nameEnController,
          descriptionController: _descriptionController,
          descriptionEnController: _descriptionEnController,
          contactPhoneController: _contactPhoneController,
          initialMainImageUrl: cubit.state.lounge?.imageUrl,
          onMainImageSelected: (bytes, name) {
            _mainImageBytes = bytes;
            _mainImageName = name;
          },
          onGallerySelected: (images) {
            _galleryImages = images;
          },
        );
      case 2:
        return LocationStep(
          cityController: _cityController,
          addressController: _addressController,
          initialLatitude: cubit.state.draft.lat,
          initialLongitude: cubit.state.draft.lng,
          onCoordinatesDetected: (lat, lng) {
            cubit.saveDraft(
              cubit.state.draft.copyWith(
                lat: lat,
                lng: lng,
                clearCoordinates: lat == null || lng == null,
              ),
            );
          },
        );
      case 3:
        return OperatingHoursStep(
          opensAtController: _opensAtController,
          closesAtController: _closesAtController,
        );
      case 4:
        return AssetsStep(loungeId: loungeId);
      case 5:
        return MarketplaceStep(loungeId: loungeId);
      case 6:
        return PaymentDestinationStep(
          walletPhoneController: _walletPhoneController,
          instapayAccountController: _instapayAccountController,
        );
      case 7:
        return KycStep(
          onIdCardSelected: (bytes, name) {
            _idCardBytes = bytes;
            _idCardName = name;
          },
          onBusinessDocSelected: (bytes, name) {
            _businessDocBytes = bytes;
            _businessDocName = name;
          },
        );
      case 8:
        return OnboardingReviewSummary(
          state: cubit.state,
          ownerName: admin?.name ?? '',
          ownerEmail: admin?.email ?? '',
          hasMainImage:
              _mainImageBytes?.isNotEmpty == true ||
              cubit.state.lounge?.imageUrl.isNotEmpty == true,
          hasIdentity: _idCardBytes?.isNotEmpty == true,
          hasBusinessDocument: _businessDocBytes?.isNotEmpty == true,
          confirmed: _reviewConfirmed,
          onConfirmed: _confirmReview,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildActions(int currentStep) {
    final onboardingCubit = context.read<OnboardingCubit>();
    final kycCubit = context.read<KycCubit>();

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      bloc: onboardingCubit,
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, onboardingState) {
        return BlocBuilder<KycCubit, KycState>(
          bloc: kycCubit,
          buildWhen: (previous, current) => previous.status != current.status,
          builder: (context, kycState) {
            final isLoading =
                onboardingState.status == OnboardingStatus.loading ||
                kycState.status == KycStatus.loading;

            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacingTokens.s12,
              runSpacing: AppSpacingTokens.s12,
              children: [
                if (kycState.status == KycStatus.failure)
                  AppButton(
                    text: 'kyc_pending.refresh'.tr(),
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.text,
                    onPressed: () =>
                        context.read<LoginCubit>().checkInitialAuth(),
                  ),
                if (currentStep > 0)
                  AppButton(
                    text: AppStrings.back,
                    variant: AppButtonVariant.outlined,
                    onPressed: _onPrevious,
                  )
                else
                  const SizedBox.shrink(),
                AppButton(
                  text: currentStep == _totalSteps - 1
                      ? 'onboarding_review.submit'.tr()
                      : AppStrings.next,
                  icon: currentStep == _totalSteps - 1
                      ? Icons.send_rounded
                      : Icons.arrow_forward_rounded,
                  isLoading: isLoading,
                  variant: AppButtonVariant.primary,
                  onPressed: () => _onNext(currentStep),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
