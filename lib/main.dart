import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

const Color red = Color(0xFFE50914);
const Color bg = Color(0xFF080808);
const Color panel = Color(0xFF191919);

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
      const LiveScreen(),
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
          const SectionTitle('Tendencias'),
          PosterRow(items: demoMovies),
          const SectionTitle('Continuar viendo'),
          PosterRow(items: demoSeries),
          const SectionTitle('Series populares'),
          PosterRow(items: demoSeries.reversed.toList()),
        ],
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
  Widget build(BuildContext context) => CatalogScreen(
        title: 'Películas',
        subtitle: 'Descubre películas para cada momento.',
        items: demoMovies,
      );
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

class SeriesScreen extends StatelessWidget {
  const SeriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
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
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: demoSeries.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 10,
              childAspectRatio: .62,
            ),
            itemBuilder: (context, i) {
              final item = demoSeries[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SeriesDetailScreen(
                      title: item.$1,
                      subtitle: item.$2,
                      seasons: demoEpisodes[item.$1] ?? const [],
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
                            colors: [Color(0xFF551016), Color(0xFF202020)],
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

class SeriesDetailScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<List<String>> seasons;

  const SeriesDetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.seasons,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Brand()),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFF5B1018), Color(0xFF181818)],
              ),
            ),
            child: const Icon(Icons.live_tv, size: 80),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(subtitle, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 12),
          const Text(
            'Temporadas y episodios',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (seasons.isEmpty)
            const Text('Todavía no hay episodios agregados.')
          else
            ...seasons.asMap().entries.map((season) {
              return Card(
                color: panel,
                child: ExpansionTile(
                  title: Text('Temporada ${season.key + 1}'),
                  subtitle: Text('${season.value.length} episodios'),
                  children: [
                    ...season.value.asMap().entries.map((episode) {
                      return ListTile(
                        leading: const Icon(
                          Icons.play_circle_outline,
                          color: red,
                        ),
                        title: Text(
                          'E${episode.key + 1}. ${episode.value}',
                        ),
                        subtitle: const Text(
                          'Enlace autorizado pendiente',
                          style: TextStyle(color: Colors.white54),
                        ),
                        trailing: const Icon(Icons.lock_outline, size: 18),
                        onTap: () => showDemo(
                          context,
                          '$title - Temporada ${season.key + 1}, '
                          'episodio ${episode.key + 1}',
                        ),
                      );
                    }),
                  ],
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

  const DetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Brand()),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFF5B1018), Color(0xFF181818)],
              ),
            ),
            child: const Icon(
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
          const Text(
            'Sinopsis de demostración. Ficha pendiente de información '
            'del catálogo autorizado.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: red),
            onPressed: () => showDemo(context, title),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Reproducir'),
          ),
        ],
      ),
    );
  }
}

// TV EN VIVO

class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  final channels = const [
    'NEXO Noticias',
    'NEXO Cine',
    'NEXO Deportes',
    'NEXO Familiar',
    'NEXO Documentales',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Brand(),
          const SizedBox(height: 18),
          Container(
            height: 210,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: red.withOpacity(.4)),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.live_tv, size: 65, color: red),
                SizedBox(height: 10),
                Text('REPRODUCTOR EN VIVO'),
                Text(
                  'Señal BETA',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
          const SectionTitle('Canales'),
          for (final channel in channels)
            Card(
              color: panel,
              child: ListTile(
                leading: const Icon(Icons.tv, color: red),
                title: Text(channel),
                trailing: const Icon(Icons.play_arrow, color: red),
                onTap: () => showDemo(context, channel),
              ),
            ),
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

