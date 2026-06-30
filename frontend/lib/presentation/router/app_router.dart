import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../main.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/pets/pets_screen.dart';
import '../screens/pets/add_pet_screen.dart';
import '../screens/pets/pet_detail_screen.dart';
import '../screens/assessment/symptom_screen.dart';
import '../screens/assessment/result_screen.dart';
import '../screens/scan/scan_screen.dart';
import '../screens/ai_chat/ai_chat_screen.dart';
import '../screens/clinics/clinics_screen.dart';
import '../screens/vaccinations/vaccination_screen.dart';
import '../screens/profile/profile_screen.dart';

class AppRouter {
  static GoRouter router(AuthNotifier authNotifier) => GoRouter(
        initialLocation: authNotifier.isLoggedIn ? '/home' : '/login',
        refreshListenable: authNotifier,
        redirect: (context, state) {
          final loggingIn = state.matchedLocation == '/login';
          final registering = state.matchedLocation == '/register';
          if (!authNotifier.isLoggedIn && !loggingIn && !registering) return '/login';
          if (authNotifier.isLoggedIn && loggingIn) return '/home';
          return null;
        },
        routes: [
          GoRoute(path: '/login', builder: (_, __) => LoginScreen(authNotifier: authNotifier)),
          GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
          ShellRoute(
            builder: (context, state, child) => MainShell(child: child, location: state.uri.toString()),
            routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
              GoRoute(path: '/pets', builder: (_, __) => const PetsScreen()),
              GoRoute(path: '/ai-chat', builder: (_, __) => const AiChatScreen()),
              GoRoute(path: '/clinics', builder: (_, __) => const ClinicsScreen()),
              GoRoute(path: '/profile', builder: (_, __) => ProfileScreen(authNotifier: authNotifier)),
            ],
          ),
          GoRoute(path: '/pets/add', builder: (_, __) => const AddPetScreen()),
          GoRoute(path: '/pets/:id', builder: (_, state) => PetDetailScreen(petId: int.parse(state.pathParameters['id']!))),
          GoRoute(path: '/assess/:petId', builder: (_, state) => SymptomScreen(petId: int.parse(state.pathParameters['petId']!))),
          GoRoute(path: '/result', builder: (_, state) => ResultScreen(result: state.extra as Map<String, dynamic>)),
          GoRoute(path: '/scan/:petId', builder: (_, state) => ScanScreen(petId: int.parse(state.pathParameters['petId']!))),
          GoRoute(path: '/vaccination/:petId', builder: (_, state) => VaccinationScreen(petId: int.parse(state.pathParameters['petId']!))),
        ],
      );
}

class MainShell extends StatefulWidget {
  final Widget child;
  final String location;
  const MainShell({super.key, required this.child, required this.location});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _tabs = ['/home', '/pets', '/ai-chat', '/clinics', '/profile'];
  static const _labels = ['Home', 'Pets', 'AI Chat', 'Clinics', 'Profile'];
  static const _icons = [
    Icons.home_rounded,
    Icons.pets_rounded,
    Icons.smart_toy_rounded,
    Icons.local_hospital_rounded,
    Icons.person_rounded,
  ];

  int get _currentIndex {
    for (int i = 0; i < _tabs.length; i++) {
      if (widget.location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex;
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2E7D32),
          border: Border(top: BorderSide(color: const Color(0xFF4CBB17), width: 0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 24, offset: const Offset(0, -6))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_tabs.length, (i) {
                final sel = idx == i;
                final color = const Color(0xFF4CBB17);
                return GestureDetector(
                  onTap: () => context.go(_tabs[i]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    padding: EdgeInsets.symmetric(horizontal: sel ? 16 : 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? color.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: sel ? Border.all(color: color.withOpacity(0.3)) : null,
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(_icons[i], color: sel ? color : const Color(0xFF90EE90), size: 22),
                      if (sel) ...[
                        const SizedBox(width: 6),
                        Text(_labels[i], style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ]),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}