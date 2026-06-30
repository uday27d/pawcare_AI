import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants.dart';
import 'data/api_service.dart';
import 'presentation/router/app_router.dart';

class AuthNotifier extends ChangeNotifier {
  bool _isLoggedIn;
  AuthNotifier(this._isLoggedIn);

  bool get isLoggedIn => _isLoggedIn;

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService().init();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');
  runApp(PawCareApp(isLoggedIn: token != null));
}

class PawCareApp extends StatefulWidget {
  final bool isLoggedIn;
  const PawCareApp({super.key, required this.isLoggedIn});

  @override
  State<PawCareApp> createState() => _PawCareAppState();
}

class _PawCareAppState extends State<PawCareApp> {
  late final AuthNotifier _authNotifier;

  @override
  void initState() {
    super.initState();
    _authNotifier = AuthNotifier(widget.isLoggedIn);
  }

  @override
  void dispose() {
    _authNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router(_authNotifier),
    );
  }
}