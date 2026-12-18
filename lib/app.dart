import 'package:flutter/material.dart';

import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/dashboard/presentation/history_screen.dart';
import 'features/settings/data/budget_repository.dart';
import 'features/settings/data/profile_repository.dart';
import 'features/settings/presentation/profile_entry_gate.dart';
import 'features/settings/presentation/profile_screen.dart';
import 'features/subscriptions/presentation/detail_screen.dart';
import 'features/subscriptions/presentation/subscription_form_screen.dart';
import 'features/subscriptions/models/subscription.dart';
import 'routes/app_routes.dart';

class SubCutApp extends StatelessWidget {
  const SubCutApp({
    this.profileRepository,
    this.budgetRepository,
    super.key,
  });

  final ProfileRepository? profileRepository;
  final BudgetRepository? budgetRepository;

  @override
  Widget build(BuildContext context) {
    final repository = profileRepository ?? ProfileRepository();
    final budget = budgetRepository ?? BudgetRepository();
    return MaterialApp(
      title: 'SubCut',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff176b87),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xfff7fafb),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xfff7fafb),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            side: BorderSide(color: Color(0xffe5eef0)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffdce8eb)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffdce8eb)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xff176b87), width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        useMaterial3: true,
      ),
      home: ProfileEntryGate(
        repository: repository,
        budgetRepository: budget,
      ),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.dashboard:
            return MaterialPageRoute(
              builder: (_) => DashboardScreen(
                budgetRepository: budget,
                profileRepository: repository,
              ),
            );
          case AppRoutes.profile:
            return MaterialPageRoute(
              builder: (_) => ProfileScreen(
                repository: repository,
                budgetRepository: budget,
              ),
            );
          case AppRoutes.detail:
            final subscription = settings.arguments as Subscription;
            return MaterialPageRoute(
              builder: (_) => DetailScreen(subscription: subscription),
            );
          case AppRoutes.subscriptionForm:
            return MaterialPageRoute(
              builder: (_) => SubscriptionFormScreen(
                subscription: settings.arguments as Subscription?,
                budgetRepository: budget,
              ),
            );
          case AppRoutes.history:
            return MaterialPageRoute(builder: (_) => const HistoryScreen());
          default:
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
        }
      },
    );
  }
}
