import 'package:flutter/material.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/widgets/shimmer_loading.dart';

class JoinRequestsShimmer extends StatelessWidget {
  const JoinRequestsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacingTokens.s12),
      itemBuilder: (_, _) => ShimmerLoading.rounded(
        width: double.infinity,
        height: 120,
      ),
    );
  }
}
