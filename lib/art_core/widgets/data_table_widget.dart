import 'package:flutter/material.dart';
import '../theme/app_color_tokens.dart';
import 'app_text.dart';
import '../theme/app_component_tokens.dart';
import '../theme/app_spacing_tokens.dart';
import '../theme/app_typography_tokens.dart';
import '../theme/app_radius_tokens.dart';

class DataTableWidget extends StatelessWidget {
  final List<String> columns;
  final List<DataRow> rows;
  final Widget Function(BuildContext context, int index)? mobileCardBuilder;

  const DataTableWidget({
    super.key,
    required this.columns,
    required this.rows,
    this.mobileCardBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (availableWidth >= AppComponentTokens.desktopTableWidth * scale ||
            rows.isEmpty) {
          return _DesktopDataTable(columns: columns, rows: rows);
        }

        final twoColumns =
            availableWidth >=
            2 * AppComponentTokens.tableCardWidth * scale +
                AppSpacingTokens.s12;
        final cardWidth = twoColumns
            ? (availableWidth - AppSpacingTokens.s12) / 2
            : availableWidth;
        return Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s12,
          children: [
            for (var index = 0; index < rows.length; index++)
              SizedBox(
                width: cardWidth,
                child:
                    mobileCardBuilder?.call(context, index) ??
                    _buildDefaultCard(context, index, cardWidth, scale),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDefaultCard(
    BuildContext context,
    int index,
    double width,
    double scale,
  ) {
    final colors = AppColorTokens.of(context);
    final row = rows[index];
    final ar = Directionality.of(context) == TextDirection.rtl;
    final stacked =
        width - 2 * AppSpacingTokens.s16 <
        AppComponentTokens.inlineCellWidth * scale;
    final labelStyle = AppTypographyTokens.label(
      color: colors.ink2,
      isArabic: ar,
    );
    final valueStyle = AppTypographyTokens.body(
      color: colors.ink,
      isArabic: ar,
    ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final cellCount = row.cells.length < columns.length
        ? row.cells.length
        : columns.length;

    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(columns.first, style: labelStyle),
          const SizedBox(height: AppSpacingTokens.s4),
          DefaultTextStyle.merge(
            style: AppTypographyTokens.bodyStrong(
              color: colors.ink,
              isArabic: ar,
            ).copyWith(fontFeatures: valueStyle.fontFeatures),
            child: row.cells.first.child,
          ),
          if (cellCount > 1) ...[
            Divider(color: colors.border, height: AppSpacingTokens.s24),
            for (var i = 1; i < cellCount; i++)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  bottom: i == cellCount - 1 ? 0 : AppSpacingTokens.s12,
                ),
                child: _CardField(
                  label: AppText(columns[i], style: labelStyle),
                  value: DefaultTextStyle.merge(
                    style: valueStyle,
                    child: row.cells[i].child,
                  ),
                  stacked: stacked,
                ),
              ),
          ],
        ],
      ),
    );
    final select = row.onSelectChanged;
    if (select == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        onTap: () => select(true),
        child: card,
      ),
    );
  }
}

class _CardField extends StatelessWidget {
  const _CardField({
    required this.label,
    required this.value,
    required this.stacked,
  });
  final Widget label;
  final Widget value;
  final bool stacked;
  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacingTokens.s4,
        children: [label, value],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacingTokens.s12,
      children: [
        Expanded(flex: 2, child: label),
        Expanded(
          flex: 3,
          child: Align(alignment: AlignmentDirectional.centerEnd, child: value),
        ),
      ],
    );
  }
}

class _DesktopDataTable extends StatefulWidget {
  final List<String> columns;
  final List<DataRow> rows;

  const _DesktopDataTable({required this.columns, required this.rows});

  @override
  State<_DesktopDataTable> createState() => _DesktopDataTableState();
}

class _DesktopDataTableState extends State<_DesktopDataTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadiusTokens.card),
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: colors.border),
            child: Scrollbar(
              controller: _horizontalController,
              thumbVisibility: true,
              trackVisibility: true,
              interactive: true,
              child: SingleChildScrollView(
                controller: _horizontalController,
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: availableWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(
                      colors.surfaceSunken,
                    ),
                    dataRowColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.hovered)) {
                        return colors.accent.withValues(
                          alpha: colors.isDark ? 0.08 : 0.05,
                        );
                      }
                      return Colors.transparent;
                    }),
                    dividerThickness: 0.7,
                    horizontalMargin: AppSpacingTokens.s16,
                    columnSpacing: AppSpacingTokens.s24,
                    headingRowHeight: AppComponentTokens.tableHeaderHeight,
                    dataRowMinHeight: AppComponentTokens.tableRowStandardHeight,
                    dataRowMaxHeight: AppComponentTokens.tableRowMaxHeight,
                    dataTextStyle:
                        AppTypographyTokens.body(
                          color: colors.ink,
                          isArabic:
                              Directionality.of(context) == TextDirection.rtl,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                    columns: widget.columns
                        .map(
                          (col) => DataColumn(
                            label: AppText(
                              col,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.label(
                                color: colors.ink2,
                                isArabic:
                                    Directionality.of(context) ==
                                    TextDirection.rtl,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    rows: widget.rows,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
