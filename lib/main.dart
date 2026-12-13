import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/collection_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'services/collection_store.dart';
import 'theme.dart';
import 'widgets/content_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final (auth, setupMessage) = await _initializeAuth();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(preferences),
      child: LivingSpacesApp(auth: auth, setupMessage: setupMessage),
    ),
  );
}

Future<(FirebaseAuth?, String?)> _initializeAuth() async {
  const useLocalAuth =
      kDebugMode && bool.fromEnvironment('USE_FIREBASE_AUTH_EMULATOR');
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  if (!useLocalAuth &&
      [apiKey, appId, senderId, projectId].any((value) => value.isEmpty)) {
    return (null, 'Hubungkan proyek Firebase untuk masuk atau mendaftar.');
  }
  try {
    if (useLocalAuth) {
      final demoApp = await Firebase.initializeApp(
        demoProjectId: 'demo-living-spaces',
      );
      final auth = FirebaseAuth.instanceFor(app: demoApp);
      await auth.useAuthEmulator('10.0.2.2', 9099);
      return (auth, null);
    }
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
      ),
    );
    return (FirebaseAuth.instance, null);
  } on FirebaseException {
    return (
      null,
      'Firebase gagal diinisialisasi. Periksa konfigurasi aplikasi.',
    );
  }
}

class LivingSpacesApp extends StatelessWidget {
  const LivingSpacesApp({super.key, required this.auth, this.setupMessage});

  final FirebaseAuth? auth;
  final String? setupMessage;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Living Spaces',
    debugShowCheckedModeBanner: false,
    theme: livingSpacesTheme(Brightness.light),
    darkTheme: livingSpacesTheme(Brightness.dark),
    themeMode: context.watch<ThemeProvider>().mode,
    home: auth == null
        ? AuthScreen(auth: null, setupMessage: setupMessage)
        : AuthGate(auth: auth!),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.auth});

  final FirebaseAuth auth;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Stream<User?> _session = widget.auth.authStateChanges();
  final _store = SqliteCollectionStore();

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _session,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: SafeArea(
            child: ContentMessage(
              'Sesi gagal dimuat.',
              onRetry: () =>
                  setState(() => _session = widget.auth.authStateChanges()),
            ),
          ),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return AuthScreen(auth: widget.auth);
      return _AccountSession(
        key: ValueKey(user.uid),
        uid: user.uid,
        email: user.email,
        store: _store,
        signOut: widget.auth.signOut,
      );
    },
  );
}

class _AccountSession extends StatefulWidget {
  const _AccountSession({
    super.key,
    required this.uid,
    required this.email,
    required this.store,
    required this.signOut,
  });

  final String uid;
  final String? email;
  final CollectionStore store;
  final Future<void> Function() signOut;

  @override
  State<_AccountSession> createState() => _AccountSessionState();
}

class _AccountSessionState extends State<_AccountSession> {
  final _navigator = GlobalKey<NavigatorState>();
  final _heroController = MaterialApp.createMaterialHeroController();

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => CollectionProvider(widget.store, widget.uid)..load(),
    child: ScaffoldMessenger(
      child: NavigatorPopHandler<Object?>(
        onPopWithResult: (result) => _navigator.currentState!.pop(result),
        child: HeroControllerScope(
          controller: _heroController,
          child: Navigator(
            key: _navigator,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) =>
                  MainShell(onSignOut: widget.signOut, email: widget.email),
            ),
          ),
        ),
      ),
    ),
  );
}
