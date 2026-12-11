import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/notifications/domain/entities/notification.dart';
import 'package:zayyak/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: AppColors.cream,
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(markAllReadUseCaseProvider)(const NoParams());
              ref.invalidate(notificationsProvider);
            },
            child: const Text(
              'قراءة الكل',
              style: TextStyle(
                fontFamily: AppFonts.family,
                color: AppColors.taupe,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      body: notifications.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.taupe)),
        error: (e, _) => EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'تعذر التحميل',
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'لا توجد إشعارات',
              subtitle: 'ستظهر هنا إشعارات طلباتك وحالتها',
            );
          }
          return RefreshIndicator(
            color: AppColors.taupe,
            onRefresh: () async {
              ref.invalidate(notificationsProvider);
              await ref.read(notificationsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = items[index];
                return _NotifTile(
                  notification: n,
                  onTap: () async {
                    if (!n.isRead) {
                      await ref
                          .read(notificationsRepositoryProvider)
                          .markRead(n.id);
                      ref.invalidate(notificationsProvider);
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  const _NotifTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: isUnread
            ? AppColors.taupe.withValues(alpha: 0.05)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (isUnread ? AppColors.taupe : AppColors.mutedText)
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  notification.type.icon,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 14,
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: const BoxDecoration(
                            color: AppColors.taupe,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      color: AppColors.mutedText,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDateTime(notification.createdAt),
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 10,
                      color: AppColors.lightText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
