// ─────────────────────────────────────────────────────────────────────────────
// PATCH — add to app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New imports:
//    import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
//    import 'package:zayyak/features/addresses/presentation/screens/address_form_screen.dart';
//    import 'package:zayyak/features/addresses/presentation/screens/addresses_screen.dart';
//
// 2. New constants in AppRoutes:
//    static const addresses   = '/addresses';
//    static const addressForm = '/addresses/form';
//
// 3. New routes inside the ShellRoute (so bottom nav stays):
//    GoRoute(
//      path: AppRoutes.addresses,
//      builder: (context, state) => const AddressesScreen(),
//    ),
//    GoRoute(
//      path: AppRoutes.addressForm,
//      builder: (context, state) =>
//          AddressFormScreen(address: state.extra as CustomerAddress?),
//    ),
//
// ─────────────────────────────────────────────────────────────────────────────
