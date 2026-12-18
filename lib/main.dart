import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

const Color red = Color(0xFFE50914);
const Color bg = Color(0xFF080808);
const Color panel = Color(0xFF191919);

class NexoCatalogApi {
  static const String baseUrl =
      'https://nexo-play-api.alexblogs49.workers.dev';

  static Map<String, dynamic>? _cachedCatalog;
  static Future<Map<String, dynamic>>? _loadingCatalog;

  static Future<Map<String, dynamic>> fetch({
    bool refresh = false,
  }) {
    if (refresh) _cachedCatalog = null;

    if (_cachedCatalog != null) {
      return Future.value(_cachedCatalog);
    }

    return _loadingCatalog ??= _downloadCatalog()
        .then((data) {
          _cachedCatalog = data;
          return data;
        })
        .whenComplete(() {
          _loadingCatalog = null;
        });
  }

  static Future<Map<String, dynamic>> _downloadCatalog() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Inicia sesión para consultar el catálogo.');
    }

    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw Exception('No se pudo obtener el token de Firebase.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/catalog'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 25));

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('El servidor devolvió una respuesta inválida.');
    }

    final data = Map<String, dynamic>.from(decoded);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['error']?.toString() ??
            'Error del catálogo (${response.statusCode}).',
      );
    }

    for (final key in ['movies', 'series', 'episodes', 'channels']) {
      if (data[key] is! List) {
        data[key] = <dynamic>[];
      }
    }

    return data;
  }
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: const FirebaseOptions(apiKey: "AIzaSyAyXpCB7hXnCoFX4o5LbMrJ6cpbav6bckQ", appId: "1:505831389729:android:8cf023a5eacc82abf9c160", messagingSenderId: "505831389729", projectId: "nexo-play-3842d", storageBucket: "nexo-play-3842d.firebasestorage.app"));
    runApp(const NexoPlayApp());
  } catch (e, stackTrace) {
    debugPrint('ERROR AL INICIAR FIREBASE: $e');
    debugPrintStack(stackTrace: stackTrace);
    runApp(StartupErrorApp(error: e.toString()));
  }
}

class StartupErrorApp extends StatelessWidget {
  final String error;
  const StartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'X',
                    style: TextStyle(
                      color: red,
                      fontSize: 75,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'NEXO PLAY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: red,
                    size: 55,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'NO SE PUDO INICIAR NEXO PLAY',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Ocurrió un problema al conectar con Firebase.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Comparte este mensaje de error para poder corregirlo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NexoPlayApp extends StatelessWidget {
  const NexoPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXO PLAY BETA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: red,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'X',
          style: TextStyle(
            color: red,
            fontSize: 38,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 4),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NEXO',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            Text(
              'PLAY',
              style: TextStyle(
                color: red,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: panel,
    ),
  );
}

String authError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Este correo ya está registrado.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña debe ser más segura.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'network-request-failed':
        return 'Revisa tu conexión a internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Inténtalo más tarde.';
      default:
        return error.message ?? 'No se pudo completar la operación.';
    }
  }
  return 'Ocurrió un error. Inténtalo nuevamente.';
}


Future<void> closeNexoSession(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);

  try {
    await FirebaseAuth.instance.signOut();

    // Limpiar todas las pantallas y volver al controlador de sesión.
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const AuthGate(),
      ),
      (route) => false,
    );
  } catch (e) {
    debugPrint('Error al cerrar Firebase: $e');
    return;
  }

  try {
    await GoogleSignIn().signOut();
  } catch (e) {
    debugPrint('Error al cerrar Google: $e');
  }
}

// CONTROL DE SESIÓN

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: red),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error de sesión:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        final isGoogleUser = user.providerData.any(
          (provider) => provider.providerId == 'google.com',
        );

        if (!isGoogleUser && !user.emailVerified) {
          return EmailVerificationScreen(
            email: user.email ?? '',
          );
        }

        return const ServerAccessGate();
      },
    );
  }
}




class ServerAccessGate extends StatefulWidget {
  const ServerAccessGate({super.key});

  @override
  State<ServerAccessGate> createState() => _ServerAccessGateState();
}

class _ServerAccessGateState extends State<ServerAccessGate> {
  bool loading = true;
  bool accessAllowed = false;
  bool trialActive = false;
  String? errorMessage;
  DateTime? trialEndsAt;
  List<Map<String, dynamic>> plans = [];

  static const String apiUrl =
      'https://nexo-play-api.alexblogs49.workers.dev';

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No hay una sesión iniciada.');
      }

      final token = await user.getIdToken();
      if (token == null || token.isEmpty) {
        throw Exception('No se pudo obtener el token.');
      }

      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$apiUrl/api/me'),
        headers: headers,
      ).timeout(const Duration(seconds: 20));

      final dynamic data = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          data is! Map ||
          data['access_allowed'] is! bool) {
        throw Exception('El servidor no pudo validar tu cuenta.');
      }

      DateTime? endDate;
      final rawEnd = data['trial_ends_at'];
      if (rawEnd is num && rawEnd > 0) {
        endDate = DateTime.fromMillisecondsSinceEpoch(
          (rawEnd * 1000).round(),
        );
      }

      List<Map<String, dynamic>> loadedPlans = [];
      try {
        final plansResponse = await http.get(
          Uri.parse('$apiUrl/api/plans'),
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 15));

        if (plansResponse.statusCode == 200) {
          final dynamic plansData = jsonDecode(plansResponse.body);
          if (plansData is Map && plansData['plans'] is List) {
            loadedPlans = (plansData['plans'] as List)
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList();
          }
        }
      } catch (_) {
        // La comprobación de acceso sigue siendo válida aunque falle la lista.
      }

      if (!mounted) return;

      setState(() {
        accessAllowed = data['access_allowed'] == true;
        trialActive = data['trial_active'] == true;
        trialEndsAt = endDate;
        plans = loadedPlans;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage =
            'No pudimos comprobar tu acceso. Revisa tu conexión e inténtalo de nuevo.';
      });
    }
  }

  String _priceLabel(dynamic value) {
    if (value is num && value > 0) {
      return '\$${value.toStringAsFixed(0)} MXN / mes';
    }
    return 'Precio por confirmar';
  }

  Widget _plansSection() {
    if (plans.isEmpty) {
      return const Text(
        'Los precios de los planes estarán disponibles próximamente.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white70),
      );
    }

    return Column(
      children: plans.map((plan) {
        final name = plan['name']?.toString() ?? 'Plan';
        final price = _priceLabel(plan['price_mxn']);
        final profiles = plan['max_profiles'] ?? '-';
        final devices = plan['max_devices'] ?? '-';

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF191919),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF383838)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                price,
                style: const TextStyle(
                  color: Color(0xFFE50914),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '$profiles perfiles · $devices dispositivos',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _trialScreen() {
    final endLabel = trialEndsAt == null
        ? 'Consulta la fecha de finalización en tu cuenta.'
        : 'Tu prueba termina el '
            '${trialEndsAt!.day.toString().padLeft(2, '0')}/'
            '${trialEndsAt!.month.toString().padLeft(2, '0')}/'
            '${trialEndsAt!.year}.';

    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.play_circle_fill,
              color: Color(0xFFE50914),
              size: 58,
            ),
            const SizedBox(height: 16),
            const Text(
              'NEXO PLAY',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE50914),
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              '¡Disfruta 7 días GRATIS!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tu prueba gratuita está activa. Disfruta NEXO PLAY sin pagar durante estos 7 días.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              endLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Después de los 7 días podrás elegir tu suscripción mensual:',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 18),
            _plansSection(),
            const SizedBox(height: 12),
            const Text(
              'No se realizará ningún cobro automático. El pago será por transferencia bancaria y deberá ser aprobado por el administrador.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const ProfilePickerScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Entrar a NEXO PLAY'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blockedScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(
              Icons.lock_outline,
              color: Color(0xFFE50914),
              size: 54,
            ),
            const SizedBox(height: 18),
            const Text(
              'Tu prueba gratuita terminó',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Elige un plan mensual para continuar. Tu acceso se habilitará después de que el administrador apruebe tu pago.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            _plansSection(),
            const SizedBox(height: 16),
            const Text(
              'El pago se realiza por transferencia bancaria. No hay cobros automáticos.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkAccess,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                foregroundColor: Colors.white,
              ),
              child: const Text('Comprobar de nuevo'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF080808),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFFE50914)),
              SizedBox(height: 18),
              Text(
                'Comprobando tu cuenta...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF080808),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off,
                  color: Color(0xFFE50914),
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No se pudo verificar el acceso',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: _checkAccess,
                  child: const Text('Volver a intentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (accessAllowed && trialActive) {
      return _trialScreen();
    }

    if (accessAllowed) {
      return const ProfilePickerScreen();
    }

    return _blockedScreen();
  }
}



// VERIFICACIÓN OBLIGATORIA DE CORREO

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends State<EmailVerificationScreen> {
  bool sending = false;
  bool checking = false;

  Future<void> resendVerification() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => sending = true);

    try {
      await user.sendEmailVerification();

      if (mounted) {
        showMessage(context, 'Correo de verificación enviado.');
      }
    } catch (e) {
      if (mounted) showMessage(context, authError(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> checkVerification() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => checking = true);

    try {
      await user.reload();

      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (refreshedUser?.emailVerified == true) {
        if (mounted) {
          showMessage(
            context,
            'Correo verificado. Ya puedes entrar a NEXO PLAY.',
          );
        }
      } else {
        if (mounted) {
          showMessage(
            context,
            'Todavía no aparece verificado. Revisa tu correo.',
          );
        }
      }
    } catch (e) {
      if (mounted) showMessage(context, authError(e));
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (mounted) showMessage(context, authError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'X',
                  style: TextStyle(
                    color: red,
                    fontSize: 85,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  'NEXO PLAY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 35),
                const Icon(
                  Icons.mark_email_unread_outlined,
                  color: red,
                  size: 75,
                ),
                const SizedBox(height: 22),
                const Text(
                  'VERIFICA TU CORREO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Te enviamos un enlace de verificación. '
                  'Abre tu correo y confirma tu cuenta '
                  'para continuar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  widget.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: checking ? null : checkVerification,
                    child: checking
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('YA VERIFIQUÉ MI CORREO'),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: red),
                    ),
                    onPressed: sending ? null : resendVerification,
                    child: sending
                        ? const CircularProgressIndicator(
                            color: red,
                          )
                        : const Text('REENVIAR CORREO'),
                  ),
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: logout,
                  child: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// INICIO DE SESIÓN Y REGISTRO

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;
  bool registering = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showMessage(context, 'Completa todos los campos.');
      return;
    }

    setState(() => loading = true);

    try {
      if (registering) {
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        await credential.user?.sendEmailVerification();

        if (mounted) {
          showMessage(
            context,
            'Cuenta creada. Revisa tu correo para verificarlo.',
          );
        }
      } else {
        final credential =
            await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        await credential.user?.reload();

        final currentUser = FirebaseAuth.instance.currentUser;

        // AuthGate mostrará la pantalla de verificación
        // si el correo todavía no está verificado.
        // No cerrar la sesión del usuario.
      }
    } catch (e) {
      if (mounted) showMessage(context, authError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> googleLogin() async {
    setState(() => loading = true);

    try {
      final googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      if (mounted) showMessage(context, authError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Brand(),
                const SizedBox(height: 35),
                const Text(
                  'Tu entretenimiento,\nen un solo lugar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Bienvenido a NEXO PLAY BETA',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.email_outlined),
                    hintText: 'Correo electrónico',
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: password,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: 'Contraseña',
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => obscure = !obscure,
                      ),
                      icon: Icon(
                        obscure
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: red,
                    ),
                    onPressed: loading ? null : submit,
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(
                            registering
                                ? 'CREAR CUENTA'
                                : 'INICIAR SESIÓN',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'O CONTINÚA CON',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : googleLogin,
                    icon: const Icon(Icons.g_mobiledata, size: 30),
                    label: const Text('Continuar con Google'),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(
                            () => registering = !registering,
                          ),
                  child: Text(
                    registering
                        ? '¿Ya tienes cuenta? Inicia sesión'
                        : '¿No tienes cuenta? Crear cuenta',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'NEXO PLAY BETA',
                  style: TextStyle(
                    color: red,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// SELECCIÓN DE PERFILES
class ProfilePickerScreen extends StatefulWidget {
  const ProfilePickerScreen({super.key});

  @override
  State<ProfilePickerScreen> createState() =>
      _ProfilePickerScreenState();
}

class _ProfilePickerScreenState extends State<ProfilePickerScreen> {
  static const String apiUrl =
      'https://nexo-play-api.alexblogs49.workers.dev';

  bool loading = true;
  bool saving = false;
  String? errorMessage;

  List<Map<String, dynamic>> profiles = [];

  static const Map<String, IconData> avatars = {
    'person': Icons.person,
    'sports_esports': Icons.sports_esports,
    'child_care': Icons.child_care,
    'family_restroom': Icons.family_restroom,
    'pets': Icons.pets,
    'star': Icons.star,
  };

  static const List<Color> avatarColors = [
    red,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? payload,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('No hay una sesión iniciada.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('No se pudo obtener el token de Firebase.');
    }

    final uri = Uri.parse('$apiUrl$path');

    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    late http.Response response;

    if (method == 'GET') {
      response = await http.get(uri, headers: headers)
          .timeout(const Duration(seconds: 20));
    } else if (method == 'POST') {
      response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(payload ?? {}),
      ).timeout(const Duration(seconds: 20));
    } else if (method == 'PATCH') {
      response = await http.patch(
        uri,
        headers: headers,
        body: jsonEncode(payload ?? {}),
      ).timeout(const Duration(seconds: 20));
    } else {
      throw Exception('Método no permitido.');
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('Respuesta inválida del servidor.');
    }

    final data = Map<String, dynamic>.from(decoded);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['error']?.toString() ??
        data['message']?.toString() ??
        'Error del servidor (${response.statusCode}).',
      );
    }

    return data;
  }

  Future<void> _loadProfiles() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      var data = await _request('GET', '/api/profiles');

      var list = data['profiles'];

      if (list is! List) {
        throw Exception('El servidor no devolvió la lista de perfiles.');
      }

      if (list.isEmpty) {
        await _request(
          'POST',
          '/api/profiles',
          payload: {
            'name': 'Usuario',
            'avatar': 'person',
            'is_child': false,
          },
        );

        data = await _request('GET', '/api/profiles');
        list = data['profiles'];

        if (list is! List) {
          throw Exception('No se pudo crear el perfil inicial.');
        }
      }

      final loaded = list
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        profiles = loaded;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _editProfile({
    Map<String, dynamic>? profile,
  }) async {
    if (saving) return;

    final editing = profile != null;
    final controller = TextEditingController(
      text: editing ? profile['name']?.toString() ?? '' : '',
    );

    String selectedAvatar =
        editing ? profile['avatar']?.toString() ?? 'person' : 'person';

    if (!avatars.containsKey(selectedAvatar)) {
      selectedAvatar = 'person';
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, refreshDialog) {
            return AlertDialog(
              backgroundColor: panel,
              title: Text(
                editing ? 'Editar perfil' : 'Agregar perfil',
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    maxLength: 30,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Nombre del perfil',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Selecciona un avatar',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: avatars.entries.map((entry) {
                      final selected = selectedAvatar == entry.key;
                      final index =
                          avatars.keys.toList().indexOf(entry.key);

                      return GestureDetector(
                        onTap: () {
                          refreshDialog(() {
                            selectedAvatar = entry.key;
                          });
                        },
                        child: CircleAvatar(
                          radius: 25,
                          backgroundColor:
                              avatarColors[index].withOpacity(.25),
                          child: Icon(
                            entry.value,
                            color: selected
                                ? red
                                : avatarColors[index],
                            size: 27,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: red,
                  ),
                  onPressed: () {
                    final name = controller.text.trim();

                    if (name.isEmpty) return;

                    Navigator.pop(dialogContext, {
                      'name': name,
                      'avatar': selectedAvatar,
                    });
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (result == null || !mounted) return;

    await _saveProfile(
      profile: profile,
      name: result['name'] as String,
      avatar: result['avatar'] as String,
    );
  }

  Future<void> _saveProfile({
    Map<String, dynamic>? profile,
    required String name,
    required String avatar,
  }) async {
    if (saving) return;

    setState(() => saving = true);

    try {
      final payload = {
        'name': name,
        'avatar': avatar,
        'is_child': profile?['is_child'] == true ||
            profile?['is_child'] == 1,
      };

      if (profile == null) {
        await _request(
          'POST',
          '/api/profiles',
          payload: payload,
        );
      } else {
        final id = profile['id']?.toString();

        if (id == null || id.isEmpty) {
          throw Exception('El perfil no tiene identificador.');
        }

        await _request(
          'PATCH',
          '/api/profiles/${Uri.encodeComponent(id)}',
          payload: payload,
        );
      }

      await _loadProfiles();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Exception: ', ''),
            ),
            backgroundColor: red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void _selectProfile(Map<String, dynamic> profile) {
    final name = profile['name']?.toString() ?? 'Usuario';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShell(profile: name),
      ),
    );
  }

  Widget _profileCard(Map<String, dynamic> profile, int index) {
    final avatar = profile['avatar']?.toString() ?? 'person';
    final icon = avatars[avatar] ?? Icons.person;
    final color = avatarColors[index % avatarColors.length];
    final name = profile['name']?.toString() ?? 'Usuario';

    return SizedBox(
      width: 125,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: () => _selectProfile(profile),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: color.withOpacity(.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: color,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 52,
                  ),
                ),
              ),
              Positioned(
                right: -8,
                top: -8,
                child: IconButton(
                  onPressed: saving
                      ? null
                      : () => _editProfile(profile: profile),
                  icon: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 19,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: red,
                    minimumSize: const Size(32, 32),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF292020),
              Color(0xFF101010),
              bg,
            ],
          ),
        ),
        child: SafeArea(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: red),
                )
              : errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off,
                              color: red,
                              size: 45,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: _loadProfiles,
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 25),
                        const Brand(),
                        const Spacer(),
                        const Text(
                          '¿Quién está viendo?',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 25,
                          children: [
                            for (int i = 0; i < profiles.length; i++)
                              _profileCard(profiles[i], i),
                            if (profiles.length < 4)
                              SizedBox(
                                width: 125,
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      onTap: saving
                                          ? null
                                          : () => _editProfile(),
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: panel,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white54,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.add,
                                          color: Colors.white,
                                          size: 48,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Agregar perfil',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        if (saving)
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(color: red),
                          ),
                        TextButton.icon(
                          onPressed: () async {
                            await closeNexoSession(context);
                          },
                          icon: const Icon(Icons.logout, color: red),
                          label: const Text(
                            'Cerrar sesión',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
        ),
      ),
    );
  }
}

// NAVEGACIÓN PRINCIPAL

class MainShell extends StatefulWidget {
  final String profile;

  const MainShell({super.key, required this.profile});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const MoviesScreen(),
      const SeriesScreen(),
      LiveScreen(isActive: tab == 3),
      ProfileScreen(profile: widget.profile),
    ];

    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            label: 'Películas',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            label: 'Series',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv_outlined),
            label: 'TV en Vivo',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Mi perfil',
          ),
        ],
      ),
    );
  }
}

void showDemo(BuildContext context, String title) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: panel,
      title: Text(title),
      content: const Text(
        'NEXO PLAY BETA. La reproducción real estará disponible '
        'al conectar fuentes autorizadas.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

// INICIO

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: NexoCatalogApi.fetch(),
      builder: (context, snapshot) {
        final movies = snapshot.data?['movies'] as List? ?? [];
        final series = snapshot.data?['series'] as List? ?? [];

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Brand(),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.search, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 220,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: red.withOpacity(.5)),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4A0B12),
                      Color(0xFF171717),
                      bg,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'NEXO PLAY ORIGINAL',
                      style: TextStyle(
                        color: red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tu entretenimiento,\nen un solo lugar.',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: red),
                      onPressed: () => showDemo(context, 'NEXO PLAY'),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Reproducir'),
                    ),
                  ],
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(color: red),
                  ),
                )
              else if (snapshot.hasError)
                Card(
                  color: panel,
                  child: ListTile(
                    leading: const Icon(Icons.cloud_off, color: red),
                    title: const Text('No se pudo cargar el catálogo'),
                    subtitle: Text('${snapshot.error}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh, color: red),
                      onPressed: () {
                        NexoCatalogApi.fetch(refresh: true);
                        (context as Element).markNeedsBuild();
                      },
                    ),
                  ),
                )
              else ...[
                const SectionTitle('Tendencias'),
                if (movies.isEmpty)
                  const Text(
                    'Todavía no hay películas publicadas.',
                    style: TextStyle(color: Colors.white54),
                  )
                else
                  CatalogPosterRow(items: movies),
                const SectionTitle('Series populares'),
                if (series.isEmpty)
                  const Text(
                    'Todavía no hay series publicadas.',
                    style: TextStyle(color: Colors.white54),
                  )
                else
                  CatalogPosterRow(items: series),
              ],
            ],
          ),
        );
      },
    );
  }
}

class CatalogPosterRow extends StatelessWidget {
  final List items;

  const CatalogPosterRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(items[index] as Map);
          final title = item['title']?.toString() ?? 'Sin título';
          final genre = item['genre']?.toString() ?? '';
          final poster = item['poster_url']?.toString() ?? '';

          return SizedBox(
            width: 112,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(
                    title: title,
                    subtitle: genre,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF551016),
                            Color(0xFF202020),
                          ],
                        ),
                      ),
                      child: poster.isNotEmpty
                          ? Image.network(
                              poster,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(
                                  Icons.play_circle_outline,
                                  size: 40,
                                ),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.play_circle_outline,
                                size: 40,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    genre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

const demoMovies = [
  ('Horizonte Rojo', 'Acción'),
  ('Misión Final', 'Suspenso'),
  ('Más allá del mar', 'Aventura'),
  ('Código Oscuro', 'Ciencia ficción'),
  ('El último viaje', 'Drama'),
];

const demoSeries = [
  ('Distrito 9', 'Temporada 1'),
  ('Mundos Ocultos', 'Temporada 2'),
  ('La señal', 'Temporada 1'),
  ('Zona Cero', 'Temporada 3'),
];

class PosterRow extends StatelessWidget {
  final List<(String, String)> items;
  const PosterRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(
                  title: items[i].$1,
                  subtitle: items[i].$2,
                ),
              ),
            ),
            child: SizedBox(
              width: 112,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        gradient: LinearGradient(
                          colors: [
                            red.withOpacity(.55),
                            const Color(0xFF252525),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_outline,
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    items[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    items[i].$2,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// CATÁLOGOS

class MoviesScreen extends StatelessWidget {
  const MoviesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: NexoCatalogApi.fetch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: red),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No se pudieron cargar las películas.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final movies = (snapshot.data?['movies'] as List? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Brand(),
              const SizedBox(height: 22),
              const Text(
                'Películas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'Descubre películas para cada momento.',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 18),
              if (movies.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Todavía no hay películas publicadas.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: movies.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 10,
                    childAspectRatio: .62,
                  ),
                  itemBuilder: (context, index) {
                    final item = movies[index];
                    final title =
                        item['title']?.toString() ?? 'Sin título';
                    final genre = item['genre']?.toString() ?? '';
                    final poster =
                        item['poster_url']?.toString() ?? '';
                    final synopsis =
                        item['synopsis']?.toString() ?? '';
                    final playbackUrl =
                        item['playback_url']?.toString() ?? '';

                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(
                            title: title,
                            subtitle: genre,
                            playbackUrl: playbackUrl,
                            synopsis: synopsis,
                            posterUrl: poster,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF551016),
                                    Color(0xFF202020),
                                  ],
                                ),
                              ),
                              child: poster.isNotEmpty
                                  ? Image.network(
                                      poster,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Center(
                                        child: Icon(
                                          Icons.movie_outlined,
                                          size: 40,
                                        ),
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.movie_outlined,
                                        size: 40,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            genre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

const Map<String, List<List<String>>> demoEpisodes = {
  'Distrito 9': [
    ['El comienzo', 'Una nueva historia', 'La primera señal'],
    ['El regreso', 'Nuevos secretos', 'El desenlace'],
  ],
  'Mundos Ocultos': [
    ['El portal', 'El otro mundo', 'La búsqueda'],
    ['La revelación', 'El encuentro', 'El destino'],
  ],
  'La señal': [
    ['La transmisión', 'Sin respuesta', 'La verdad'],
  ],
  'Zona Cero': [
    ['Punto de partida', 'Alerta máxima', 'La misión'],
    ['Nuevas pistas', 'El peligro', 'La decisión'],
    ['Última oportunidad', 'El enfrentamiento', 'El final'],
  ],
};


class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  late Future<Map<String, dynamic>> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = NexoCatalogApi.fetch();
  }

  Future<void> _refresh() async {
    setState(() {
      _catalogFuture = NexoCatalogApi.fetch(refresh: true);
    });
    await _catalogFuture;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: red));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: red, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data ?? {};
          final series = (data['series'] as List? ?? [])
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          final episodes = (data['episodes'] as List? ?? [])
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Brand(),
              const SizedBox(height: 22),
              const Text(
                'Series',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const Text(
                'Explora temporadas y episodios.',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 18),
              if (series.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Todavía no hay series publicadas.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: series.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 10,
                    childAspectRatio: .62,
                  ),
                  itemBuilder: (context, i) {
                    final item = series[i];
                    final id = item['id']?.toString() ?? '';
                    final title = item['title']?.toString() ?? 'Sin título';
                    final genre = item['genre']?.toString() ?? '';
                    final poster = item['poster_url']?.toString() ?? '';

                    final seriesEpisodes = episodes
                        .where((episode) =>
                            episode['series_id']?.toString() == id)
                        .toList();

                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SeriesDetailScreen(
                            title: title,
                            subtitle: genre,
                            posterUrl: poster,
                            episodes: seriesEpisodes,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF551016),
                                    Color(0xFF202020),
                                  ],
                                ),
                              ),
                              child: poster.isNotEmpty
                                  ? Image.network(
                                      poster,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(
                                        Icons.live_tv,
                                        size: 40,
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.live_tv,
                                        size: 40,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            genre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class SeriesDetailScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String posterUrl;
  final List<Map<String, dynamic>> episodes;

  const SeriesDetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.posterUrl,
    required this.episodes,
  });

  @override
  Widget build(BuildContext context) {
    final Map<int, List<Map<String, dynamic>>> seasons = {};

    for (final episode in episodes) {
      final seasonNumber =
          int.tryParse(episode['season_number']?.toString() ?? '') ?? 1;
      seasons.putIfAbsent(seasonNumber, () => []).add(episode);
    }

    final seasonNumbers = seasons.keys.toList()..sort();

    for (final season in seasons.values) {
      season.sort((a, b) {
        final aNumber =
            int.tryParse(a['episode_number']?.toString() ?? '') ?? 0;
        final bNumber =
            int.tryParse(b['episode_number']?.toString() ?? '') ?? 0;
        return aNumber.compareTo(bNumber);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Brand()),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 210,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFF5B1018), Color(0xFF181818)],
              ),
            ),
            child: posterUrl.isNotEmpty
                ? Image.network(
                    posterUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.live_tv, size: 80),
                  )
                : const Icon(Icons.live_tv, size: 80),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 12),
          const Text(
            'Temporadas y episodios',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (seasonNumbers.isEmpty)
            const Text('Todavía no hay episodios agregados.')
          else
            ...seasonNumbers.map((seasonNumber) {
              final seasonEpisodes = seasons[seasonNumber]!;

              return Card(
                color: panel,
                child: ExpansionTile(
                  title: Text('Temporada $seasonNumber'),
                  subtitle: Text(
                    '${seasonEpisodes.length} episodios',
                  ),
                  children: seasonEpisodes.map((episode) {
                    final episodeNumber = episode['episode_number']
                            ?.toString() ??
                        '?';
                    final episodeTitle =
                        episode['title']?.toString() ?? 'Episodio';

                    return ListTile(
                      leading: const Icon(
                        Icons.play_circle_outline,
                        color: red,
                      ),
                      title: Text('E$episodeNumber. $episodeTitle'),
                      subtitle: const Text(
                        'Reproducir episodio',
                        style: TextStyle(color: Colors.white54),
                      ),
                      trailing: const Icon(
                        Icons.play_arrow,
                        color: red,
                      ),
                      onTap: () {
                        final url =
                            episode['playback_url']?.toString().trim() ?? '';
                        if (url.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Este episodio todavía no tiene enlace de reproducción.'),
                            ),
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NexoVideoPlayerScreen(
                              title: '$title - T$seasonNumber E$episodeNumber',
                              url: url,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class CatalogScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<(String, String)> items;

  const CatalogScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Brand(),
          const SizedBox(height: 22),
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(subtitle, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            children: [
              'Todo',
              'Acción',
              'Drama',
              'Comedia',
              'Documental',
            ].map((x) => Chip(
                  label: Text(x),
                  backgroundColor: panel,
                )).toList(),
          ),
          const SizedBox(height: 15),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 10,
              childAspectRatio: .62,
            ),
            itemBuilder: (context, i) {
              final item = items[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailScreen(
                      title: item.$1,
                      subtitle: item.$2,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF551016),
                              Color(0xFF202020),
                            ],
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.play_circle_outline, size: 40),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      item.$2,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// DETALLES


class DetailScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? playbackUrl;
  final String? synopsis;
  final String? posterUrl;

  const DetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.playbackUrl,
    this.synopsis,
    this.posterUrl,
  });

  @override
  Widget build(BuildContext context) {
    final poster = posterUrl?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(title: const Brand()),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 260,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFF5B1018), Color(0xFF181818)],
              ),
            ),
            child: poster.isNotEmpty
                ? Image.network(
                    poster,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.movie_creation_outlined,
                      size: 90,
                    ),
                  )
                : const Icon(
                    Icons.movie_creation_outlined,
                    size: 90,
                  ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(subtitle, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 15),
          Text(
            synopsis?.trim().isNotEmpty == true
                ? synopsis!
                : 'Ficha de contenido del catálogo NEXO PLAY.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: red),
            onPressed: () {
              final url = playbackUrl?.trim() ?? '';
              if (url.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Este contenido todavía no tiene un enlace de reproducción.'),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NexoVideoPlayerScreen(
                    title: title,
                    url: url,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Reproducir'),
          ),
        ],
      ),
    );
  }
}

class NexoVideoPlayerScreen extends StatefulWidget {
  final String title;
  final String url;

  const NexoVideoPlayerScreen({
    super.key,
    required this.title,
    required this.url,
  });

  @override
  State<NexoVideoPlayerScreen> createState() =>
      _NexoVideoPlayerScreenState();
}

class _NexoVideoPlayerScreenState
    extends State<NexoVideoPlayerScreen> {
  late final VideoPlayerController _controller;
  late final Future<void> _initializeVideo;

  String? _error;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
    );

    _controller.addListener(_onVideoChanged);

    _initializeVideo = _controller.initialize().then((_) async {
      if (!mounted) return;
      await _controller.play();
      if (mounted) setState(() {});
    }).catchError((Object error) {
      debugPrint('NEXO_PLAYER_ERROR: $error');
      _error = 'Error técnico: ${error.runtimeType}\n$error';
      if (mounted) setState(() {});
    });
  }

  void _onVideoChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _seek(int seconds) async {
    if (!_controller.value.isInitialized) return;

    final duration = _controller.value.duration;
    final target = _controller.value.position +
        Duration(seconds: seconds);

    final position = target < Duration.zero
        ? Duration.zero
        : target > duration
            ? duration
            : target;

    await _controller.seekTo(position);
  }

  Future<void> _togglePlayback() async {
    if (!_controller.value.isInitialized) return;

    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
  }

  Future<void> _toggleFullScreen() async {
    if (!_isFullScreen) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
      );
    } else {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
      );
    }

    if (mounted) {
      setState(() => _isFullScreen = !_isFullScreen);
    }
  }

  String _formatDuration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    final seconds = value.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${value.inMinutes}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildControls() {
    final value = _controller.value;
    final duration = value.duration;
    final maxPosition = duration.inMilliseconds.toDouble();
    final position = value.position.inMilliseconds
        .toDouble()
        .clamp(0.0, maxPosition > 0 ? maxPosition : 1.0).toDouble();

    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (maxPosition > 0)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: red,
                inactiveTrackColor: Colors.white24,
                thumbColor: red,
              ),
              child: Slider(
                value: position,
                min: 0,
                max: maxPosition,
                onChanged: (newPosition) {
                  _controller.seekTo(
                    Duration(milliseconds: newPosition.round()),
                  );
                },
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_formatDuration(value.position)} / '
                '${_formatDuration(duration)}',
                style: const TextStyle(color: Colors.white70),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _seek(-10),
                    icon: const Icon(
                      Icons.replay_10,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: _togglePlayback,
                    iconSize: 38,
                    color: red,
                    icon: Icon(
                      value.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _seek(10),
                    icon: const Icon(
                      Icons.forward_10,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: _toggleFullScreen,
                    icon: Icon(
                      _isFullScreen
                          ? Icons.fullscreen_exit
                          : Icons.fullscreen,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }  @override
  void dispose() {
    _controller.removeListener(_onVideoChanged);
    _controller.dispose();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _isFullScreen
          ? null
          : AppBar(
              title: Text(widget.title),
              backgroundColor: bg,
              actions: [
                IconButton(
                  onPressed: _toggleFullScreen,
                  icon: const Icon(Icons.fullscreen),
                ),
              ],
            ),
      body: FutureBuilder<void>(
        future: _initializeVideo,
        builder: (context, snapshot) {
          if (_error != null || snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: red,
                      size: 54,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _error ?? 'Ocurrió un error al cargar la señal.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'La señal puede estar fuera de servicio '
                      'o no ser compatible.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState != ConnectionState.done ||
              !_controller.value.isInitialized) {
            return const Center(
              child: CircularProgressIndicator(color: red),
            );
          }

          final aspectRatio = _controller.value.aspectRatio > 0
              ? _controller.value.aspectRatio
              : 16 / 9;

          return Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                ),
              ),
              _buildControls(),
            ],
          );
        },
      ),
    );
  }
}


// TV EN VIVO


class LiveScreen extends StatefulWidget {
  final bool isActive;

  const LiveScreen({super.key, required this.isActive});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  late Future<Map<String, dynamic>> _catalogFuture;
  final TextEditingController _searchController = TextEditingController();

  VideoPlayerController? _liveController;
  Future<void>? _liveInitialization;

  String _selectedChannel = '';
  String _selectedChannelId = '';
  String _selectedCategory = 'Todas';
  String _selectedCountry = 'Todos';
  String? _liveError;

  bool _restoreAttempted = false;
  int _selectionRequest = 0;

  @override
  void initState() {
    super.initState();
    _catalogFuture = NexoCatalogApi.fetch();
  }

  @override
  void didUpdateWidget(covariant LiveScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isActive && !widget.isActive) {
      _liveController?.pause();
    } else if (!oldWidget.isActive && widget.isActive) {
      final controller = _liveController;
      if (controller != null && controller.value.isInitialized) {
        controller.play();
      }
    }
  }

  Future<void> _restoreLastChannel(
    List<Map<String, dynamic>> channels,
  ) async {
    final restoreRequest = _selectionRequest;
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastId = prefs.getString('nexo_last_live_channel_id');

      if (!mounted ||
          restoreRequest != _selectionRequest ||
          lastId == null ||
          lastId.isEmpty) {
        return;
      }

      for (final channel in channels) {
        if (channel['id']?.toString() == lastId) {
          final name = channel['name']?.toString() ?? 'Canal';
          final url = channel['stream_url']?.toString().trim() ?? '';

          if (url.isNotEmpty) {
            await _selectChannel(lastId, name, url);
          }
          return;
        }
      }
    } catch (error) {
      debugPrint('No se pudo recuperar el último canal: $error');
    }
  }

  Future<void> _selectChannel(
    String id,
    String name,
    String url,
  ) async {
    final request = ++_selectionRequest;
    final oldController = _liveController;

    setState(() {
      _selectedChannel = name;
      _selectedChannelId = id;
      _liveError = null;
      _liveController = null;
      _liveInitialization = null;
    });

    if (oldController != null) {
      await oldController.dispose();
    }

    if (!mounted || request != _selectionRequest) return;

    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    final initialization = controller.initialize();

    setState(() {
      _liveController = controller;
      _liveInitialization = initialization;
    });

    try {
      await initialization;

      if (!mounted || request != _selectionRequest) return;

      await controller.setLooping(true);

      if (widget.isActive) {
        await controller.play();
      }

      if (id.isNotEmpty) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('nexo_last_live_channel_id', id);
        } catch (error) {
          debugPrint('No se pudo guardar el último canal: $error');
        }
      }

      if (mounted && request == _selectionRequest) {
        setState(() {});
      }
    } catch (error) {
      if (!mounted || request != _selectionRequest) return;

      setState(() {
        _liveError = error.toString();
      });
    }
  }

  void _openFullScreen() {
    final controller = _liveController;

    if (controller == null || !controller.value.isInitialized) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NexoLiveFullScreen(
          title: _selectedChannel,
          controller: controller,
        ),
      ),
    );
  }

  Widget _buildLivePlayer() {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: red.withOpacity(.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: _liveController == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.live_tv, size: 65, color: red),
                const SizedBox(height: 10),
                Text(
                  _selectedChannel.isEmpty
                      ? 'REPRODUCTOR EN VIVO'
                      : _selectedChannel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Selecciona un canal para comenzar',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            )
          : _liveError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'No se pudo reproducir la señal:\n$_liveError',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : FutureBuilder<void>(
                  future: _liveInitialization,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: red),
                      );
                    }

                    if (snapshot.hasError ||
                        !_liveController!.value.isInitialized) {
                      return const Center(
                        child: Text('No se pudo iniciar el canal'),
                      );
                    }

                    return GestureDetector(
                      onTap: _openFullScreen,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: AspectRatio(
                              aspectRatio:
                                  _liveController!.value.aspectRatio,
                              child: VideoPlayer(_liveController!),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 10,
                            right: 10,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _selectedChannel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.fullscreen,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  @override
  void dispose() {
    _selectionRequest++;
    _searchController.dispose();
    _liveController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: red),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: red, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _catalogFuture = NexoCatalogApi.fetch(refresh: true);
                          _restoreAttempted = false;
                        });
                      },
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data ?? {};
          final channels = (data['channels'] as List? ?? [])
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          if (!_restoreAttempted) {
            _restoreAttempted = true;
            _restoreLastChannel(channels);
          }

          final categories = channels
              .map((channel) => channel['category']?.toString().trim() ?? '')
              .where((category) => category.isNotEmpty)
              .toSet()
              .toList()
              ..sort();

            final countries = channels
                .map((channel) => channel['country']?.toString().trim() ?? '')
                .where((country) => country.isNotEmpty)
                .toSet()
                .toList()
              ..sort();



          final query = _searchController.text.trim().toLowerCase();

          final filteredChannels = channels.where((channel) {
            final name = channel['name']?.toString().toLowerCase() ?? '';
            final category = channel['category']?.toString() ?? '';

            final country = channel['country']?.toString().trim() ?? '';
            final matchesName = name.contains(query);
            final matchesCategory = _selectedCategory == 'Todas' ||
                category == _selectedCategory;
            final matchesCountry = _selectedCountry == 'Todos' ||
                country == _selectedCountry;
            return matchesName && matchesCategory && matchesCountry;
          }).toList();

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Brand(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildLivePlayer(),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 12),
                child: Text(
                  'Toca el video para verlo en pantalla completa',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SectionTitle('Canales'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar canal...',
                    prefixIcon: const Icon(Icons.search, color: red),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                    filled: true,
                    fillColor: panel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    'Todas',
                    ...categories,
                  ].map((category) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        selectedColor: red,
                        backgroundColor: panel,
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    'Todos',
                    ...countries,
                  ].map((country) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(country),
                        selected: _selectedCountry == country,
                        selectedColor: red,
                        backgroundColor: panel,
                        onSelected: (_) {
                          setState(() {
                            _selectedCountry = country;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              Expanded(
                child: filteredChannels.isEmpty
                    ? const Center(
                        child: Text(
                          'No se encontraron canales.',
                          style: TextStyle(color: Colors.white60),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          ...filteredChannels.map((channel) {
                            final id = channel['id']?.toString() ?? '';
                            final name =
                                channel['name']?.toString() ?? 'Canal sin nombre';
                            final category =
                                channel['category']?.toString() ?? '';
                            final logo =
                                channel['logo_url']?.toString() ?? '';
                            final streamUrl =
                                channel['stream_url']?.toString().trim() ?? '';

                            return Card(
                              color: panel,
                              child: ListTile(
                                leading: ChannelLogo(name: name, logo: logo),
                                title: Text(name),
                                subtitle:
                                    category.isNotEmpty ? Text(category) : null,
                                trailing: Icon(
                                  _selectedChannelId == id && id.isNotEmpty
                                      ? Icons.graphic_eq
                                      : Icons.play_arrow,
                                  color: red,
                                ),
                                onTap: () {
                                  if (streamUrl.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Este canal todavía no tiene una señal disponible.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  _selectChannel(id, name, streamUrl);
                                },
                              ),
                            );
                          }),
                          const SectionTitle('Guía de programación'),
                          const ListTile(
                            title: Text('Ahora'),
                            subtitle: Text('Contenido BETA'),
                          ),
                          const ListTile(
                            title: Text('Después'),
                            subtitle: Text('Próximo programa'),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class NexoLiveFullScreen extends StatefulWidget {
  final String title;
  final VideoPlayerController controller;

  const NexoLiveFullScreen({
    super.key,
    required this.title,
    required this.controller,
  });

  @override
  State<NexoLiveFullScreen> createState() => _NexoLiveFullScreenState();
}

class _NexoLiveFullScreenState extends State<NexoLiveFullScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() {}),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: controller.value.isInitialized
                  ? AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    )
                  : const CircularProgressIndicator(color: red),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                      });
                    },
                    icon: Icon(
                      controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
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

// LOGO AUTOMATICO PARA CANALES
class ChannelLogo extends StatelessWidget {
  final String name;
  final String logo;

  const ChannelLogo({
    super.key,
    required this.name,
    required this.logo,
  });

  Widget _fallback() {
    final clean = name
        .split(':')
        .last
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), '');

    final words = clean.split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    final initials = words.isEmpty
        ? 'TV'
        : words.length == 1
            ? words.first.substring(0, 1).toUpperCase()
            : '${words[0][0]}${words[1][0]}'.toUpperCase();

    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: red.withOpacity(.8), width: 1.3),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            initials,
            style: const TextStyle(
              color: red,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const Text(
            'NEXO',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 6,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (logo.trim().isEmpty) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: Image.network(
        logo,
        width: 42,
        height: 42,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _fallback(),
      ),
    );
  }
}

// PERFIL

class ProfileScreen extends StatelessWidget {
  final String profile;
  const ProfileScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Brand(),
          const SizedBox(height: 25),
          const Text(
            'Mi perfil',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF3B1015),
              child: Icon(Icons.person, color: red),
            ),
            title: Text(profile),
            subtitle: Text(user?.email ?? 'Usuario NEXO'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.manage_accounts, color: red),
            title: const Text('Administrar perfiles'),
            onTap: () => showDemo(context, 'Administrar perfiles'),
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: red),
            title: const Text('Configuración'),
            onTap: () => showDemo(context, 'Configuración'),
          ),
          ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: red),
            title: const Text('Administración NEXO'),
            subtitle: const Text('Panel administrativo BETA'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AdminScreen(),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.switch_account, color: red),
            title: const Text('Cambiar perfil'),
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilePickerScreen(),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: red),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              await closeNexoSession(context);
            },
          ),
        ],
      ),
    );
  }
}

// BÚSQUEDA

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final results = [...demoMovies, ...demoSeries]
        .where((x) => x.$1.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar en NEXO PLAY')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                hintText: 'Películas, series...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: ListView(
                children: [
                  for (final item in results)
                    ListTile(
                      leading: const Icon(Icons.movie, color: red),
                      title: Text(item.$1),
                      subtitle: Text(item.$2),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(
                            title: item.$1,
                            subtitle: item.$2,
                          ),
                        ),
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

// ADMINISTRACIÓN VISUAL

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Agregar película', Icons.movie),
      ('Agregar serie', Icons.video_library),
      ('Agregar canal', Icons.live_tv),
      ('Proveedores / SoFast', Icons.cloud_sync),
      ('Categorías', Icons.category),
      ('Estado de reproducción', Icons.monitor_heart),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Administración NEXO')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Panel de administración',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const Text(
            'NEXO PLAY BETA',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 18),
          Card(
        color: panel,
        child: ListTile(
          leading: const Icon(Icons.copy, color: red),
          title: const Text('Copiar token Firebase'),
          subtitle: const Text('Herramienta temporal'),
          onTap: () async {
            try {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) {
                throw Exception('No hay sesión iniciada.');
              }
              final token = await user.getIdToken(true);
              if (token == null || token.isEmpty) {
                throw Exception('No se pudo obtener el token.');
              }
              await Clipboard.setData(ClipboardData(text: token));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Token copiado.')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error al obtener token: $e')),
                );
              }
            }
          },
        ),
      ),
      for (final item in items)
            Card(
              color: panel,
              child: ListTile(
                leading: Icon(item.$2, color: red),
                title: Text(item.$1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDemo(context, item.$1),
              ),
            ),
          const SizedBox(height: 15),
          const Text(
            'La administración segura, los permisos y el almacenamiento '
            'se implementarán en las siguientes etapas.',
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

