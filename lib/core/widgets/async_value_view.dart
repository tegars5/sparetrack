import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sparetrack/core/errors/error_mapper.dart';
import 'package:sparetrack/core/widgets/empty_state.dart';
import 'package:sparetrack/core/widgets/error_state.dart';

/// Pembungkus standar untuk 4 kondisi wajib PRD 5:
/// loading, kosong, error (dengan tombol coba lagi), dan berisi data.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.dataBuilder,
    required this.onRetry,
    super.key,
    this.isEmpty,
    this.emptyTitle = 'Belum ada data',
    this.emptySubtitle,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) dataBuilder;
  final VoidCallback onRetry;
  final bool Function(T data)? isEmpty;
  final String emptyTitle;
  final String? emptySubtitle;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          ErrorState(failure: mapError(error), onRetry: onRetry),
      data: (data) {
        if (isEmpty != null && isEmpty!(data)) {
          return EmptyState(
            title: emptyTitle,
            subtitle: emptySubtitle,
            icon: emptyIcon,
            actionLabel: emptyActionLabel,
            onAction: onEmptyAction,
          );
        }
        return dataBuilder(context, data);
      },
    );
  }
}
