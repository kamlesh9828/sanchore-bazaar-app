import 'screens/admin_revenue_screen.dart';
import 'screens/shopkeeper_pro_screen.dart';
import 'utils/app_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'services/fee_settings_service.dart';
import 'services/service_area_service.dart';
import 'services/auth_service.dart';
import 'services/worker_api.dart';
import 'services/admin_service.dart';
import 'services/delivery_service.dart';
import 'services/shopkeeper_service.dart';
import 'services/cart_service.dart';
import 'services/coupon_service.dart';
import 'services/order_service.dart';
import 'services/payment_service.dart';
import 'screens/paytm_checkout_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/customer_wallet_screen.dart';
import 'screens/extended_screens.dart';
import 'services/admob_service.dart';
import 'widgets/admob_banner.dart';
import 'screens/ad_management_screens.dart';
import 'widgets/add_product_dialog.dart';
import 'widgets/registration_otp_section.dart';
import 'widgets/cinematic_login_scene.dart';

DateTime? _sanchoreDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  return DateTime.tryParse((value ?? '').toString());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? firebaseInitError;
  try {
    if (kIsWeb) {
      if (!DefaultFirebaseOptions.isWebConfigured) {
        throw StateError(
            'Firebase Web config missing. Project ke Firebase Web App values build mein dene honge.');
      }
      await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    firebaseInitError = e;
  }

  if (firebaseInitError == null && !kIsWeb) {
    try {
      await AdMobService.initialize();
    } catch (_) {
      // App must still open if ads are unavailable.
    }
  }

  runApp(firebaseInitError == null
      ? const SanchoreBazaarApp()
      : FirebaseSetupRequiredApp(error: firebaseInitError.toString()));
}

class FirebaseSetupRequiredApp extends StatelessWidget {
  final String error;

  const FirebaseSetupRequiredApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sanchore Bazaar Setup',
        home: Scaffold(
          appBar: AppBar(title: const Text('सांचौर बाज़ार – Firebase सेटिंग')),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(children: [
              const Icon(Icons.cloud_off, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Firebase सेटिंग पूरी नहीं है।',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                  'Firebase Console में Web App पंजीकृत करके FlutterFire की Web सेटिंग पूरी करें। Android की google-services.json फ़ाइल से Web App ID नहीं मिलती।'),
              const SizedBox(height: 12),
              SelectableText(error, style: const TextStyle(color: Colors.red)),
            ]),
          ),
        ),
      );
}

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;

final ValueNotifier<int> appScreenVersion = ValueNotifier<int>(0);

class _AppScreenObserver extends NavigatorObserver {
  void _screenChanged() => appScreenVersion.value++;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _screenChanged();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _screenChanged();
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _screenChanged();
}

class _GlobalBannerHost extends StatefulWidget {
  final Widget child;
  const _GlobalBannerHost({required this.child});
  @override
  State<_GlobalBannerHost> createState() => _GlobalBannerHostState();
}

class _GlobalBannerHostState extends State<_GlobalBannerHost> {
  bool _hidden = false;
  bool _adReady = false;
  int _version = 0;
  @override
  void initState() {
    super.initState();
    appScreenVersion.addListener(_onScreenChanged);
  }
  void _onScreenChanged() {
    if (!mounted) return;
    setState(() {
      _version = appScreenVersion.value;
      _hidden = false;
      _adReady = false;
    });
  }
  @override
  void dispose() {
    appScreenVersion.removeListener(_onScreenChanged);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: widget.child),
      if (!_hidden && !kIsWeb)
        SafeArea(top: false, child: Material(
          color: Theme.of(context).colorScheme.surface,
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AdMobBanner(
                key: ValueKey('global-banner-$_version'),
                onAdLoaded: (loaded) {
                  if (mounted && loaded && !_adReady) setState(() => _adReady = true);
                },
              ),
              if (_adReady)
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'विज्ञापन छिपाएँ',
                    visualDensity: VisualDensity.compact,
                    iconSize: 19,
                    onPressed: () => setState(() => _hidden = true),
                    icon: const Icon(Icons.close),
                  ),
                ),
            ]),
          ),
        )),
    ]);
  }
}

class SanchoreBazaarApp extends StatelessWidget {
  const SanchoreBazaarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorObservers: [_AppScreenObserver()],
      builder: (context, child) => _GlobalBannerHost(child: child ?? const SizedBox.shrink()),
      title: 'सांचौर बाज़ार',
      theme: ThemeData(
        useMaterial3: true,
        // Zomato Brand Theme
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE23744),
          primary: const Color(0xFFE23744),
          secondary: const Color(0xFFFFB547),
          tertiary: const Color(0xFF087E58),
          surface: const Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF1C1C1C), letterSpacing: -.4),
          titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF1C1C1C)),
          titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF26314D)),
          bodyMedium: TextStyle(fontSize: 13, color: Color(0xFF696969)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE23744),
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 2,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .2),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 3,
          shadowColor: const Color(0x141C1C1C),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFE8E8E8))),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE23744), width: 2)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(style: ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.disabled)) return const Color(0xFFB8C2CC);
            if (states.contains(MaterialState.pressed)) return const Color(0xFFC82333);
            return const Color(0xFFE23744);
          }),
          foregroundColor: MaterialStateProperty.all(Colors.white),
          elevation: MaterialStateProperty.all(3),
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 21, vertical: 14)),
          shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          textStyle: MaterialStateProperty.all(const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
        )),
      ),
      home: const AdMobLifecycle(child: SessionRestoreScreen()),
    );
  }
}

class SessionRestoreScreen extends StatelessWidget {
  const SessionRestoreScreen({super.key});

  Future<Widget> _destination() async {
    final user = auth.currentUser;
    if (user == null) return const LoginScreen();
    try {
      final doc = await db.collection('users').doc(user.uid).get();
      if (!doc.exists) return const LoginScreen();
      final data = doc.data() ?? <String, dynamic>{};
      if (data['active'] == false || (data['role'] != 'customer' && data['approved'] != true)) {
        await auth.signOut();
        return const LoginScreen();
      }
      switch ((data['role'] ?? 'customer').toString()) {
        case 'admin': return const AdminPanel();
        case 'shopkeeper': return const ShopkeeperPanel();
        case 'delivery': return const DeliveryPanel();
        default: return const CustomerHome();
      }
    } catch (_) {
      return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: _destination(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      return snapshot.data!;
    },
  );
}

class AdMobLifecycle extends StatefulWidget {
  final Widget child;
  const AdMobLifecycle({super.key, required this.child});

  @override
  State<AdMobLifecycle> createState() => _AdMobLifecycleState();
}

class _AdMobLifecycleState extends State<AdMobLifecycle> with WidgetsBindingObserver {
  bool _wentToBackground = false;
  DateTime? _lastAppOpenAdAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _wentToBackground = true;
    } else if (state == AppLifecycleState.resumed && _wentToBackground) {
      _wentToBackground = false;
      final now = DateTime.now();
      final last = _lastAppOpenAdAt;
      if (last == null || now.difference(last) >= const Duration(hours: 4)) {
        _lastAppOpenAdAt = now;
        AdMobService.showAppOpenAdIfAvailable();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// -------------------------------------------------------------
// LOGIN SCREEN (पूरी तरह चालू व तीनों अलग फॉर्म्स से लिंक)
// -------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final FocusNode passwordFocusNode = FocusNode();
  bool _showPassword = false;
  bool loading = false;
  bool _english = false;
  String? emailError;
  String? passwordError;

  @override
  void initState() {
    super.initState();
    passwordFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Future<void> login() async {
    setState(() {
      emailError = null;
      passwordError = null;
    });
    final enteredEmail = email.text.trim();
    if (enteredEmail.isEmpty) {
      setState(() => emailError = 'ईमेल डालना ज़रूरी है।');
      return;
    }
    if (!RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false).hasMatch(enteredEmail)) {
      setState(() => emailError = 'सही ईमेल एड्रेस डालें।');
      return;
    }
    if (password.text.isEmpty) {
      setState(() => passwordError = 'पासवर्ड डालना ज़रूरी है।');
      return;
    }

    setState(() => loading = true);

    try {
      final result = await auth.signInWithEmailAndPassword(
        email: email.text.trim().toLowerCase(),
        password: password.text,
      );

      await result.user!.reload();
      final verifiedUser = auth.currentUser;
      if (verifiedUser == null || verifiedUser.uid != result.user!.uid) {
        await auth.signOut();
        if (!mounted) return;
        message('लॉगिन सत्र बदल गया है। कृपया दोबारा प्रयास करें।');
        return;
      }
      final doc = await db.collection('users').doc(result.user!.uid).get();

      if (!doc.exists) {
        await auth.signOut();
        if (!mounted) return;
        message('आपकी प्रोफ़ाइल नहीं मिली। कृपया एडमिन से संपर्क करें।');
        return;
      }

      final data = doc.data()!;
      final role = data['role'] ?? 'customer';
      final approved = data['approved'] ?? false;
      final active = data['active'] != false;

      if (!active) {
        await auth.signOut();
        if (!mounted) return;
        message('आपका खाता निष्क्रिय है। सहायता से संपर्क करें।');
        return;
      }
      if (role != 'customer' && approved != true) {
        await auth.signOut();
        if (!mounted) return;
        message('आपके खाते को अभी मंज़ूरी नहीं मिली है।');
        return;
      }

      if (!mounted) return;

      Widget page;
      if (role == 'admin') {
        page = const AdminPanel();
      } else if (role == 'shopkeeper') {
        page = const ShopkeeperPanel();
      } else if (role == 'delivery') {
        page = const DeliveryPanel();
      } else {
        page = CustomerAccountScreen(onHome: () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerHome()),
          (route) => false,
        ));
      }

      TextInput.finishAutofillContext(shouldSave: false);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'invalid-email') {
        setState(() => emailError = 'ईमेल का फॉर्मेट सही नहीं है।');
      } else if (['user-not-found', 'wrong-password', 'invalid-credential'].contains(e.code)) {
        setState(() => passwordError = 'ईमेल या पासवर्ड गलत है।');
      } else if (e.code == 'too-many-requests') {
        message('बहुत बार कोशिश हुई है। कुछ देर बाद दोबारा प्रयास करें।');
      } else if (e.code == 'network-request-failed') {
        message('इंटरनेट कनेक्शन जाँचें।');
      } else {
        message(e.message ?? 'लॉगिन नहीं हो पाया।');
      }
    } catch (e) {
      if (mounted) message('त्रुटि: ${AppLabels.serverError(e)}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> loginWithGoogle() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final pendingGoogleUser = auth.currentUser;
      final hasPendingGoogleSession = pendingGoogleUser?.providerData
              .any((provider) => provider.providerId == 'google.com') ??
          false;
      final user = hasPendingGoogleSession
          ? pendingGoogleUser
          : (await AuthService().loginWithGoogle()).user;
      if (user == null) throw Exception('खाता पहचान नहीं मिली।');
      var doc = await db.collection('users').doc(user.uid).get();
      if (!doc.exists) {
        final nameController = TextEditingController(text: user.displayName ?? '');
        final phoneController = TextEditingController();
        final details = await showDialog<List<String>>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('ग्राहक प्रोफाइल पूरा करें'),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'पूरा नाम')),
              TextField(controller: phoneController, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'मोबाइल नंबर')),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('बाद में')),
              ElevatedButton(onPressed: () => Navigator.pop(ctx, [nameController.text.trim(), phoneController.text.trim()]), child: const Text('सेव करें'))
            ],
          ),
        );
        nameController.dispose(); phoneController.dispose();
        if (details == null) return;
        await WorkerApi.post('/api/registerCustomerProfile', {
          'name': details[0], 'phone': details[1], 'email': user.email ?? '',
        });
        doc = await db.collection('users').doc(user.uid).get();
      }
      if (!doc.exists) throw Exception('प्रोफाइल नहीं बन पाई। सहायता से संपर्क करें।');
      final profile = doc.data() ?? <String, dynamic>{};
      final role = profile['role'] ?? 'customer';
      final approved = profile['approved'] ?? false;
      if (profile['active'] == false) throw Exception('आपका खाता निष्क्रिय है। सहायता से संपर्क करें।');
      if (role != 'customer' && approved != true) throw Exception('आपके खाते को अभी मंजूरी नहीं मिली है।');
      if (!mounted) return;
      final Widget page = role == 'admin' ? const AdminPanel() : role == 'shopkeeper' ? const ShopkeeperPanel() : role == 'delivery' ? const DeliveryPanel() : CustomerAccountScreen(onHome: () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerHome()),
          (route) => false,
        ));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
    } on FirebaseAuthException catch (e) {
      if (mounted) message(e.message ?? 'लॉगिन नहीं हो पाया।');
    } catch (e) {
      if (mounted) message('त्रुटि: ${AppLabels.serverError(e)}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> forgotPassword() async {
    final controller = TextEditingController(text: email.text.trim());
    final enteredEmail = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('पासवर्ड रीसेट करें'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'रजिस्टर्ड ईमेल'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('रद्द करें')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('लिंक भेजें')),
        ],
      ),
    );
    controller.dispose();
    if (enteredEmail == null || enteredEmail.isEmpty) return;
    try {
      await AuthService().resetPassword(enteredEmail);
      if (mounted) message('पासवर्ड रीसेट लिंक ईमेल पर भेज दिया है। Inbox/Spam जाँचें।');
    } on FirebaseAuthException catch (e) {
      if (mounted) message(e.message ?? 'रीसेट लिंक नहीं भेजा जा सका।');
    } catch (e) {
      if (mounted) message('त्रुटि: ${AppLabels.serverError(e)}');
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1110),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 24,
            clipBehavior: Clip.antiAlias,
            color: const Color(0xF20B2025),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFFE23744), width: 1.2)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                children: [
                  Align(alignment: Alignment.centerRight, child: TextButton.icon(
                    onPressed: () => setState(() => _english = !_english),
                    icon: const Icon(Icons.language, size: 18, color: Colors.white70),
                    label: Text(_english ? 'English | हिन्दी' : 'हिन्दी | English', style: const TextStyle(color: Colors.white70)),
                  )),
                  SizedBox(height: 195, width: double.infinity, child: const CinematicLoginScene()),
                  const SizedBox(height: 8),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    InkWell(
                      onTap: () => launchUrl(Uri.parse('https://sanchorebazaar.bg5.net/'), mode: LaunchMode.externalApplication),
                      child: const Text('SANCHORE BAZAAR', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFE23744))),
                    ),
                    const SizedBox(height: 4),
                    const Text('सांचोर का अपना 20-मिनट सुपरस्टोर', style: TextStyle(color: Color(0xFFAAC3CF), fontSize: 13)),
                  ]),
                  const SizedBox(height: 18),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(labelText: _english ? 'Email address' : 'ईमेल पता', errorText: emailError),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: password,
                    focusNode: passwordFocusNode,
                    obscureText: !_showPassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: _english ? 'Password' : 'पासवर्ड',
                      errorText: passwordError,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                        icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: loading ? null : forgotPassword,
                      child: Text(_english ? 'Forgot password?' : 'पासवर्ड भूल गए?', style: const TextStyle(color: Color(0xFFFFB547))),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      child: Text(loading ? 'कृपया प्रतीक्षा करें…' : (_english ? 'Sign in' : 'लॉगिन करें')),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: loading ? null : loginWithGoogle,
                    icon: const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF4285F4))),
                    label: Text(_english ? 'Continue with Google' : 'Google से जारी रखें', style: const TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), side: const BorderSide(color: Colors.white30)),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerRegistrationScreen())),
                    child: Text(_english ? 'New customer? Create account' : 'नए ग्राहक हैं? खाता बनाएँ', style: const TextStyle(color: Color(0xFFE23744))),
                  ),
                  TextButton(
                    onPressed: loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopkeeperRegistrationScreen())),
                    child: Text(_english ? 'Shopkeeper registration' : 'दुकानदार पंजीकरण', style: const TextStyle(color: Colors.white70)),
                  ),
                  TextButton(
                    onPressed: loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeliveryRegistrationScreen())),
                    child: Text(_english ? 'Delivery partner registration' : 'डिलीवरी पार्टनर पंजीकरण', style: const TextStyle(color: Colors.white70)),
                  ),
                  const Divider(color: Colors.white24),
                  OutlinedButton.icon(
                    onPressed: loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerHome(guestMode: true))),
                    icon: const Icon(Icons.storefront_outlined, color: Colors.white),
                    label: Text(_english ? 'Continue as guest' : 'बिना लॉगिन बाज़ार देखें', style: const TextStyle(color: Colors.white)),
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

// -------------------------------------------------------------
// 1. ग्राहक पंजीकरण (CUSTOMER REGISTRATION - अलग पूरा फॉर्म)
// -------------------------------------------------------------
class CustomerRegistrationScreen extends StatefulWidget {
  const CustomerRegistrationScreen({super.key});

  @override
  State<CustomerRegistrationScreen> createState() => _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState extends State<CustomerRegistrationScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool busy = false;
  String? nameError, phoneError, emailError, passwordError, confirmPasswordError;
  bool hidePassword = true, hideConfirmPassword = true;

  Future<void> submit() async {
    setState(() {
      nameError = name.text.trim().length < 2 ? 'कम से कम 2 अक्षर का नाम डालें।' : null;
      phoneError = !RegExp(r'^\d{10}$').hasMatch(phone.text.trim()) ? 'सही 10 अंकों का मोबाइल नंबर डालें।' : null;
      emailError = !RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false).hasMatch(email.text.trim()) ? 'सही ईमेल एड्रेस डालें।' : null;
      passwordError = password.text.length < 6 ? 'पासवर्ड कम से कम 6 अक्षर का होना चाहिए।' : null;
      confirmPasswordError = password.text != confirmPassword.text ? 'दोनों पासवर्ड मेल नहीं खाते।' : null;
    });
    if ([nameError, phoneError, emailError, passwordError, confirmPasswordError].any((e) => e != null)) return;

    setState(() => busy = true);
    try {
      if (!RegistrationOtpSection.isVerified(email.text)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पहले ईमेल पर आया OTP Verify करें।')));
        return;
      }
      final cred = await AuthService().registerCustomer(name: name.text.trim(), phone: phone.text.trim(), email: email.text.trim(), password: password.text);
      if (cred.user != null) {
        await cred.user!.reload();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const CustomerHome()), (route) => false);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('पंजीकरण में समस्या: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    name.dispose(); phone.dispose(); email.dispose(); password.dispose(); confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🛍️ ग्राहक पंजीकरण (Customer Sign Up)')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        TextField(controller: name, decoration: InputDecoration(labelText: 'पूरा नाम *', errorText: nameError)),
        const SizedBox(height: 12),
        TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10, decoration: InputDecoration(labelText: 'मोबाइल नंबर *', errorText: phoneError)),
        const SizedBox(height: 8),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'ईमेल पता *', errorText: emailError)),
        RegistrationOtpSection(email: email.text),
        const SizedBox(height: 12),
        TextField(controller: password, obscureText: hidePassword, decoration: InputDecoration(labelText: 'पासवर्ड (कम से कम 6 अक्षर) *', errorText: passwordError, suffixIcon: IconButton(icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePassword = !hidePassword)))),
        const SizedBox(height: 12),
        TextField(controller: confirmPassword, obscureText: hideConfirmPassword, decoration: InputDecoration(labelText: 'पासवर्ड दोबारा लिखें *', errorText: confirmPasswordError, suffixIcon: IconButton(icon: Icon(hideConfirmPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword)))),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE23744)), onPressed: busy ? null : submit, child: Text(busy ? 'खाता बन रहा है…' : 'ग्राहक खाता बनाएँ →'))),
      ]))),
    ]),
  );
}

// -------------------------------------------------------------
// 2. दुकानदार पंजीकरण (SHOPKEEPER REGISTRATION - अलग पूरा फॉर्म)
// -------------------------------------------------------------
class ShopkeeperRegistrationScreen extends StatefulWidget {
  const ShopkeeperRegistrationScreen({super.key});

  @override
  State<ShopkeeperRegistrationScreen> createState() => _ShopkeeperRegistrationScreenState();
}

class _ShopkeeperRegistrationScreenState extends State<ShopkeeperRegistrationScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final shopName = TextEditingController();
  final shopCategory = TextEditingController();
  final shopAddress = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool saving = false;
  String? nameError, phoneError, emailError, passwordError, confirmPasswordError;
  bool hidePassword = true, hideConfirmPassword = true;

  Future<void> submit() async {
    setState(() {
      nameError = name.text.trim().length < 2 ? 'दुकानदार का नाम लिखें' : null;
      phoneError = !RegExp(r'^\d{10}$').hasMatch(phone.text.trim()) ? '10 अंकों का मोबाइल लिखें' : null;
      emailError = !RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false).hasMatch(email.text.trim()) ? 'सही ईमेल लिखें' : null;
      passwordError = password.text.length < 6 ? 'पासवर्ड कम से कम 6 अक्षर का हो' : null;
      confirmPasswordError = password.text != confirmPassword.text ? 'पासवर्ड मेल नहीं खाते' : null;
    });
    if ([nameError, phoneError, emailError, passwordError, confirmPasswordError].any((e) => e != null)) return;

    setState(() => saving = true);
    try {
      if (!RegistrationOtpSection.isVerified(email.text)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पहले ईमेल पर आया OTP Verify करें।')));
        return;
      }
      await AuthService().registerShopkeeper(name: name.text.trim(), phone: phone.text.trim(), email: email.text.trim(), password: password.text);
      await auth.signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('दुकानदार आवेदन जमा हो गया है! एडमिन की मंज़ूरी के बाद खाता चालू होगा।'), backgroundColor: Color(0xFF087E58)));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('आवेदन में समस्या: $e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    name.dispose(); phone.dispose(); email.dispose(); shopName.dispose(); shopCategory.dispose(); shopAddress.dispose(); password.dispose(); confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🏪 दुकानदार पंजीकरण (Shopkeeper Registration)')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('दुकानदार की निजी जानकारी', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        TextField(controller: name, decoration: InputDecoration(labelText: 'मालिक का पूरा नाम *', errorText: nameError)),
        const SizedBox(height: 10),
        TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10, decoration: InputDecoration(labelText: 'मोबाइल नंबर *', errorText: phoneError)),
        const SizedBox(height: 8),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'ईमेल पता *', errorText: emailError)),
        RegistrationOtpSection(email: email.text),
        const Divider(height: 24),
        const Text('दुकान का विवरण', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        TextField(controller: shopName, decoration: const InputDecoration(labelText: 'दुकान का नाम (जैसे: सांचोर फल भंडार) *')),
        const SizedBox(height: 10),
        TextField(controller: shopCategory, decoration: const InputDecoration(labelText: 'श्रेणी (फल, सब्ज़ी, किराना, डेयरी, बेकरी) *')),
        const SizedBox(height: 10),
        TextField(controller: shopAddress, maxLines: 2, decoration: const InputDecoration(labelText: 'दुकान का पूरा पता / बाज़ार का नाम *')),
        const Divider(height: 24),
        TextField(controller: password, obscureText: hidePassword, decoration: InputDecoration(labelText: 'पासवर्ड *', errorText: passwordError, suffixIcon: IconButton(icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePassword = !hidePassword)))),
        const SizedBox(height: 10),
        TextField(controller: confirmPassword, obscureText: hideConfirmPassword, decoration: InputDecoration(labelText: 'पासवर्ड दोबारा लिखें *', errorText: confirmPasswordError, suffixIcon: IconButton(icon: Icon(hideConfirmPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword)))),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE23744)), onPressed: saving ? null : submit, child: Text(saving ? 'आवेदन जमा हो रहा है…' : 'दुकानदार आवेदन जमा करें →'))),
      ]))),
    ]),
  );
}

// -------------------------------------------------------------
// 3. डिलीवरी पार्टनर पंजीकरण (DELIVERY REGISTRATION - अलग पूरा फॉर्म)
// -------------------------------------------------------------
class DeliveryRegistrationScreen extends StatefulWidget {
  const DeliveryRegistrationScreen({super.key});

  @override
  State<DeliveryRegistrationScreen> createState() => _DeliveryRegistrationScreenState();
}

class _DeliveryRegistrationScreenState extends State<DeliveryRegistrationScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final vehicleType = TextEditingController(text: 'मोटरसाइकिल / बाइक (Bike)');
  final vehicleNumber = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool saving = false;
  String? nameError, phoneError, emailError, passwordError, confirmPasswordError;
  bool hidePassword = true, hideConfirmPassword = true;

  Future<void> submit() async {
    setState(() {
      nameError = name.text.trim().length < 2 ? 'पूरा नाम लिखें' : null;
      phoneError = !RegExp(r'^\d{10}$').hasMatch(phone.text.trim()) ? '10 अंकों का मोबाइल लिखें' : null;
      emailError = !RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false).hasMatch(email.text.trim()) ? 'सही ईमेल लिखें' : null;
      passwordError = password.text.length < 6 ? 'पासवर्ड कम से कम 6 अक्षर का हो' : null;
      confirmPasswordError = password.text != confirmPassword.text ? 'पासवर्ड मेल नहीं खाते' : null;
    });
    if ([nameError, phoneError, emailError, passwordError, confirmPasswordError].any((e) => e != null)) return;

    setState(() => saving = true);
    try {
      if (!RegistrationOtpSection.isVerified(email.text)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पहले ईमेल पर आया OTP Verify करें।')));
        return;
      }
      await AuthService().registerDelivery(name: name.text.trim(), phone: phone.text.trim(), email: email.text.trim(), password: password.text);
      await auth.signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('डिलीवरी पार्टनर आवेदन जमा हो गया है! एडमिन मंज़ूरी के बाद आप ऑर्डर ले सकेंगे।'), backgroundColor: Color(0xFF087E58)));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('आवेदन में समस्या: $e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    name.dispose(); phone.dispose(); email.dispose(); vehicleType.dispose(); vehicleNumber.dispose(); password.dispose(); confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🛵 डिलीवरी पार्टनर पंजीकरण (Delivery Partner)')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('राइडर की निजी जानकारी', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        TextField(controller: name, decoration: InputDecoration(labelText: 'राइडर का पूरा नाम *', errorText: nameError)),
        const SizedBox(height: 10),
        TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10, decoration: InputDecoration(labelText: 'मोबाइल नंबर *', errorText: phoneError)),
        const SizedBox(height: 8),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'ईमेल पता *', errorText: emailError)),
        RegistrationOtpSection(email: email.text),
        const Divider(height: 24),
        const Text('वाहन व डिलीवरी विवरण', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        TextField(controller: vehicleType, decoration: const InputDecoration(labelText: 'वाहन का प्रकार (बाइक / स्कूटी / साइकिल) *')),
        const SizedBox(height: 10),
        TextField(controller: vehicleNumber, decoration: const InputDecoration(labelText: 'गाड़ी का नंबर (वैकल्पिक)')),
        const Divider(height: 24),
        TextField(controller: password, obscureText: hidePassword, decoration: InputDecoration(labelText: 'पासवर्ड *', errorText: passwordError, suffixIcon: IconButton(icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hidePassword = !hidePassword)))),
        const SizedBox(height: 10),
        TextField(controller: confirmPassword, obscureText: hideConfirmPassword, decoration: InputDecoration(labelText: 'पासवर्ड दोबारा लिखें *', errorText: confirmPasswordError, suffixIcon: IconButton(icon: Icon(hideConfirmPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword)))),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF087E58)), onPressed: saving ? null : submit, child: Text(saving ? 'आवेदन जमा हो रहा है…' : 'डिलीवरी पार्टनर आवेदन जमा करें →'))),
      ]))),
    ]),
  );
}
// =========================================================================
// भाग 2 (PART 2 OF 4) - इसे भाग 1 के ठीक नीचे जोड़ें
// =========================================================================

// -------------------------------------------------------------
// CUSTOMER HOME (Zomato UI + लोकेशन पिकर + 5 श्रेणियाँ + AdMob Banners)
// -------------------------------------------------------------
class CustomerHome extends StatefulWidget {
  final bool guestMode;
  const CustomerHome({super.key, this.guestMode = false});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  String selectedFilter = 'all'; 
  String selectedCategory = 'All'; // All, फल, सब्ज़ियाँ, किराना, दूध एवं डेयरी, बेकरी
  String currentLocationName = 'सांचोर (343041)';
  String searchQuery = '';
  final searchController = TextEditingController();

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Text('📍 डिलीवरी लोकेशन चुनें', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
            const SizedBox(height: 6),
            const Center(child: Text('सांचोर में अपने क्षेत्र का चयन करें', style: TextStyle(fontSize: 12, color: Colors.grey))),
            const SizedBox(height: 14),
            _locTile('सांचोर मुख्य बाज़ार', '343041', '🏪 मुख्य बाज़ार (Main Bazaar)'),
            _locTile('चार रास्ता, सांचोर', '343041', '🚦 चार रास्ता सर्कल (Char Rasta Circle)'),
            _locTile('रानीवाड़ा रोड, सांचोर', '343041', '🛣️ रानीवाड़ा रोड (Raniwara Road)'),
            _locTile('थराद रोड बाईपास', '343041', '🚗 थराद रोड / NH-68 बाईपास'),
            _locTile('बाड़मेर रोड मंडी', '343041', '🌾 बाड़मेर रोड व कृषि उपज मंडी'),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _locTile(String name, String pin, String label) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.location_on_outlined, color: Color(0xFFE23744)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
      trailing: Text(pin, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      onTap: () {
        setState(() => currentLocationName = '$name ($pin)');
        Navigator.pop(context);
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Text('🛍️ ', style: TextStyle(fontSize: 22)),
          Text('Sanchore Bazaar', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        ]),
        actions: widget.guestMode ? [
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            icon: const Icon(Icons.login, color: Colors.white),
            label: const Text('लॉगिन', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ] : [
          IconButton(
            tooltip: 'मेरा कार्ट',
            icon: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: CartService().getCart(),
              builder: (context, snap) {
                final count = snap.data?.docs.fold<int>(0, (sum, d) => sum + ((d.data()['quantity'] as num?)?.toInt() ?? 1)) ?? 0;
                return Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  backgroundColor: Colors.white,
                  textColor: const Color(0xFFE23744),
                  child: const Icon(Icons.shopping_cart_outlined),
                );
              },
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartCheckoutScreen())),
          ),
          IconButton(tooltip: 'मेरे ऑर्डर', icon: const Icon(Icons.receipt_long), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerOrdersScreen()))),
          IconButton(tooltip: 'मेरी प्रोफ़ाइल', icon: const Icon(Icons.person_outline), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerAccountScreen(onHome: () => Navigator.of(context).pop())))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // 1. ZOMATO LOCATION PICKER BAR
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD1D5DB)),
              boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Row(children: [
              InkWell(
                onTap: _showLocationPicker,
                child: Row(children: [
                  const Icon(Icons.location_on, color: Color(0xFFE23744), size: 20),
                  const SizedBox(width: 4),
                  Text(currentLocationName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1C1C1C))),
                  const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
                ]),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 22, color: const Color(0xFFE2E2E2)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: (v) => setState(() => searchQuery = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'फल, सब्ज़ी, किराना, दूध खोजें…',
                    hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const Icon(Icons.search, color: Colors.grey),
            ]),
          ),

          // 2. HERO STRIP
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFE23744), Color(0xFFC82333)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('⚡ सांचोर का अपना 20-मिनट एक्सप्रेस सुपरस्टोर', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
              SizedBox(height: 3),
              Text('कश्मीरी सेब, ताज़ी सब्ज़ियाँ, चक्की आटा व शुद्ध देसी दूध - सीधे घर पर।', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),

          // 3. ADMOB LIVE BANNERS (विज्ञापन बैनर)
          if (!widget.guestMode)
            ActiveAdBanners(
              onOpenShop: (shopId, shopName) {
                if (shopId.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShopProductsScreen(
                      shopId: shopId,
                      shopName: shopName,
                    ),
                  ),
                ).then((_) => AdMobService.maybeShowInterstitialAfterShopVisit());
              },
            ),

          // 4. 5 LOCAL CATEGORY BUTTONS
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('श्रेणी के अनुसार सामान (Categories)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _categoryCard('All', '🛍️', 'सभी'),
              _categoryCard('फल', '🍎', 'फल'),
              _categoryCard('सब्ज़ियाँ', '🥬', 'सब्ज़ियाँ'),
              _categoryCard('किराना', '🌾', 'किराना'),
              _categoryCard('दूध एवं डेयरी', '🥛', 'दूध-डेयरी'),
              _categoryCard('बेकरी', '🥐', 'बेकरी'),
            ]),
          ),

          const SizedBox(height: 10),

          // 5. QUICK FILTERS
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              _filterPill('all', '🛍️ सभी'),
              _filterPill('express', '⚡ 15-20 min एक्सप्रेस'),
              _filterPill('bestseller', '🏷️ बेस्टसेलर'),
              _filterPill('rating', '★ 4.5+ टॉप रेटेड'),
            ]),
          ),

          // 6. SHOPS LIST (FILTERED BY CATEGORY & SEARCH)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text('🏪 सांचोर की लोकप्रिय दुकानें (Verified Stores)', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
          ),
          StreamBuilder<QuerySnapshot>(
            stream: db.collection('shops').where('approved', isEqualTo: true).where('active', isEqualTo: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('दुकानों की जानकारी लोड नहीं हो सकी।')));
              if (!snapshot.hasData) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
              final rawShops = snapshot.data!.docs;
              if (rawShops.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('कोई दुकान उपलब्ध नहीं है।'));

              final sortedShops = rawShops.toList()..sort((a, b) {
                bool proActive(QueryDocumentSnapshot doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  final until = _sanchoreDate(d['proUntil']);
                  return d['proStatus'] == 'active' && until != null && until.isAfter(DateTime.now());
                }
                return (proActive(b) ? 1 : 0).compareTo(proActive(a) ? 1 : 0);
              });

              final filteredShops = sortedShops.where((s) {
                final d = s.data() as Map<String, dynamic>;
                final name = (d['name'] ?? '').toString().toLowerCase();
                final cat = (d['category'] ?? '').toString();
                final matchCat = selectedCategory == 'All' || cat.contains(selectedCategory);
                final matchSearch = searchQuery.isEmpty || name.contains(searchQuery) || cat.toLowerCase().contains(searchQuery);
                return matchCat && matchSearch;
              }).toList();

              return Column(
                children: filteredShops.map((s) {
                  final shop = s.data() as Map<String, dynamic>;
                  final isPro = shop['proStatus'] == 'active' && _sanchoreDate(shop['proUntil'])?.isAfter(DateTime.now()) == true;
                  final isDemo = shop['isDemoShop'] == true;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFFFF0F1),
                        child: Text(
                          shop['name']?.toString().isNotEmpty == true ? shop['name'].toString().substring(0, 1) : '🏪',
                          style: const TextStyle(color: Color(0xFFE23744), fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                      title: Row(children: [
                        Expanded(child: Text(shop['name'] ?? 'दुकान', style: const TextStyle(fontWeight: FontWeight.w800))),
                        if (isDemo) Container(margin: const EdgeInsets.only(right: 5), padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFFFE8C2), borderRadius: BorderRadius.circular(6)), child: const Text('TEST', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF8A4B00)))),
                        if (isPro) Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFFFF1C9), borderRadius: BorderRadius.circular(6)), child: const Text('PRO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF946200)))),
                      ]),
                      subtitle: Text('${shop['category'] ?? 'किराना'} • ${shop['address'] ?? 'सांचोर'} • 15-25 min'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFE23744)),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShopProductsScreen(
                            shopId: s.id,
                            shopName: shop['name'] ?? 'दुकान',
                          ),
                        ),
                      ).then((_) => AdMobService.maybeShowInterstitialAfterShopVisit()),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: widget.guestMode ? const SizedBox.shrink() : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: OrderService().customerOrders(),
        builder: (context, ordersSnap) {
          if (!ordersSnap.hasData || ordersSnap.hasError) return const SizedBox.shrink();
          final active = ordersSnap.data!.docs.where((d) {
            final status = (d.data()['status'] ?? 'placed').toString().toLowerCase();
            return !['delivered', 'cancelled', 'canceled', 'rejected', 'payment_failed', 'failed'].contains(status);
          }).toList()..sort((a, b) {
            final av = a.data()['createdAt']; final bv = b.data()['createdAt'];
            final ad = av is Timestamp ? av.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
            final bd = bv is Timestamp ? bv.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
            return bd.compareTo(ad);
          });

          if (active.isEmpty) return const SizedBox.shrink();
          final order = active.first;
          final status = (order.data()['status'] ?? 'placed').toString().toLowerCase();

          return SafeArea(
            top: false,
            child: Material(
              color: const Color(0xFF102A43),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerOrderDetailScreen(orderId: order.id))),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(children: [
                    const CircleAvatar(backgroundColor: Color(0xFF087E58), child: Icon(Icons.delivery_dining, color: Colors.white)),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(AppLabels.effectiveOrderStatus(status, deliveryBoyId: order.data()['deliveryBoyId']), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                      const Text('ऑर्डर की लाइव स्थिति देखने के लिए यहाँ टैप करें', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    ])),
                    const Icon(Icons.chevron_right, color: Colors.white),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _categoryCard(String catKey, String emoji, String title) {
    final active = selectedCategory == catKey;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = catKey),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFFF0F1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? const Color(0xFFE23744) : const Color(0xFFE5E7EB), width: active ? 1.5 : 1),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 3),
          Text(title, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w900 : FontWeight.w700, color: active ? const Color(0xFFE23744) : const Color(0xFF1C1C1C))),
        ]),
      ),
    );
  }

  Widget _filterPill(String key, String title) {
    final active = selectedFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: active,
        label: Text(title, style: TextStyle(color: active ? Colors.white : const Color(0xFF374151), fontWeight: FontWeight.w800, fontSize: 12)),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFE23744),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: active ? const Color(0xFFE23744) : const Color(0xFFE5E7EB))),
        onSelected: (_) => setState(() => selectedFilter = key),
      ),
    );
  }
}

// -------------------------------------------------------------
// SHOP PRODUCTS SCREEN (1-दुकान कार्ट लॉक व कार्ट बदलें डायलॉग)
// -------------------------------------------------------------
class ShopProductsScreen extends StatefulWidget {
  final String shopId, shopName;

  const ShopProductsScreen(
      {super.key, required this.shopId, required this.shopName});

  @override
  State<ShopProductsScreen> createState() => _ShopProductsScreenState();
}

class _ShopProductsScreenState extends State<ShopProductsScreen> {
  final db = FirebaseFirestore.instance;
  final cart = CartService();

  Future<void> add(Map<String, dynamic> p, String id) async {
    final price = (p['price'] as num?)?.toDouble() ?? 0;
    final unit = (p['unit'] ?? 'नग').toString();
    final stock = (p['stock'] as num?)?.toInt() ?? 0;
    if (stock < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('यह सामान अभी स्टॉक में उपलब्ध नहीं है।')),
      );
      return;
    }

    if (auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ऑर्डर करने के लिए पहले लॉगिन करें।')));
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    // 1-STORE CART SAFETY RULE WITH REPLACE MODAL:
    final currentCart = await cart.getCart().first;
    if (currentCart.docs.isNotEmpty) {
      final existingShopId = (currentCart.docs.first.data()['shopId'] ?? '').toString();
      if (existingShopId.isNotEmpty && existingShopId != widget.shopId) {
        final replace = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Row(children: [Text('🏪 '), Text('कार्ट का सामान बदलें?')]),
            content: Text('आपके कार्ट में पहले से दूसरी दुकान का सामान है। एक समय में केवल एक ही दुकान से सामान जोड़ सकते हैं।\n\nक्या आप पुराना कार्ट खाली करके "${widget.shopName}" से यह सामान जोड़ना चाहते हैं?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('नहीं, रहने दें')),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744)),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('हाँ, कार्ट बदलें'),
              ),
            ],
          ),
        );
        if (replace != true) return;
        await cart.clearCart();
      }
    }

    var quantity = 1;
    final selectedQuantity = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: ColoredBox(
                          color: const Color(0xFFE8F4EE),
                          child: Center(
                            child: ProductVisual(
                              value: p['productEmoji']?.toString(),
                              name: p['name']?.toString(),
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (p['name'] ?? 'सामान').toString(),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text('₹${price.toStringAsFixed(2)} / $unit'),
                          Text('उपलब्ध: $stock ${AppLabels.unitLabel(unit)}',
                              style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('कितनी मात्रा चाहिए?',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: quantity > 1
                              ? () => setSheetState(() => quantity--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(
                          width: 34,
                          child: Text('$quantity',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                        ),
                        IconButton.filledTonal(
                          onPressed: quantity < stock
                              ? () => setSheetState(() => quantity++)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('सामान का कुल मूल्य',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                      '₹${(price * quantity).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF087E58),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheetContext, quantity),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744), foregroundColor: Colors.white),
                    child: const Text('कार्ट में जोड़ें'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (selectedQuantity == null || !mounted) return;
    try {
      await cart.addItem(
        productId: id,
        shopId: widget.shopId,
        name: (p['name'] ?? 'सामान').toString(),
        price: price,
        quantity: selectedQuantity,
        unit: unit,
        imageUrl: p['imageUrl']?.toString(),
        productEmoji: p['productEmoji']?.toString(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$selectedQuantity $unit कार्ट में जुड़ गया'),
            backgroundColor: const Color(0xFF087E58),
            duration: const Duration(milliseconds: 1400),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLabels.serverError(e))));
      }
    }
  }

  String stockCountLabel(Map<String, dynamic> p, String unit) {
    final stock = (p['stock'] as num?)?.toInt() ?? 0;
    return '₹${p['price']} / ${AppLabels.unitLabel(unit)}  •  ${stock > 0 && p['active'] == true ? 'केवल $stock उपलब्ध' : 'स्टॉक समाप्त'}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.shopName), actions: auth.currentUser == null ? [
        TextButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())), icon: const Icon(Icons.login), label: const Text('लॉगिन')),
      ] : [
        IconButton(
          icon: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: cart.getCart(),
            builder: (context, snap) {
              final count = snap.data?.docs.fold<int>(0, (sum, d) => sum + ((d.data()['quantity'] as num?)?.toInt() ?? 1)) ?? 0;
              return Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                backgroundColor: Colors.white,
                textColor: const Color(0xFFE23744),
                child: const Icon(Icons.shopping_cart),
              );
            },
          ),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartCheckoutScreen())),
        ),
      ]),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db
              .collection('products')
              .where('shopId', isEqualTo: widget.shopId)
              .where('active', isEqualTo: true)
              .snapshots(),
          builder: (context, s) {
            if (s.hasError) {
              return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('सामान की सूची लोड नहीं हो सकी।\nकृपया दोबारा प्रयास करें।', textAlign: TextAlign.center)));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.data!.docs.isEmpty) {
              return const Center(
                  child: Text('इस दुकान पर अभी कोई सामान उपलब्ध नहीं है।'));
            }

            return ListView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                children: s.data!.docs.map((d) {
              final p = d.data();
              final unit = (p['unit'] ?? 'नग').toString();
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: ColoredBox(
                          color: const Color(0xFFE8F4EE),
                          child: Center(
                            child: ProductVisual(
                              value: p['productEmoji']?.toString(),
                              name: p['name']?.toString(),
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                    ),
                    title: Text(p['name'] ?? 'सामान', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(stockCountLabel(p, unit)),
                    trailing: FilledButton.icon(
                      onPressed: ((p['stock'] as num?)?.toInt() ?? 0) > 0 && p['active'] == true ? () => add(p, d.id) : null,
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744), foregroundColor: Colors.white),
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: Text(((p['stock'] as num?)?.toInt() ?? 0) > 0 && p['active'] == true ? 'जोड़ें' : 'स्टॉक समाप्त'),
                    ),
                  ),
                ),
              );
            }).toList());
          }));
}
// =========================================================================
// भाग 3 (PART 3 OF 4) - इसे भाग 2 के ठीक नीचे जोड़ें
// =========================================================================

class CartCheckoutScreen extends StatefulWidget {
  const CartCheckoutScreen({super.key});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final cart = CartService(), orders = OrderService();
  final customerName = TextEditingController();
  final customerPhone = TextEditingController();
  final house = TextEditingController();
  final street = TextEditingController();
  final area = TextEditingController();
  final landmark = TextEditingController();
  final city = TextEditingController();
  final district = TextEditingController();
  final stateName = TextEditingController(text: 'Rajasthan');
  final pinCode = TextEditingController();
  Position? checkoutPosition;
  bool busy = false;
  String paymentMethod = 'cod';
  final couponController = TextEditingController();
  String appliedCoupon = '';
  double couponDiscount = 0;
  bool couponBusy = false;
  bool useWalletPoints = false;
  int walletBalancePoints = 0;
  int checkoutStep = 0;
  String selectedAddressId = '';
  bool checkingAddress = false;
  int riderTip = 0; // Rider Tip (₹10, ₹20, ₹30)
  final Map<String, bool> addressDeliveryStatus = {}; 

  @override
  void initState() {
    super.initState();
    _loadCustomerProfile();
  }

  Future<void> _loadCustomerProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = doc.data() ?? {};
      customerName.text = (data['name'] ?? user.displayName ?? '').toString();
      customerPhone.text = (data['phone'] ?? '').toString();
      walletBalancePoints = (data['pointsBalance'] as num?)?.toInt() ?? 0;
      final savedAddress = data['defaultAddress'];
      if (savedAddress is Map) {
        house.text = (savedAddress['house'] ?? '').toString();
        street.text = (savedAddress['street'] ?? '').toString();
        area.text = (savedAddress['area'] ?? '').toString();
        landmark.text = (savedAddress['landmark'] ?? '').toString();
        city.text = (savedAddress['city'] ?? 'सांचोर').toString();
        district.text = (savedAddress['district'] ?? 'सांचोर').toString();
        stateName.text = (savedAddress['state'] ?? 'Rajasthan').toString();
        pinCode.text = (savedAddress['pinCode'] ?? '343041').toString();
        final lat = savedAddress['latitude'], lon = savedAddress['longitude'];
        if (lat is num && lon is num) {
          checkoutPosition = Position(
            longitude: lon.toDouble(),
            latitude: lat.toDouble(),
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> applyCoupon(double amount) async {
    if (couponController.text.trim().isEmpty) return;
    setState(() => couponBusy = true);
    try {
      final result = await CouponService().validateCoupon(code: couponController.text, orderAmount: amount);
      if (!mounted) return;
      if (result == null) {
        throw Exception('कूपन की जाँच नहीं हो सकी।');
      }
      final discountValue = result['discount'];
      if (discountValue is! num) {
        throw Exception('कूपन की छूट की जानकारी सही नहीं है।');
      }
      setState(() {
        appliedCoupon = (result['code'] ?? '').toString();
        couponDiscount = discountValue.toDouble();
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('कूपन लागू हो गया। ₹${couponDiscount.toStringAsFixed(2)} की छूट मिली।')));
    } catch (e) {
      if (mounted) {
        setState(() { appliedCoupon = ''; couponDiscount = 0; });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLabels.serverError(e))));
      }
    } finally {
      if (mounted) setState(() => couponBusy = false);
    }
  }

  String get fullAddress => [house.text, street.text, area.text, landmark.text, city.text, district.text, stateName.text, pinCode.text].where((x) => x.trim().isNotEmpty).join(', ');

  // HIGH ACCURACY GPS REVERSE GEOCODING (मकान, दुकान, लैंडमार्क व कस्बा ऑटो-डिटेक्ट)
  Future<void> useCurrentLocation() async {
    setState(() => busy = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception('फ़ोन का GPS चालू करें।');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) throw Exception('ऐप को लोकेशन की अनुमति दें।');

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '${position.latitude}',
        'lon': '${position.longitude}',
        'zoom': '18',
        'addressdetails': '1',
        'accept-language': 'hi,en'
      });
      final response = await http.get(uri, headers: {'User-Agent': 'SanchoreBazaarApp/1.0 (delivery address lookup)'}).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final a = (data['address'] as Map?)?.cast<String, dynamic>() ?? {};

        final poi = (data['name'] ?? a['amenity'] ?? a['building'] ?? a['shop'] ?? a['school'] ?? a['office'] ?? '').toString().trim();
        final road = (a['road'] ?? a['residential'] ?? a['pedestrian'] ?? a['street'] ?? '').toString().trim();
        final subLocality = (a['suburb'] ?? a['neighbourhood'] ?? a['quarter'] ?? '').toString().trim();
        final villageKasba = (a['village'] ?? a['hamlet'] ?? a['town'] ?? a['city'] ?? 'सांचोर').toString().trim();
        final detectedPin = (a['postcode'] ?? '343041').toString().replaceAll(RegExp(r'\D'), '');

        house.text = poi.isNotEmpty ? poi : (a['house_number'] ?? '').toString();
        street.text = road;
        area.text = subLocality;
        landmark.text = (poi.isNotEmpty && poi != house.text) ? poi : '';
        city.text = villageKasba;
        district.text = (a['state_district'] ?? a['county'] ?? 'सांचोर').toString();
        stateName.text = (a['state'] ?? 'Rajasthan').toString();
        pinCode.text = detectedPin.length == 6 ? detectedPin : '343041';
      }

      if (!mounted) return;
      setState(() => checkoutPosition = position);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('✓ सटीक GPS लोकेशन से पता भर दिया गया है!'),
        backgroundColor: Color(0xFF087E58),
      ));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('लोकेशन से पता नहीं मिल सका। कृपया पता स्वयं भरें।')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _changeCartQuantity(String productId, int quantity) async {
    try {
      if (quantity <= 0) {
        await cart.removeItem(productId);
      } else {
        await cart.updateQuantity(productId: productId, quantity: quantity);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> checkout(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final pin = pinCode.text.trim();
    if (customerName.text.trim().length < 2 || customerPhone.text.replaceAll(RegExp(r'\D'), '').length < 10 || fullAddress.trim().length < 10 || !RegExp(r'^\d{6}$').hasMatch(pin)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पूरा पता, 6 अंकों का PIN, नाम और 10 अंकों का मोबाइल नंबर भरें।')));
      return;
    }
    final lat = checkoutPosition?.latitude;
    final lon = checkoutPosition?.longitude;

    final groups = <String, List<Map<String, dynamic>>>{};

    for (final d in docs) {
      final x = d.data();
      final shop = (x['shopId'] ?? '').toString();
      groups.putIfAbsent(shop, () => []).add(
          {'productId': x['productId'] ?? d.id, 'quantity': x['quantity']});
    }

    setState(() => busy = true);

    try {
      for (final item in docs) {
        final productId = (item.data()['productId'] ?? item.id).toString();
        final live = await db.collection('products').doc(productId).get();
        final data = live.data() ?? <String, dynamic>{};
        final stock = (data['stock'] as num?)?.toInt() ?? 0;
        final wanted = (item.data()['quantity'] as num?)?.toInt() ?? 0;
        if (!live.exists || data['active'] != true || stock < wanted) {
          throw Exception('${data['name'] ?? item.data()['name'] ?? 'एक सामान'} में केवल $stock उपलब्ध हैं। कार्ट में मात्रा बदलें या सामान हटाएँ।');
        }
      }

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await WorkerApi.post('/api/updateCustomerProfile', {
          'name': customerName.text.trim(),
          'phone': customerPhone.text.trim(),
          'defaultAddress': {
            'house': house.text.trim(),
            'street': street.text.trim(),
            'area': area.text.trim(),
            'landmark': landmark.text.trim(),
            'city': city.text.trim(),
            'district': district.text.trim(),
            'state': stateName.text.trim(),
            'pinCode': pin,
            'latitude': lat,
            'longitude': lon,
            'fullAddress': fullAddress,
          },
        });
      }

      final created = await orders.createMultiShopOrder(
        groups: groups.entries.map((e) => {'shopId': e.key, 'items': e.value}).toList(),
        address: fullAddress,
        customerName: customerName.text.trim(),
        customerPhone: customerPhone.text.trim(),
        latitude: lat,
        longitude: lon,
        pinCode: pin,
        paymentMethod: paymentMethod,
        couponCode: appliedCoupon,
        useWalletPoints: useWalletPoints,
      );

      final paymentSessionId = (created['paymentSessionId'] ?? '').toString();
      if (paymentMethod == 'paytm' && paymentSessionId.isNotEmpty) {
        final payment = await PaymentService().initiatePaytm(paymentSessionId);
        if (!mounted) return;
        final paid = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => PaytmCheckoutScreen(
          checkoutUrl: payment['checkoutUrl'].toString(), sessionId: paymentSessionId,
        )));
        if (paid != true) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('भुगतान की पुष्टि बाकी है।')));
          return;
        }
      }

      await cart.clearCart();
      if (mounted) {
        final orderIds = (created['orderIds'] is List)
            ? (created['orderIds'] as List).map((e) => e.toString()).toList()
            : <String>[(created['orderId'] ?? '').toString()].where((e) => e.isNotEmpty).toList();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DigitalBillScreen(
              bill: {
                'orderId': orderIds.isNotEmpty ? orderIds.first : 'SB-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                'customerName': customerName.text.trim(),
                'customerPhone': customerPhone.text.trim(),
                'address': fullAddress,
                'paymentMethod': paymentMethod,
                'items': docs.map((d) => d.data()).toList(),
                'total': ((created['customerTotal'] ?? created['grandTotal'] ?? 0) + riderTip).toString(),
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ऑर्डर पूरा नहीं हो सका। ${AppLabels.serverError(e)}')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    customerName.dispose();
    customerPhone.dispose();
    house.dispose();
    street.dispose();
    area.dispose();
    landmark.dispose();
    city.dispose();
    district.dispose();
    stateName.dispose();
    pinCode.dispose();
    couponController.dispose();
    super.dispose();
  }

  void _selectSavedAddress(String id, Map<String, dynamic> a) {
    customerName.text = (a['customerName'] ?? a['name'] ?? customerName.text).toString();
    customerPhone.text = (a['phone'] ?? customerPhone.text).toString();
    house.text = (a['house'] ?? '').toString();
    street.text = (a['street'] ?? '').toString();
    area.text = (a['area'] ?? '').toString();
    landmark.text = (a['landmark'] ?? '').toString();
    city.text = (a['city'] ?? 'सांचोर').toString();
    district.text = (a['district'] ?? 'सांचोर').toString();
    stateName.text = (a['state'] ?? 'Rajasthan').toString();
    pinCode.text = (a['pinCode'] ?? '343041').toString();
    final loc = a['location'];
    final lat = a['latitude'] ?? (loc is GeoPoint ? loc.latitude : null);
    final lon = a['longitude'] ?? (loc is GeoPoint ? loc.longitude : null);
    if (lat is num && lon is num) {
      checkoutPosition = Position(
        longitude: lon.toDouble(),
        latitude: lat.toDouble(),
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
      selectedAddressId = id;
    } else {
      checkoutPosition = null;
      selectedAddressId = id;
    }
    setState(() {});
  }

  Future<void> _addAddress() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerAccountScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _checkAndSelectAddress(String id, Map<String, dynamic> address, {double? latitude, double? longitude}) async {
    setState(() => checkingAddress = true);
    try {
      final available = await ServiceAreaService().isLocationServiceable(
        pinCode: (address['pinCode'] ?? '').toString(),
        latitude: latitude,
        longitude: longitude,
      );
      if (!mounted) return;
      setState(() => addressDeliveryStatus[id] = available);
      if (available) {
        _selectSavedAddress(id, address);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('इस पते पर अभी सांचौर बाज़ार की डिलीवरी उपलब्ध नहीं है।')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('डिलीवरी क्षेत्र की जाँच नहीं हो सकी। ${AppLabels.serverError(e)}')));
    } finally {
      if (mounted) setState(() => checkingAddress = false);
    }
  }

  Future<bool> _customerAndShopCodAllowed(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final user = auth.currentUser;
    if (user == null) return false;
    final profile = await db.collection('users').doc(user.uid).get();
    final customer = profile.data() ?? <String, dynamic>{};
    if (customer['codEnabled'] == false || customer['codDisabled'] == true) return false;
    final shopIds = docs.map((d) => (d.data()['shopId'] ?? '').toString()).where((id) => id.isNotEmpty).toSet();
    for (final shopId in shopIds) {
      final shop = await db.collection('shops').doc(shopId).get();
      final data = shop.data() ?? <String, dynamic>{};
      if (!shop.exists || data['codEnabled'] == false || data['codDisabled'] == true) return false;
    }
    return true;
  }

  Future<void> _continueStep(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, double total) async {
    // नियम: न्यूनतम ₹99 ऑर्डर नियम
    if (total < 99) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚡ न्यूनतम ऑर्डर ₹99 होना चाहिए। कृपया थोड़ा और सामान जोड़ें।'),
          backgroundColor: Color(0xFFE23744),
        ),
      );
      return;
    }

    if (checkoutStep == 0) {
      setState(() => checkoutStep = 1);
      return;
    }
    if (checkoutStep == 1) {
      setState(() => checkoutStep = 2);
      return;
    }
    if (checkoutStep == 2) {
      if (fullAddress.trim().length < 10 || !RegExp(r'^\d{6}$').hasMatch(pinCode.text.trim())) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('डिलीवरी के लिए सेव किया हुआ पता चुनें या GPS से पूरा पता भरें।')));
        return;
      }
      setState(() => checkingAddress = true);
      try {
        final available = await ServiceAreaService().isLocationServiceable(
          pinCode: pinCode.text.trim(),
          latitude: checkoutPosition?.latitude,
          longitude: checkoutPosition?.longitude,
        );
        if (!mounted) return;
        if (!available) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('इस पते पर अभी डिलीवरी उपलब्ध नहीं है। दूसरा पता चुनें।')));
          return;
        }
        setState(() => checkoutStep = 3);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('डिलीवरी क्षेत्र की जाँच नहीं हो सकी। ${AppLabels.serverError(e)}')));
      } finally {
        if (mounted) setState(() => checkingAddress = false);
      }
      return;
    }
    checkout(docs);
  }

  Widget _stepHeader() {
    const labels = ['कार्ट', 'कूपन', 'पता', 'भुगतान'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(children: List.generate(4, (i) {
        final active = i <= checkoutStep;
        return Expanded(child: Row(children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: active ? const Color(0xFFE23744) : const Color(0xFFE6EAE8),
            child: Text('${i + 1}', style: TextStyle(color: active ? Colors.white : Colors.black54, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 5),
          Flexible(child: Text(labels[i], overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: active ? const Color(0xFFE23744) : Colors.black54))),
          if (i != 3) Expanded(child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: 5), color: i < checkoutStep ? const Color(0xFFE23744) : const Color(0xFFE6EAE8))),
        ]));
      })),
    );
  }

  Widget _couponCard(String code, Map<String, dynamic> data, double total) {
    final type = (data['discountType'] ?? '').toString();
    final value = (data['discountValue'] as num?)?.toDouble() ?? 0;
    final minimum = (data['minimumOrder'] as num?)?.toDouble() ?? 0;
    final title = type == 'percentage' ? '${value.toStringAsFixed(0)}% की छूट' : '₹${value.toStringAsFixed(0)} की छूट';
    final eligible = total >= minimum;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFFFF0F1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.local_offer_outlined, color: Color(0xFFE23744))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            Text(code, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFE23744))),
            Text(minimum > 0 && total < minimum ? '₹${(minimum - total).toStringAsFixed(0)} और जोड़ें, फिर यह ऑफर मिलेगा' : minimum > 0 ? 'कम से कम ₹${minimum.toStringAsFixed(0)} की खरीद पर' : 'सभी योग्य ऑर्डर पर', style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ])),
          TextButton(onPressed: !eligible || couponBusy ? null : () { couponController.text = code; applyCoupon(total); }, child: Text(appliedCoupon == code ? 'लागू है' : 'लागू करें')),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(checkoutStep == 0 ? 'आपका कार्ट' : checkoutStep == 1 ? 'कूपन और ऑफर' : checkoutStep == 2 ? 'डिलीवरी का पता' : 'भुगतान का तरीका'),
      leading: checkoutStep > 0 ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => checkoutStep--)) : null,
      actions: [
        if (checkoutStep == 0)
          TextButton(
            onPressed: () async {
              await cart.clearCart();
              if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
            },
            child: const Text('खाली करें', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
      ],
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: cart.getCart(),
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('कार्ट लोड नहीं हुआ'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final docs = s.data!.docs;

        // नियम: कार्ट खाली होते ही अपने-आप होम स्क्रीन पर लौट जाएँ
        if (docs.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('कार्ट खाली हो गया है।'), duration: Duration(seconds: 1)));
            }
          });
          return const Center(child: Text('आपका कार्ट खाली है'));
        }

        final total = docs.fold<double>(0, (sum, d) {
          final item = d.data();
          return sum + ((item['price'] as num?)?.toDouble() ?? 0) * ((item['quantity'] as num?)?.toInt() ?? 0);
        });
        final payablePreview = (total - couponDiscount).clamp(0, total).toDouble();
        final maxWalletDiscount = (payablePreview < total * 0.25 ? payablePreview : total * 0.25);
        final maxWalletPoints = (maxWalletDiscount * 100).floor();
        final previewRedeemPoints = walletBalancePoints < maxWalletPoints ? walletBalancePoints : maxWalletPoints;
        final walletPreviewDiscount = useWalletPoints ? previewRedeemPoints / 100 : 0.0;
        final displayPayablePreview = (payablePreview - walletPreviewDiscount + riderTip).clamp(0.0, payablePreview + riderTip).toDouble();

        return Column(children: [
          _stepHeader(),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 18), children: [
            if (checkoutStep == 0) ...[
              Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('आपके चुने हुए सामान', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                ...docs.map((d) {
                  final x = d.data();
                  final quantity = (x['quantity'] as num?)?.toInt() ?? 1;
                  final price = (x['price'] as num?)?.toDouble() ?? 0;
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
                    CircleAvatar(backgroundColor: const Color(0xFFFFF0F1), child: Text(x['productEmoji']?.toString() ?? '🛍️', style: const TextStyle(fontSize: 22))),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((x['name'] ?? 'सामान').toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('₹${price.toStringAsFixed(2)} × $quantity', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      Text('₹${(price * quantity).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ])),
                    IconButton(onPressed: () => _changeCartQuantity(d.id, quantity - 1), icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFE23744))),
                    Text('$quantity', style: const TextStyle(fontWeight: FontWeight.w900)),
                    IconButton(onPressed: () => _changeCartQuantity(d.id, quantity + 1), icon: const Icon(Icons.add_circle_outline, color: Color(0xFFE23744))),
                    IconButton(onPressed: () => cart.removeItem(d.id), icon: const Icon(Icons.delete_outline, color: Colors.grey)),
                  ]));
                }),
                const Divider(),
                InkWell(onTap: () => Navigator.pop(context), child: const Padding(padding: EdgeInsets.symmetric(vertical: 9), child: Row(children: [Icon(Icons.add_circle_outline, color: Color(0xFFE23744)), SizedBox(width: 8), Text('और सामान जोड़ें', style: TextStyle(color: Color(0xFFE23744), fontWeight: FontWeight.w900))]))),
              ]))),
              Card(child: ListTile(leading: const Icon(Icons.lock_outline, color: Color(0xFF087E58)), title: const Text('100% सुरक्षित ऑर्डर'), subtitle: const Text('आगे बढ़ने पर कूपन, पता और भुगतान चुनें।'))),
            ],
            if (checkoutStep == 1) ...[
              Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFFFF0F1), borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('हर ऑर्डर पर बचत करें', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFFE23744))), const SizedBox(height: 4), Text('आपके सामान का कुल ₹${total.toStringAsFixed(2)} है। उपलब्ध कूपन लगाएँ।') ])),
              const SizedBox(height: 12),
              Card(child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: TextField(controller: couponController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(isDense: true, hintText: 'कूपन कोड डालें'))), const SizedBox(width: 8), FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744)), onPressed: couponBusy ? null : () => applyCoupon(total), child: Text(couponBusy ? 'जाँच...' : 'लागू करें'))]))),
              if (appliedCoupon.isNotEmpty) Card(color: const Color(0xFFE8F4EE), child: ListTile(leading: const Icon(Icons.verified, color: Color(0xFF087E58)), title: Text('$appliedCoupon लागू हो गया'), subtitle: Text('आपकी बचत ₹${couponDiscount.toStringAsFixed(2)}'), trailing: IconButton(onPressed: () => setState(() { appliedCoupon = ''; couponDiscount = 0; couponController.clear(); }), icon: const Icon(Icons.close)))),
              const SizedBox(height: 8),
              const Text('आपके लिए उपलब्ध ऑफर', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('coupons').where('active', isEqualTo: true).snapshots(), builder: (context, coupons) {
                if (coupons.hasError) return const Padding(padding: EdgeInsets.all(12), child: Text('ऑफर अभी लोड नहीं हो पाए।'));
                if (!coupons.hasData) return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator()));
                final eligibleCoupons = coupons.data!.docs.where((d) {
                  final end = d.data()['endAt'];
                  final now = DateTime.now();
                  final endDate = end is Timestamp ? end.toDate() : end is String ? DateTime.tryParse(end) : null;
                  return endDate == null || !now.isAfter(endDate);
                }).toList();
                if (eligibleCoupons.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('अभी कोई सक्रिय कूपन उपलब्ध नहीं है।')));
                return Column(children: eligibleCoupons.map((d) => _couponCard(d.id, d.data(), total)).toList());
              }),
            ],
            if (checkoutStep == 2) ...[
              Card(color: const Color(0xFFFFF0F1), child: const Padding(padding: EdgeInsets.all(13), child: Row(children: [Icon(Icons.location_on, color: Color(0xFFE23744)), SizedBox(width: 9), Expanded(child: Text('वह पता चुनें जहाँ सांचौर बाज़ार डिलीवरी कर सके।', style: TextStyle(fontWeight: FontWeight.w700)))]))),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('सेव किए हुए पते', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)), TextButton.icon(onPressed: _addAddress, icon: const Icon(Icons.add), label: const Text('नया पता'))]),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('users').doc(auth.currentUser!.uid).collection('addresses').orderBy('createdAt', descending: true).snapshots(), builder: (context, saved) {
                if (!saved.hasData) return const Center(child: CircularProgressIndicator());
                return Column(children: saved.data!.docs.map((doc) {
                  final a = doc.data();
                  final loc = a['location'];
                  final lat = a['latitude'] ?? (loc is GeoPoint ? loc.latitude : null);
                  final lon = a['longitude'] ?? (loc is GeoPoint ? loc.longitude : null);
                  final hasCoords = lat is num && lon is num;
                  final hasPin = RegExp(r'^\d{6}$').hasMatch((a['pinCode'] ?? '').toString());
                  final selected = selectedAddressId == doc.id;
                  final status = addressDeliveryStatus[doc.id];
                  final label = !hasPin ? '6 अंकों का PIN कोड जोड़ें' : status == null ? 'टैप करके डिलीवरी क्षेत्र जाँचें' : status ? 'डिलीवरी उपलब्ध' : 'इस पते पर डिलीवरी उपलब्ध नहीं';
                  final statusColor = status == true ? const Color(0xFF087E58) : status == false ? Colors.redAccent : Colors.black54;

                  return Card(child: InkWell(onTap: hasPin && !checkingAddress ? () => _checkAndSelectAddress(doc.id, a, latitude: hasCoords ? (lat as num).toDouble() : null, longitude: hasCoords ? (lon as num).toDouble() : null) : null, child: Padding(padding: const EdgeInsets.all(12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? const Color(0xFFE23744) : Colors.black45), const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((a['label'] ?? 'घर').toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text((a['address'] ?? '').toString(), style: const TextStyle(fontSize: 13)),
                      Text('फोन: ${(a['phone'] ?? customerPhone.text).toString()}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      const SizedBox(height: 5),
                      Text(checkingAddress ? 'जाँच जारी है…' : label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: statusColor)),
                    ])),
                    if (selected) const Icon(Icons.check_circle, color: Color(0xFF087E58)),
                  ]))));
                }).toList());
              }),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFE23744))),
                  onPressed: busy ? null : useCurrentLocation,
                  icon: const Icon(Icons.my_location, color: Color(0xFFE23744)),
                  label: const Text('वर्तमान GPS से सटीक मकान, दुकान व लैंडमार्क लें', style: TextStyle(color: Color(0xFFE23744), fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(controller: house, decoration: const InputDecoration(labelText: 'मकान नं., फ्लैट या दुकान का नाम *')),
              const SizedBox(height: 8),
              TextField(controller: street, decoration: const InputDecoration(labelText: 'गली, मोहल्ला या सड़क का नाम *')),
              const SizedBox(height: 8),
              TextField(controller: landmark, decoration: const InputDecoration(labelText: 'नजदीकी प्रसिद्ध लैंडमार्क (जैसे स्कूल, मंदिर, बैंक)')),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: city, decoration: const InputDecoration(labelText: 'शहर / कस्बा *'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: pinCode, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: 'पिन कोड *'))),
              ]),
            ],
            if (checkoutStep == 3) ...[
              Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('📍 डिलीवरी यहाँ होगी', style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(fullAddress),
                Text('${customerName.text} • ${customerPhone.text}', style: const TextStyle(color: Colors.black54)),
              ]))),
              const SizedBox(height: 10),

              // RIDER TIP WIDGET (डिलीवरी राइडर को टिप)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('🛵 डिलीवरी पार्टनर को टिप दें (वैकल्पिक)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 6),
                    Row(children: [
                      _tipChip(0, 'कोई नहीं'),
                      _tipChip(10, '₹10'),
                      _tipChip(20, '₹20'),
                      _tipChip(30, '₹30'),
                    ]),
                  ]),
                ),
              ),

              const SizedBox(height: 8),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: db.collection('users').doc(auth.currentUser!.uid).snapshots(),
                builder: (context, walletSnapshot) {
                  final points = (walletSnapshot.data?.data()?['pointsBalance'] as num?)?.toInt() ?? 0;
                  final maxWalletDiscount = payablePreview < total * 0.25 ? payablePreview : total * 0.25;
                  final possiblePoints = (maxWalletDiscount * 100).floor();
                  final redeemPoints = points < possiblePoints ? points : possiblePoints;
                  final saving = redeemPoints / 100;
                  return Card(color: const Color(0xFFF0F8F5), child: CheckboxListTile(
                    value: useWalletPoints && redeemPoints > 0,
                    activeColor: const Color(0xFF087E58),
                    onChanged: redeemPoints <= 0 ? null : (value) => setState(() => useWalletPoints = value == true),
                    secondary: const Icon(Icons.account_balance_wallet, color: Color(0xFF087E58)),
                    title: Text('Sanchore VIP पॉइंट इस्तेमाल करें ($points उपलब्ध)', style: const TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text(redeemPoints > 0
                        ? '$redeemPoints पॉइंट से ₹${saving.toStringAsFixed(2)} की छूट मिलेगी (अधिकतम 25%)।'
                        : 'अभी इस्तेमाल करने के लिए पर्याप्त पॉइंट नहीं हैं।'),
                  ));
                },
              ),
              const SizedBox(height: 8),
              const Text('भुगतान का तरीका चुनें', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: db.collection('settings').doc('payment').snapshots(), builder: (context, paymentSnapshot) {
                final globalCodEnabled = paymentSnapshot.data?.data()?['codEnabled'] != false;
                return FutureBuilder<bool>(future: _customerAndShopCodAllowed(docs), builder: (context, eligibility) {
                  final codEnabled = globalCodEnabled && eligibility.data == true;
                  if (!codEnabled && paymentMethod == 'cod') paymentMethod = 'paytm';
                  return Column(children: [
                    if (codEnabled) Card(child: RadioListTile<String>(value: 'cod', groupValue: paymentMethod, onChanged: (v) => setState(() => paymentMethod = v!), title: const Text('💵 Cash on Delivery (COD)'), subtitle: const Text('सामान मिलने पर नकद या UPI दें'))),
                    Card(child: RadioListTile<String>(value: 'paytm', groupValue: paymentMethod, onChanged: (v) => setState(() => paymentMethod = v!), title: const Text('💳 Paytm Online (UPI / QR / Cards)'), subtitle: const Text('PhonePe, Google Pay, Paytm UPI व अन्य'))),
                  ]);
                });
              }),
              const SizedBox(height: 12),
              Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('सामान का कुल'), Text('₹${total.toStringAsFixed(2)}')]),
                if (couponDiscount > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('कूपन की बचत'), Text('- ₹${couponDiscount.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF087E58), fontWeight: FontWeight.w800))]),
                if (walletPreviewDiscount > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('वॉलेट छूट'), Text('- ₹${walletPreviewDiscount.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF087E58), fontWeight: FontWeight.w800))]),
                if (riderTip > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('राइडर टिप'), Text('₹$riderTip', style: const TextStyle(color: Color(0xFFE23744), fontWeight: FontWeight.bold))]),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('डिलीवरी शुल्क'), Text('मुफ़्त (FREE)', style: TextStyle(color: Color(0xFF087E58), fontWeight: FontWeight.bold))]),
                const Divider(),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('कुल देय राशि', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), Text('₹${displayPayablePreview.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Color(0xFFE23744)))]),
              ]))),
            ],
          ])),
          SafeArea(top: false, child: Container(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 12, offset: Offset(0, -3))]), child: Row(children: [
            Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${docs.fold<int>(0, (a, d) => a + ((d.data()['quantity'] as num?)?.toInt() ?? 0))} आइटम', style: const TextStyle(fontSize: 12, color: Colors.black54)), Text('₹${displayPayablePreview.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))])),
            Expanded(flex: 2, child: FilledButton(onPressed: busy || checkingAddress ? null : () => _continueStep(docs, total), style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(busy || checkingAddress ? 'जाँच हो रही है…' : checkoutStep == 0 ? 'आगे बढ़ें' : checkoutStep == 3 ? (paymentMethod == 'paytm' ? 'Paytm से भुगतान करें' : 'ऑर्डर कन्फर्म करें (COD)') : 'आगे बढ़ें', style: const TextStyle(fontWeight: FontWeight.w900)))),
          ]))),
        ]);
      },
    ),
  );

  Widget _tipChip(int amount, String label) {
    final selected = riderTip == amount;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        selected: selected,
        selectedColor: const Color(0xFFE23744),
        onSelected: (_) => setState(() => riderTip = amount),
      ),
    );
  }
}
// =========================================================================
// भाग 4 (PART 4 OF 4) - इसे भाग 3 के ठीक नीचे जोड़ें (फ़ाइल का अंतिम भाग)
// =========================================================================

// -------------------------------------------------------------
// 1. डिजिटल इनवॉइस / पक्का बिल स्क्रीन (WEBSITE DIGITAL INVOICE)
// -------------------------------------------------------------
class DigitalBillScreen extends StatelessWidget {
  final Map<String, dynamic> bill;
  const DigitalBillScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    final items = bill['items'] as List? ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧾 डिजिटल बिल सारांश'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'बिल शेयर करें',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('बिल डाउनलोड / शेयर किया जा रहा है…')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE2ECE5))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('🛍️ SANCHORE BAZAAR', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFFE23744))),
                    Text('सांचोर, राजस्थान • Helpline: +91 98288 34349', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ]),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE8F4EE), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      bill['paymentMethod'] == 'paytm' ? 'PAID ✓' : 'COD APPROVED',
                      style: const TextStyle(color: Color(0xFF087E58), fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ]),
                const Divider(height: 22),
                Text('ऑर्डर ID: #${bill['orderId'] ?? 'SB-9824'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('ग्राहक: ${bill['customerName']} (${bill['customerPhone']})'),
                Text('पता: ${bill['address']}'),
                Text('भुगतान मोड: ${(bill['paymentMethod'] ?? 'cod').toString().toUpperCase()}'),
                const SizedBox(height: 14),
                const Text('सामान का विवरण:', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Table(
                  columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1.5)},
                  children: [
                    const TableRow(children: [
                      Text('सामान', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('मात्रा', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('मूल्य', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ]),
                    ...items.map((it) => TableRow(children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(it['name'] ?? 'Item', style: const TextStyle(fontSize: 12))),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text('× ${it['quantity'] ?? 1}', style: const TextStyle(fontSize: 12))),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text('₹${((it['price'] ?? 0) * (it['quantity'] ?? 1)).toStringAsFixed(2)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                    ])),
                  ],
                ),
                const Divider(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('कुल देय राशि', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text('₹${bill['total']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFFE23744))),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE23744), padding: const EdgeInsets.all(14)),
              icon: const Icon(Icons.delivery_dining),
              label: const Text('🛵 लाइव ऑर्डर ट्रैक करें'),
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerOrderDetailScreen(orderId: bill['orderId'] ?? '')));
              },
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('🏠 होम स्क्रीन पर जाएँ'),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 2. पूरा एडमिन पैनल (ADMIN PANEL & METRICS)
// -------------------------------------------------------------
class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Icon(Icons.storefront_rounded, size: 25),
          const SizedBox(width: 9),
          InkWell(
            onTap: () => launchUrl(
              Uri.parse('https://sanchorebazaar.bg5.net/'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text(
              'SANCHORE BAZAAR',
              style: TextStyle(fontSize: 16, letterSpacing: 1.1),
            ),
          ),
        ]),
        actions: [
          IconButton(tooltip: 'एडमिन प्रबंधन', icon: const Icon(Icons.grid_view_rounded), onPressed: () => _open(context, const AdminOperationsScreen())),
          IconButton(tooltip: 'लॉगआउट', onPressed: () async {
            await auth.signOut();
            if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
          }, icon: const Icon(Icons.logout_rounded)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171C36), Color(0xFF4148A8), Color(0xFFE23744)]),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [BoxShadow(color: Color(0x26101D32), blurRadius: 18, offset: Offset(0, 8))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 26)),
                const Spacer(),
                Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFB8F2DF).withOpacity(.16), borderRadius: BorderRadius.circular(30)), child: const Text('एडमिन नियंत्रण', style: TextStyle(color: Color(0xFFB8F2DF), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1))),
              ]),
              const SizedBox(height: 18),
              const Text('नमस्ते, एडमिन 👋', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              const Text('सांचोर बाज़ार का सम्पूर्ण कंट्रोल सेंटर', style: TextStyle(color: Color(0xFFD7E8F1), fontSize: 13)),
              const SizedBox(height: 18),
              Wrap(spacing: 8, runSpacing: 8, children: [
                SizedBox(width: (MediaQuery.of(context).size.width - 130) / 2, child: _adminMetric(context, 'दुकानें', 'shops', Icons.storefront_rounded)),
                SizedBox(width: (MediaQuery.of(context).size.width - 130) / 2, child: _adminMetric(context, 'ग्राहक', 'users', Icons.people_alt_rounded)),
                SizedBox(width: (MediaQuery.of(context).size.width - 130) / 2, child: _adminMetric(context, 'कुल ऑर्डर', 'orders', Icons.receipt_long_rounded)),
                SizedBox(width: (MediaQuery.of(context).size.width - 130) / 2, child: _adminSalesMetric(context)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: db.collection('orders').snapshots(),
            builder: (context, snap) {
              final urgent = (snap.data?.docs ?? []).where((d) {
                final status = (d.data()['status'] ?? '').toString().toLowerCase();
                return ['pending', 'placed', 'new', 'confirmed'].contains(status);
              }).length;
              if (urgent == 0) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: const Color(0xFFFFF2DF), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFFD79A))),
                child: Row(children: [
                  Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFFFFDDAA), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF9A5B00))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$urgent नए / कार्रवाई वाले ऑर्डर', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF794900))), const Text('ऑर्डर सेक्शन में जाकर जल्दी जाँचें', style: TextStyle(fontSize: 11, color: Color(0xFF9A6A24)))])),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xFF9A5B00)),
                ]),
              );
            },
          ),
          const SizedBox(height: 22),
          _adminSectionTitle('मुख्य प्रबंधन', 'बाज़ार की सभी सुविधाएँ • बिक्री ऑर्डर राशि के आधार पर'),
          const SizedBox(height: 10),
          _adminAction(context, icon: Icons.account_balance_wallet_rounded, title: 'मेरी कमाई और भुगतान', subtitle: 'विज्ञापन, कमीशन और बाकी भुगतान का हिसाब', tint: const Color(0xFFE5F5EC), iconColor: const Color(0xFF087E58), onTap: () => _open(context, const AdminRevenueScreen())),
          _adminAction(context, icon: Icons.campaign_rounded, title: 'विज्ञापन स्टूडियो', subtitle: 'पैकेज, भुगतान और विज्ञापन अनुरोध', tint: const Color(0xFFFFF2D8), iconColor: const Color(0xFFB87500), onTap: () => _open(context, const AdAdminScreen())),
          const SizedBox(height: 8),
          _adminAction(context, icon: Icons.insights_rounded, title: 'एडमिन टूल्स और रिपोर्ट', subtitle: 'ऑर्डर, दुकान और बिज़नेस कंट्रोल', tint: const Color(0xFFE4F1FF), iconColor: const Color(0xFF2867B2), onTap: () => _open(context, const AdminOperationsScreen())),
          const SizedBox(height: 8),
          _adminAction(context, icon: Icons.history_rounded, title: 'एडमिन गतिविधि लॉग', subtitle: 'किस Admin ने कौन-सी सफल कार्रवाई की', tint: const Color(0xFFF0EAFE), iconColor: const Color(0xFF6842A6), onTap: () => _open(context, const AdminAuditLogScreen())),
          const SizedBox(height: 8),
          _adminAction(context, icon: Icons.assessment_rounded, title: 'व्यवसाय और डिलीवरी रिपोर्ट', subtitle: 'जुड़ी दुकानें, Delivery Boy, ऑर्डर और कम स्टॉक की पूरी जानकारी', tint: const Color(0xFFEAF4FF), iconColor: const Color(0xFF2867B2), onTap: () => _open(context, const AdminMarketplaceReportScreen())),
          const SizedBox(height: 22),
          _adminSectionTitle('दुकान और स्टाफ', 'नए आवेदन की जाँच करें'),
          const SizedBox(height: 8),
          _adminPanelBlock('दुकान की मंज़ूरी', Icons.store_mall_directory_rounded, const PendingShopList()),
          _adminPanelBlock('सभी दुकानें – पूरा मैनेजमेंट', Icons.storefront_rounded, const AdminShopManagement()),
          _adminPanelBlock('सभी Delivery Boy – पूरा मैनेजमेंट', Icons.delivery_dining_rounded, const AdminDeliveryManagement()),
          _adminPanelBlock('टेस्ट दुकानें (10)', Icons.storefront_rounded, const AdminDemoShopTools()),
          _adminPanelBlock('स्टाफ की मंज़ूरी', Icons.badge_rounded, const PendingStaffList()),
          _adminPanelBlock('नए प्रोडक्ट और बदलाव की मंज़ूरी', Icons.inventory_2_rounded, const AdminProductApprovalQueue()),
          const SizedBox(height: 18),
          _adminSectionTitle('लाइव निगरानी', 'समस्या आने से पहले जानें'),
          const SizedBox(height: 8),
          _adminPanelBlock('कम स्टॉक वाले प्रोडक्ट', Icons.inventory_2_rounded, const AdminLowStockWatch()),
          _adminPanelBlock('डिलीवरी के लिए तैयार ऑर्डर', Icons.local_shipping_rounded, const ReadyOrdersAssignment()),
          const SizedBox(height: 18),
          _adminSectionTitle('पैसे और लोकेशन', 'चार्ज, पेमेंट और डिलीवरी सीमा'),
          const SizedBox(height: 8),
          _adminPanelBlock('चार्ज और कमीशन सेटिंग', Icons.currency_rupee_rounded, const FeeSettings()),
          _adminPanelBlock('पेमेंट और COD कंट्रोल', Icons.payments_rounded, const Column(children: [AdminCodControl(), SizedBox(height: 8), AdminCodOverrideManager()])),
          _adminPanelBlock('डिलीवरी क्षेत्र और PIN कोड', Icons.location_on_rounded, const AdminServiceAreaManager()),
        ],
      ),
    );
  }

  Widget _adminMetric(BuildContext context, String label, String collection, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.11), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(.12))),
    child: StreamBuilder<QuerySnapshot>(stream: db.collection(collection).snapshots(), builder: (context, snap) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: const Color(0xFFB8F2DF), size: 18), const SizedBox(height: 7),
      Text('${snap.data?.docs.length ?? 0}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFD7E8F1), fontSize: 11, fontWeight: FontWeight.w700)),
    ])),
  );

  Widget _adminSalesMetric(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.11), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(.12))),
    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('orders').snapshots(),
      builder: (context, snap) {
        double total = 0;
        for (final doc in snap.data?.docs ?? []) {
          final data = doc.data();
          final status = (data['status'] ?? '').toString().toLowerCase();
          if (status != 'delivered') continue;
          final raw = data['customerTotal'] ?? data['grandTotal'] ?? data['totalAmount'] ?? data['total'] ?? data['amount'] ?? data['payableAmount'] ?? 0;
          if (raw is num) total += raw.toDouble();
          else total += double.tryParse(raw.toString()) ?? 0;
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.currency_rupee_rounded, color: Color(0xFFFFD68A), size: 18), const SizedBox(height: 7),
          Text('₹${total >= 100000 ? (total / 100000).toStringAsFixed(1) + ' लाख' : total >= 1000 ? (total / 1000).toStringAsFixed(1) + ' हज़ार' : total.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          const Text('पूरे हुए ऑर्डर का कुल मूल्य', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFFD7E8F1), fontSize: 11, fontWeight: FontWeight.w700)),
        ]);
      },
    ),
  );

  Widget _adminSectionTitle(String title, String subtitle) => Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF14243A))), const SizedBox(height: 2), Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF718096)))]))]));

  Widget _adminAction(BuildContext context, {required IconData icon, required String title, required String subtitle, required Color tint, required Color iconColor, required VoidCallback onTap}) => Card(child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), leading: Container(width: 48, height: 48, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: iconColor)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)), trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16), onTap: onTap));

  Widget _adminPanelBlock(String title, IconData icon, Widget child) => Card(child: Padding(padding: const EdgeInsets.fromLTRB(13, 12, 13, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: const Color(0xFFE23744), size: 20), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)))]), const SizedBox(height: 10), child])));
}

class AdminProductApprovalQueue extends StatelessWidget {
  const AdminProductApprovalQueue({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: AdminService().pendingProducts(),
    builder: (context, snap) {
      if (snap.hasError) return const Text('प्रोडक्ट मंजूरी सूची लोड नहीं हो सकी।');
      if (!snap.hasData) return const LinearProgressIndicator();
      final docs = snap.data!.docs;
      if (docs.isEmpty) return const ListTile(dense: true, title: Text('कोई नया प्रोडक्ट या बदलाव लंबित नहीं है।'));
      return Column(children: docs.map((doc) {
        final data = doc.data();
        final proposed = data['pendingChanges'] is Map ? Map<String, dynamic>.from(data['pendingChanges'] as Map) : data;
        final isNew = data['isNewProduct'] == true;
        return Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
          title: Text((proposed['name'] ?? data['name'] ?? 'प्रोडक्ट').toString()),
          subtitle: Text('${isNew ? 'नया प्रोडक्ट' : 'मौजूदा प्रोडक्ट में बदलाव'} • ₹${proposed['price'] ?? data['price'] ?? 0} • स्टॉक ${data['stock'] ?? 0} • ${proposed['category'] ?? data['category'] ?? ''}'),
          isThreeLine: true,
          trailing: Wrap(children: [
            IconButton(tooltip: 'मंजूर करें', icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () async {
              try { await AdminService().reviewProduct(doc.id, true); }
              catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLabels.serverError(e)))); }
            }),
            IconButton(tooltip: 'रिजेक्ट करें', icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () async {
              final note = TextEditingController();
              final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                title: const Text('प्रोडक्ट बदलाव रिजेक्ट करें'),
                content: TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'कारण (वैकल्पिक)')),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('रिजेक्ट करें'))],
              ));
              if (ok == true) { try { await AdminService().reviewProduct(doc.id, false, note: note.text); }
                catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLabels.serverError(e)))); } }
            }),
          ]),
        ));
      }).toList());
    },
  );
}

class AdminLowStockWatch extends StatelessWidget {
  const AdminLowStockWatch({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Card(child: ListTile(leading: Icon(Icons.warning_amber_outlined), title: Text('स्टॉक की जानकारी अभी नहीं मिली')));
        if (!snapshot.hasData) return const Card(child: Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator()));

        final lowStock = snapshot.data!.docs.where((doc) {
          final data = doc.data();
          if (data['active'] == false) return false;
          final stock = (data['stock'] as num?)?.toInt() ?? 0;
          final limit = (data['lowStockLimit'] as num?)?.toInt() ?? 5;
          return stock <= limit;
        }).toList();

        if (lowStock.isEmpty) return const Card(child: ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green), title: Text('सभी सक्रिय प्रोडक्ट का स्टॉक ठीक है')));

        return Card(
          child: Column(children: [
            ListTile(leading: const Icon(Icons.inventory_2_outlined, color: Colors.deepOrange), title: Text('${lowStock.length} सामान का स्टॉक कम है'), subtitle: const Text('दुकानदार से संपर्क करें।')),
            ...lowStock.take(5).map((doc) => ListTile(dense: true, title: Text((doc.data()['name'] ?? 'सामान').toString()), subtitle: Text('बचा हुआ स्टॉक: ${doc.data()['stock'] ?? 0}'))),
          ]),
        );
      },
    );
  }
}

class AdminServiceAreaManager extends StatefulWidget {
  const AdminServiceAreaManager({super.key});
  @override
  State<AdminServiceAreaManager> createState() => _AdminServiceAreaManagerState();
}

class _AdminServiceAreaManagerState extends State<AdminServiceAreaManager> {
  final name = TextEditingController();
  final stateName = TextEditingController(text: 'Rajasthan');
  final district = TextEditingController();
  final city = TextEditingController();
  final town = TextEditingController();
  final pin = TextEditingController();
  final radius = TextEditingController(text: '5');
  final List<LatLng> boundaryPoints = [];
  bool saving = false;
  late Future<List<Map<String, dynamic>>> areasFuture;

  @override
  void initState() { super.initState(); areasFuture = AdminService().serviceAreas(); }
  void _reloadAreas() { setState(() => areasFuture = AdminService().serviceAreas()); }

  @override
  void dispose() { name.dispose(); stateName.dispose(); district.dispose(); city.dispose(); town.dispose(); pin.dispose(); radius.dispose(); super.dispose(); }

  Future<void> addArea() async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin.text.trim()) || boundaryPoints.length < 3 || radius.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN, Radius और Map पर कम-से-कम 3 Boundary points जोड़ें।')));
      return;
    }
    setState(() => saving = true);
    try {
      await AdminService().addMappedPinArea(
        name: name.text, state: stateName.text, district: district.text,
        city: city.text, town: town.text, pinCode: pin.text,
        radiusKm: double.parse(radius.text),
        polygon: boundaryPoints.map((p) => {'latitude': p.latitude, 'longitude': p.longitude}).toList(),
      );
      name.clear(); district.clear(); city.clear(); town.clear(); pin.clear(); boundaryPoints.clear();
      if (mounted) { setState(() {}); _reloadAreas(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN + Map Boundary वाला डिलीवरी क्षेत्र जुड़ गया।'))); }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PIN कोड नहीं जुड़ सका। ${AppLabels.serverError(e)}')));
    } finally { if (mounted) setState(() => saving = false); }
  }

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('PIN के आधार पर सेवा क्षेत्र बनाएं। PIN, GPS Map Boundary और Radius तीनों लागू होंगे।', style: TextStyle(fontSize: 12)),
    const SizedBox(height: 10),
    TextField(controller: name, decoration: const InputDecoration(labelText: 'क्षेत्र का नाम')),
    TextField(controller: city, decoration: const InputDecoration(labelText: 'शहर / कस्बा')),
    TextField(controller: pin, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: '6 अंकों का PIN कोड')),
    TextField(controller: radius, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'GPS Radius (KM)')),
    const SizedBox(height: 8),
    SizedBox(height: 220, child: ClipRRect(borderRadius: BorderRadius.circular(14), child: FlutterMap(
      options: MapOptions(initialCenter: const LatLng(24.75, 72.58), initialZoom: 12, onTap: (tapPosition, point) => setState(() => boundaryPoints.add(point))),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.sanchorebazaar.app'),
        if (boundaryPoints.length >= 3) PolygonLayer(polygons: [Polygon(points: boundaryPoints, color: Colors.green.withOpacity(.18), borderColor: Colors.green, borderStrokeWidth: 3)]),
      ],
    ))),
    Row(children: [Text('${boundaryPoints.length} points'), const Spacer(), TextButton(onPressed: boundaryPoints.isEmpty ? null : () => setState(boundaryPoints.clear), child: const Text('साफ करें'))]),
    SizedBox(width: double.infinity, child: FilledButton(onPressed: saving ? null : addArea, child: Text(saving ? 'जोड़ रहे हैं…' : '+ सेवा क्षेत्र जोड़ें'))),
  ])));
}

class AdminCodControl extends StatelessWidget {
  const AdminCodControl({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: db.collection('settings').doc('payment').snapshots(),
    builder: (context, snapshot) {
      final enabled = snapshot.data?.data()?['codEnabled'] != false;
      return Card(child: SwitchListTile(
        value: enabled,
        title: const Text('सामान मिलने पर नकद भुगतान (COD)', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(enabled ? 'ग्राहक सामान मिलने पर नकद भुगतान कर सकता है।' : 'नकद भुगतान बंद है।'),
        secondary: const Icon(Icons.payments_outlined, color: Color(0xFF087E58)),
        onChanged: snapshot.hasError ? null : (value) async {
          try {
            await AdminService().saveCodEnabled(value);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value ? 'COD चालू किया गया।' : 'COD बंद किया गया।')));
          } catch (_) {}
        },
      ));
    },
  );
}

class AdminCodOverrideManager extends StatefulWidget {
  const AdminCodOverrideManager({super.key});
  @override
  State<AdminCodOverrideManager> createState() => _AdminCodOverrideManagerState();
}

class _AdminCodOverrideManagerState extends State<AdminCodOverrideManager> {
  late Future<Map<String, List<Map<String, dynamic>>>> _accounts;
  @override
  void initState() { super.initState(); _accounts = AdminService().listCodAccounts(); }
  void _reload() => setState(() => _accounts = AdminService().listCodAccounts());

  @override
  Widget build(BuildContext context) => Card(child: ExpansionTile(
    leading: const Icon(Icons.tune, color: Color(0xFF087E58)),
    title: const Text('ग्राहक और दुकानदार का व्यक्तिगत COD नियंत्रण', style: TextStyle(fontWeight: FontWeight.w800)),
    children: [
      FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
        future: _accounts,
        builder: (context, snap) {
          if (!snap.hasData) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
          return Padding(padding: const EdgeInsets.all(12), child: TextButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh), label: const Text('रीफ्रेश करें')));
        },
      ),
    ],
  ));
}

class FeeSettings extends StatefulWidget {
  const FeeSettings({super.key});
  @override
  State<FeeSettings> createState() => _FeeSettingsState();
}

class _FeeSettingsState extends State<FeeSettings> {
  final commission = TextEditingController();
  final deliveryPayout = TextEditingController();
  final customerCharge = TextEditingController();
  final platformFee = TextEditingController();
  bool loading = true, saving = false;

  @override
  void initState() {
    super.initState();
    db.collection('settings').doc('fees').get().then((doc) {
      final d = doc.data() ?? {};
      commission.text = '${d['commissionPercent'] ?? 5}';
      deliveryPayout.text = '${d['deliveryPayout'] ?? 30}';
      customerCharge.text = '${d['customerDeliveryCharge'] ?? 0}';
      platformFee.text = '${d['platformFee'] ?? 0}';
      if (mounted) setState(() => loading = false);
    }).catchError((_) { if (mounted) setState(() => loading = false); });
  }

  Future<void> saveSettings() async {
    setState(() => saving = true);
    try {
      await FeeSettingsService().save(
        commissionPercent: double.parse(commission.text),
        deliveryPayout: double.parse(deliveryPayout.text),
        customerDeliveryCharge: double.parse(customerCharge.text),
        platformFee: double.parse(platformFee.text),
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('शुल्क सेटिंग सहेजी गई।')));
    } catch (_) {}
    finally { if (mounted) setState(() => saving = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Column(children: [
      TextField(controller: commission, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'कमीशन (%)')),
      const SizedBox(height: 6),
      TextField(controller: deliveryPayout, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'डिलीवरी पार्टनर भुगतान (₹)')),
      const SizedBox(height: 6),
      TextField(controller: customerCharge, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ग्राहक से डिलीवरी शुल्क (₹)')),
      const SizedBox(height: 6),
      TextField(controller: platformFee, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'प्लेटफ़ॉर्म शुल्क (₹)')),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: saving ? null : saveSettings, child: Text(saving ? 'सहेज रहे हैं…' : 'शुल्क सहेजें'))),
    ]);
  }
}

class AdminShopManagement extends StatelessWidget {
  const AdminShopManagement({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: db.collection('shops').snapshots(),
    builder: (context, snap) {
      if (!snap.hasData) return const LinearProgressIndicator();
      final docs = snap.data!.docs.where((d) => d.data()['archived'] != true).toList();
      return Column(children: docs.map((d) {
        final x = d.data();
        return ListTile(
          dense: true,
          title: Text('${x['name'] ?? 'दुकान'}'),
          subtitle: Text('${x['category'] ?? '-'} • ${x['phone'] ?? '-'}'),
        );
      }).toList());
    },
  );
}

class AdminDeliveryManagement extends StatelessWidget {
  const AdminDeliveryManagement({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: db.collection('users').where('role', isEqualTo: 'delivery').snapshots(),
    builder: (context, snap) {
      if (!snap.hasData) return const LinearProgressIndicator();
      return Column(children: snap.data!.docs.map((d) => ListTile(dense: true, title: Text(d.data()['name'] ?? 'Delivery Boy'), subtitle: Text(d.data()['phone'] ?? '-'))).toList());
    },
  );
}

class AdminDemoShopTools extends StatelessWidget {
  const AdminDemoShopTools({super.key});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('सांचोर की टेस्ट दुकानें', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    Row(children: [
      FilledButton.tonal(onPressed: () => AdminService().seedDemoShops(), child: const Text('10 टेस्ट दुकानें जोड़ें')),
      const SizedBox(width: 8),
      OutlinedButton(onPressed: () => AdminService().deleteDemoShops(), child: const Text('हटाएँ')),
    ]),
  ])));
}

class PendingShopList extends StatelessWidget {
  const PendingShopList({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: AdminService().pendingShops(),
    builder: (context, s) {
      if (!s.hasData) return const LinearProgressIndicator();
      final docs = s.data!.docs;
      if (docs.isEmpty) return const ListTile(title: Text('कोई नई दुकान रिक्वेस्ट लंबित नहीं है।'));
      return Column(children: docs.map((d) => ListTile(title: Text(d.data()['name'] ?? 'दुकान'), trailing: IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => AdminService().reviewShopRequest(d.id, true)))).toList());
    },
  );
}

class PendingStaffList extends StatelessWidget {
  const PendingStaffList({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: AdminService().pendingStaff(),
    builder: (context, s) {
      if (!s.hasData) return const LinearProgressIndicator();
      final docs = s.data!.docs;
      if (docs.isEmpty) return const ListTile(title: Text('कोई स्टाफ आवेदन लंबित नहीं है।'));
      return Column(children: docs.map((d) => ListTile(title: Text(d.data()['name'] ?? 'कर्मचारी'), trailing: IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => AdminService().approveStaff(d.id, true)))).toList());
    },
  );
}

class ReadyOrdersAssignment extends StatelessWidget {
  const ReadyOrdersAssignment({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: db.collection('orders').where('status', isEqualTo: 'ready').snapshots(),
    builder: (context, s) {
      if (!s.hasData) return const LinearProgressIndicator();
      if (s.data!.docs.isEmpty) return const ListTile(title: Text('अभी कोई ऑर्डर तैयार नहीं है।'));
      return Column(children: s.data!.docs.map((d) => ListTile(title: Text('ऑर्डर #${d.id.substring(0, 8)}'), subtitle: const Text('डिलीवरी असाइन करें'))).toList());
    },
  );
}

// -------------------------------------------------------------
// 3. दुकानदार पैनल व कार्ड (SHOPKEEPER PANEL & TOOLS)
// -------------------------------------------------------------
class ShopkeeperPanel extends StatefulWidget {
  const ShopkeeperPanel({super.key});
  @override
  State<ShopkeeperPanel> createState() => _ShopkeeperPanelState();
}

class _ShopkeeperPanelState extends State<ShopkeeperPanel> {
  final service = ShopkeeperService();

  Future<void> _requestNewShop() async {
    final name = TextEditingController();
    final category = TextEditingController();
    final address = TextEditingController();
    final phone = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final data = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('नई दुकान जोड़ने की रिक्वेस्ट'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: name, decoration: const InputDecoration(labelText: 'दुकान का नाम *'), validator: (v) => (v ?? '').trim().length < 2 ? 'दुकान का नाम भरें' : null),
            TextFormField(controller: category, decoration: const InputDecoration(labelText: 'श्रेणी (फल/सब्ज़ी/किराना) *'), validator: (v) => (v ?? '').trim().isEmpty ? 'श्रेणी भरें' : null),
            TextFormField(controller: address, decoration: const InputDecoration(labelText: 'दुकान का पता *'), validator: (v) => (v ?? '').trim().isEmpty ? 'पता भरें' : null),
            TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'मोबाइल नंबर *'), validator: (v) => (v ?? '').length < 10 ? '10 अंकों का मोबाइल भरें' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करें')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744)),
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.pop(ctx, {'name': name.text, 'category': category.text, 'address': address.text, 'phone': phone.text});
              }
            },
            child: const Text('भेजें'),
          ),
        ],
      ),
    );

    if (data == null) return;
    try {
      await service.addShop(name: data['name']!, category: data['category']!, address: data['address']!, phone: data['phone']!, ownerName: 'दुकानदार');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('दुकान रिक्वेस्ट भेज दी गई है।')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLabels.serverError(e))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('दुकानदार पैनल'), actions: [
      IconButton(icon: const Icon(Icons.inventory), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopkeeperToolsScreen()))),
      IconButton(icon: const Icon(Icons.logout), onPressed: () async { await auth.signOut(); if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }),
    ]),
    body: ListView(padding: const EdgeInsets.all(12), children: [
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744)),
          onPressed: _requestNewShop,
          icon: const Icon(Icons.add_business),
          label: const Text('नई दुकान जोड़ने की रिक्वेस्ट भेजें'),
        ),
      ),
      const SizedBox(height: 10),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.myShops(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('अभी आपके खाते से कोई दुकान जुड़ी नहीं है।')));
          return Column(children: snap.data!.docs.map((d) => ShopManagementCard(shopId: d.id, shop: d.data())).toList());
        },
      ),
    ]),
  );
}

class ShopManagementCard extends StatelessWidget {
  final String shopId;
  final Map<String, dynamic> shop;
  const ShopManagementCard({super.key, required this.shopId, required this.shop});

  @override
  Widget build(BuildContext context) {
    final service = ShopkeeperService();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(shop['name'] ?? 'दुकान', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE8F4EE), borderRadius: BorderRadius.circular(6)), child: Text(shop['category'] ?? 'किराना', style: const TextStyle(color: Color(0xFF087E58), fontWeight: FontWeight.bold, fontSize: 11))),
          ]),
          Text('पता: ${shop['address'] ?? '-'} • फोन: ${shop['phone'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const Divider(),
          const Text('ऑर्डर सूची', style: TextStyle(fontWeight: FontWeight.bold)),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: service.myOrders(),
            builder: (context, s) {
              if (!s.hasData) return const LinearProgressIndicator();
              final docs = s.data!.docs.where((d) => d.data()['shopId'] == shopId).toList();
              if (docs.isEmpty) return const Text('अभी कोई ऑर्डर नहीं है।');
              return Column(children: docs.map((d) => ListTile(dense: true, title: Text('ऑर्डर #${d.id.substring(0, 8)}'), subtitle: Text('स्थिति: ${d.data()['status']} • ₹${d.data()['customerTotal'] ?? 0}'))).toList());
            },
          ),
        ]),
      ),
    );
  }
}

// -------------------------------------------------------------
// 4. डिलीवरी पार्टनर पैनल (DELIVERY PANEL)
// -------------------------------------------------------------
class DeliveryPanel extends StatelessWidget {
  const DeliveryPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final service = DeliveryService();
    return Scaffold(
      appBar: AppBar(title: const Text('डिलीवरी पैनल'), actions: [
        IconButton(icon: const Icon(Icons.logout), onPressed: () async { await auth.signOut(); if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }),
      ]),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.myOrders(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs.where((d) => !['delivered', 'cancelled', 'rejected'].contains(d.data()['status'])).toList();
          if (docs.isEmpty) return const Center(child: Text('अभी कोई डिलीवरी ऑर्डर नहीं है। GPS चालू रखें।'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text('ऑर्डर: #${docs[i].id.substring(0, 8)}'),
                  subtitle: Text('पता: ${d['address'] ?? '-'} \nस्थिति: ${d['status']}'),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF087E58)),
                    onPressed: () => service.updateStatus(orderId: docs[i].id, status: d['status'] == 'ready' ? 'picked_up' : 'delivered'),
                    child: Text(d['status'] == 'ready' ? 'सामान लिया' : 'डिलीवर किया'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------
// 5. पूरा ZOMATO प्रोफ़ाइल सिस्टम + WHATSAPP सपोर्ट
// -------------------------------------------------------------
class CustomerAccountScreen extends StatefulWidget {
  final VoidCallback? onHome;
  const CustomerAccountScreen({super.key, this.onHome});
  @override
  State<CustomerAccountScreen> createState() => _CustomerAccountScreenState();
}

class _CustomerAccountScreenState extends State<CustomerAccountScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final bioController = TextEditingController();
  final addressController = TextEditingController();
  final pinController = TextEditingController();
  final cityController = TextEditingController();
  bool loading = true, saving = false;
  Map<String, dynamic> userProfile = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final u = auth.currentUser;
    if (u == null) return;
    try {
      final doc = await db.collection('users').doc(u.uid).get();
      userProfile = doc.data() ?? {};
      nameController.text = (userProfile['name'] ?? u.displayName ?? '').toString();
      phoneController.text = (userProfile['phone'] ?? '').toString();
      final def = userProfile['defaultAddress'] as Map? ?? {};
      bioController.text = (def['bio'] ?? 'सांचोर बाज़ार VIP सदस्य').toString();
      addressController.text = (def['address'] ?? def['fullAddress'] ?? '').toString();
      pinController.text = (def['pinCode'] ?? '343041').toString();
      cityController.text = (def['city'] ?? 'सांचोर').toString();
    } catch (_) {}
    finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _saveProfile() async {
    final u = auth.currentUser;
    if (u == null) return;
    setState(() => saving = true);
    try {
      final def = {
        'address': addressController.text.trim(),
        'city': cityController.text.trim(),
        'pinCode': pinController.text.trim(),
        'bio': bioController.text.trim(),
      };
      await WorkerApi.post('/api/updateCustomerProfile', {
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'defaultAddress': def,
      });
      await u.updateDisplayName(nameController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('प्रोफ़ाइल अपडेट हो गई!'), backgroundColor: Color(0xFF087E58)));
        Navigator.pop(context);
        setState(() {});
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLabels.serverError(e))));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _openEditDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('✏️ प्रोफ़ाइल एडिट करें', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'पूरा नाम *')),
            const SizedBox(height: 10),
            TextField(controller: phoneController, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'मोबाइल नंबर *')),
            const SizedBox(height: 6),
            TextField(controller: bioController, decoration: const InputDecoration(labelText: 'Bio / परिचय')),
            const SizedBox(height: 10),
            TextField(controller: addressController, maxLines: 2, decoration: const InputDecoration(labelText: 'पूरा डिलीवरी पता')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: cityController, decoration: const InputDecoration(labelText: 'शहर / कस्बा'))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: pinController, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: 'पिन कोड'))),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE23744)),
                onPressed: saving ? null : _saveProfile,
                child: Text(saving ? 'सेव हो रहा है…' : 'अपडेट करें'),
              ),
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = auth.currentUser;
    final name = (nameController.text.isNotEmpty ? nameController.text : u?.displayName ?? 'ग्राहक');
    final email = u?.email ?? '';
    final phone = phoneController.text;
    final points = (userProfile['pointsBalance'] as num?)?.toInt() ?? 120;

    return Scaffold(
      appBar: AppBar(
        title: const Text('मेरी प्रोफ़ाइल'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'एडिट करें',
            onPressed: _openEditDialog,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(children: [
              // ZOMATO USER HEADER WITH CAMERA ICON
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: Row(children: [
                  Stack(children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFFFFF0F1),
                      backgroundImage: (userProfile['photoUrl'] != null && userProfile['photoUrl'].toString().startsWith('http'))
                          ? NetworkImage(userProfile['photoUrl'])
                          : null,
                      child: (userProfile['photoUrl'] == null || !userProfile['photoUrl'].toString().startsWith('http'))
                          ? Text(name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '👤', style: const TextStyle(fontSize: 28, color: Color(0xFFE23744), fontWeight: FontWeight.bold))
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () {
                          final urlController = TextEditingController(text: userProfile['photoUrl'] ?? '');
                          showDialog(
                            context: context,
                            builder: (dCtx) => AlertDialog(
                              title: const Text('📷 प्रोफ़ाइल फ़ोटो का लिंक डालें'),
                              content: TextField(controller: urlController, decoration: const InputDecoration(hintText: 'https://... फ़ोटो का URL')),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('रद्द')),
                                FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE23744)),
                                  onPressed: () async {
                                    final url = urlController.text.trim();
                                    if (url.isNotEmpty) {
                                      await db.collection('users').doc(u!.uid).update({'photoUrl': url});
                                      setState(() => userProfile['photoUrl'] = url);
                                    }
                                    Navigator.pop(dCtx);
                                  },
                                  child: const Text('सेव करें'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const CircleAvatar(radius: 12, backgroundColor: Color(0xFFE23744), child: Icon(Icons.camera_alt, size: 13, color: Colors.white)),
                      ),
                    ),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1C1C1C))),
                    const SizedBox(height: 3),
                    Text(email, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    if (phone.isNotEmpty) Text('📞 $phone', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ])),
                ]),
              ),

              const SizedBox(height: 10),

              // STATS ROW (POINTS & SPEED)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  Column(children: [
                    Text('$points', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF087E58))),
                    const Text('रिवॉर्ड Points', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                  Container(width: 1, height: 30, color: Colors.grey.shade300),
                  Column(children: [
                    const Text('20 Min', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFFE23744))),
                    const Text('एक्सप्रेस डिलीवरी', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                ]),
              ),

              const SizedBox(height: 14),

              // MENU OPTIONS
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.receipt_long, color: Color(0xFFE23744)),
                    title: const Text('मेरे पिछले ऑर्डर (Orders)', style: TextStyle(fontWeight: FontWeight.w800)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerOrdersScreen())),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF087E58)),
                    title: const Text('Sanchore VIP वॉलेट', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('$points पॉइंट्स उपलब्ध (₹${(points / 100).toStringAsFixed(2)})'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerWalletScreen())),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined, color: Colors.blue),
                    title: const Text('डिफ़ॉल्ट डिलीवरी पता', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(addressController.text.isNotEmpty ? addressController.text : 'पता सेट नहीं है'),
                    trailing: const Icon(Icons.edit, size: 18),
                    onTap: _openEditDialog,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.chat_bubble_outline, color: Color(0xFF25D366)),
                    title: const Text('WhatsApp सहायता (Live Chat)', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Text('+91 98288 34349 पर सीधा मैसेज करें'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => launchUrl(Uri.parse('https://wa.me/919828834349?text=नमस्ते,%20मुझे%20सांचोर%20बाज़ार%20से%20सहायता%20चाहिए।'), mode: LaunchMode.externalApplication),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_in_talk_outlined, color: Colors.orange),
                    title: const Text('हेल्पलाइन पर कॉल करें', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Text('+91 98288 34349'),
                    trailing: const Icon(Icons.call, size: 18),
                    onTap: () => launchUrl(Uri.parse('tel:+919828834349')),
                  ),
                ]),
              ),

              const SizedBox(height: 18),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFE23744)), padding: const EdgeInsets.all(14)),
                  icon: const Icon(Icons.logout, color: Color(0xFFE23744)),
                  label: const Text('लॉगआउट करें (Log out)', style: TextStyle(color: Color(0xFFE23744), fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    await auth.signOut();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                    }
                  },
                ),
              ),
              const SizedBox(height: 30),
            ]),
    );
  }
}

// -------------------------------------------------------------
// 6. सिम्पल फॉलबैक पैनल (SIMPLE PANEL)
// -------------------------------------------------------------
class SimplePanel extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const SimplePanel({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 75, color: const Color(0xFFE23744)),
              const SizedBox(height: 20),
              Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(description, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
