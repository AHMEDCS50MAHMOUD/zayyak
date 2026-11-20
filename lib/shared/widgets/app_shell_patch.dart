// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add realtime notification listener to AppShell
// File: lib/shared/widgets/app_shell.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. Add imports:
//    import 'package:zayyak/features/notifications/presentation/providers/notifications_providers.dart';
//    import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
//    import 'package:zayyak/features/notifications/presentation/widgets/notification_toast.dart';
//
// 2. Change class AppShell extends ConsumerWidget
//    → class AppShell extends ConsumerStatefulWidget
//
// 3. Add State class:
//    class _AppShellState extends ConsumerState<AppShell> {
//      @override
//      Widget build(BuildContext context) {
//        // Real-time toast listener
//        ref.listen<AsyncValue<AppNotification>>(
//          newNotificationStreamProvider,
//          (previous, next) {
//            next.whenData((n) {
//              if (!n.isRead) {
//                showNotificationToast(context, n);
//                ref.invalidate(notificationsProvider);
//              }
//            });
//          },
//        );
//        ...
//      }
//    }
//
// 4. In the bottom nav actions row, add const NotificationBell() as an action:
//    Replace the cart IconButton in the AppBar or add beside it:
//    const NotificationBell(),
//
// ─────────────────────────────────────────────────────────────────────────────
