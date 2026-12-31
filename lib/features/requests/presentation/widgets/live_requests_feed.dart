import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/live_requests_empty_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/live_requests_filter_bar.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/request_card.dart';

/// Premium Responsive Live Operations Requests Feed handling all client mobile request types.
class LiveRequestsFeed extends StatelessWidget {
  const LiveRequestsFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.requests != curr.requests ||
          prev.filter != curr.filter,
      builder: (context, state) {
        final requests = state.filteredRequests;
        final unreadCount = state.unreadCount;

        return Material(
          color: AppColorTokens.of(context).surface,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacingTokens.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.status == ClientRequestsStatus.loading &&
                    requests.isEmpty)
                  const LinearProgressIndicator(),
                LiveRequestsFilterBar(
                  currentFilter: state.filter,
                  requests: state.requests,
                  unreadCount: unreadCount,
                ),
                const SizedBox(height: AppSpacingTokens.s12),

                Expanded(
                  child:
                      state.status == ClientRequestsStatus.failure &&
                          requests.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(AppStrings.requestsLoadFailed),
                              AppButton(
                                text: AppStrings.retry,
                                onPressed: context
                                    .read<ClientRequestsCubit>()
                                    .retryRequests,
                              ),
                            ],
                          ),
                        )
                      : requests.isEmpty &&
                            state.status == ClientRequestsStatus.loading
                      ? const SizedBox.shrink()
                      : requests.isEmpty
                      ? const Center(child: LiveRequestsEmptyState())
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double totalWidth = constraints.maxWidth;
                              int columns = 1;
                              if (totalWidth >= 1100) {
                                columns = 3;
                              } else if (totalWidth >= 600) {
                                columns = 2;
                              }

                              final double cardWidth =
                                  (totalWidth -
                                      ((columns - 1) * AppSpacingTokens.s12)) /
                                  columns;

                              return Wrap(
                                spacing: AppSpacingTokens.s12,
                                runSpacing: AppSpacingTokens.s12,
                                children: requests.toList().asMap().entries.map(
                                  (entry) {
                                    final index = entry.key;
                                    final request = entry.value;

                                    return SizedBox(
                                      key: ValueKey('${request.id}_$index'),
                                      width: cardWidth,
                                      child: RequestCard(request: request),
                                    );
                                  },
                                ).toList(),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
