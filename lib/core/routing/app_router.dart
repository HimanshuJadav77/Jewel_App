import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';

// Screen Imports
import 'package:bhagwatiadmin/features/authentication/screens/splash_screen.dart';
import 'package:bhagwatiadmin/features/authentication/screens/login_screen.dart';
import 'package:bhagwatiadmin/features/authentication/screens/change_password_screen.dart';
import 'package:bhagwatiadmin/features/dashboard/screens/dashboard_screen.dart';
import 'package:bhagwatiadmin/features/dashboard/screens/dashboard_home.dart';
import 'package:bhagwatiadmin/features/client/screens/client_data_screen.dart';
import 'package:bhagwatiadmin/features/client/screens/client_entry_screen.dart';
import 'package:bhagwatiadmin/features/inspection/screens/inspection_issue_screen.dart';
import 'package:bhagwatiadmin/features/inspection/screens/inspection_receive_screen.dart';
import 'package:bhagwatiadmin/features/lot/screens/lot_form_screen.dart';
import 'package:bhagwatiadmin/features/lot/screens/lot_list_detail_screen.dart';
import 'package:bhagwatiadmin/features/lot/screens/tag_modification_screen.dart';
import 'package:bhagwatiadmin/features/stock/screens/stock_change_counter_main_screen.dart';
import 'package:bhagwatiadmin/features/stock/screens/stock_status_screen.dart';
import 'package:bhagwatiadmin/features/system/screens/system_module_screen.dart';

// Master Data Screens
import 'package:bhagwatiadmin/features/master/category/screens/category_master_screen.dart';
import 'package:bhagwatiadmin/features/master/city/screens/city_master_screen.dart';
import 'package:bhagwatiadmin/features/master/design/screens/design_master_screen.dart';
import 'package:bhagwatiadmin/features/master/karat/screens/karat_master_screen.dart';
import 'package:bhagwatiadmin/features/master/polish_color/screens/polish_color_master_screen.dart';
import 'package:bhagwatiadmin/features/master/product_name/screens/product_name_master_screen.dart';
import 'package:bhagwatiadmin/features/master/product_type/screens/product_type_master_screen.dart';
import 'package:bhagwatiadmin/features/master/size/screens/size_master_screen.dart';
import 'package:bhagwatiadmin/features/master/stock_counter/screens/stock_counter_master_screen.dart';
import 'package:bhagwatiadmin/features/master/stone_color/screens/stone_color_master_screen.dart';
import 'package:bhagwatiadmin/features/master/sub_product/screens/sub_product_master_screen.dart';

/// Central Declarative GoRouter configuration with Auth Guards and Route Restoration
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: false,
  redirect: (BuildContext context, GoRouterState state) async {
    final authRepo = AuthRepositoryImpl();
    final bool loggedIn = await authRepo.isLoggedIn();
    final String location = state.matchedLocation;

    final bool isSplashing = location == '/splash';
    final bool isLoggingIn = location == '/login';

    if (!loggedIn && !isLoggingIn && !isSplashing) {
      return '/login';
    }

    if (loggedIn && (isLoggingIn || isSplashing)) {
      final savedRoute = await SharedPreferenceService().getString('last_visited_route');
      if (savedRoute != null && savedRoute.isNotEmpty && savedRoute != '/login' && savedRoute != '/splash') {
        return savedRoute;
      }
      return '/dashboard';
    }

    // Persist active route for restoration
    if (loggedIn && !isLoggingIn && !isSplashing) {
      await SharedPreferenceService().saveString('last_visited_route', location);
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    // Application Shell & Primary Module Routes
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const Dash(initialSubPage: DashboardHome()),
    ),
    GoRoute(
      path: '/master/product-name',
      builder: (context, state) => const Dash(initialSubPage: ProductNameMaster()),
    ),
    GoRoute(
      path: '/master/sub-product',
      builder: (context, state) => const Dash(initialSubPage: SubProductMaster()),
    ),
    GoRoute(
      path: '/master/product-type',
      builder: (context, state) => const Dash(initialSubPage: ProductTypePage()),
    ),
    GoRoute(
      path: '/master/category',
      builder: (context, state) => const Dash(initialSubPage: CategoryMasterPage()),
    ),
    GoRoute(
      path: '/master/stock-counter',
      builder: (context, state) => const Dash(initialSubPage: StockCounterPage()),
    ),
    GoRoute(
      path: '/master/polish-color',
      builder: (context, state) => const Dash(initialSubPage: PolishColorPage()),
    ),
    GoRoute(
      path: '/master/stone-color',
      builder: (context, state) => const Dash(initialSubPage: StoneColorPage()),
    ),
    GoRoute(
      path: '/master/city',
      builder: (context, state) => const Dash(initialSubPage: CityMasterPage()),
    ),
    GoRoute(
      path: '/master/size',
      builder: (context, state) => const Dash(initialSubPage: SizePage()),
    ),
    GoRoute(
      path: '/master/karat',
      builder: (context, state) => const Dash(initialSubPage: KaratMasterPage()),
    ),
    GoRoute(
      path: '/master/design',
      builder: (context, state) => const Dash(initialSubPage: DesignMasterPage()),
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) => const Dash(initialSubPage: ViewCustomersPage()),
    ),
    GoRoute(
      path: '/lot',
      builder: (context, state) => Dash(initialSubPage: LotListDetail(onNavigate: (p0) {})),
    ),
    GoRoute(
      path: '/stock/status',
      builder: (context, state) => Dash(initialSubPage: StockStatus()),
    ),
    GoRoute(
      path: '/inspection/issue',
      builder: (context, state) => const Dash(initialSubPage: Inspection()),
    ),
    GoRoute(
      path: '/system',
      builder: (context, state) => const Dash(initialSubPage: SystemModuleScreen()),
    ),

    // Dedicated Workflow Routes
    GoRoute(
      path: '/customers/new',
      builder: (context, state) => const CustomerDetailsPage(),
    ),
    GoRoute(
      path: '/lot/new',
      builder: (context, state) => const LotForm(),
    ),
    GoRoute(
      path: '/lot/tag-modification',
      builder: (context, state) => const tag_modification(),
    ),
    GoRoute(
      path: '/stock/counter-change',
      builder: (context, state) => const StockChangeCounter(),
    ),
    GoRoute(
      path: '/inspection/receive',
      builder: (context, state) => const InspectionReceive(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ChangePasswordScreen(),
    ),
  ],
);
