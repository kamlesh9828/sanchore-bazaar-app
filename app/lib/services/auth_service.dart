import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'worker_api.dart';

/// Customer registration and pending staff applications.
class AuthService {
  final FirebaseAuth auth;

  AuthService({FirebaseAuth? auth}) : auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => auth.currentUser;

  Stream<User?> get authStateChanges => auth.authStateChanges();

  Future<UserCredential> loginWithGoogle() async {
    // Firebase's web SDK owns the popup/redirect flow. The google_sign_in
    // plugin is used only on native platforms.
    if (kIsWeb) {
      return auth.signInWithPopup(GoogleAuthProvider());
    }

    final GoogleSignIn googleSignIn = GoogleSignIn();
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google Sign-In रद्द किया गया।');
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return auth.signInWithCredential(credential);
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) =>
      auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

  Future<UserCredential> registerCustomer({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await WorkerApi.postPublic('/api/checkRegistrationPhone', {
      'phone': phone.trim(),
      'email': email.trim().toLowerCase(),
    });
    final normalizedEmail = email.trim().toLowerCase();
    final credential = await auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('खाता नहीं बन सका। कृपया दोबारा प्रयास करें।');
    }

    try {
      await WorkerApi.post('/api/registerCustomerProfile', {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': normalizedEmail,
      });
    } catch (_) {
      // Avoid leaving an orphan Firebase Auth account when profile creation fails.
      try {
        await user.delete();
      } catch (_) {
        // The original registration error is more useful to the caller.
      }
      rethrow;
    }

    return credential;
  }

  Future<UserCredential> registerShopkeeper({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) =>
      _registerStaff(
        role: 'shopkeeper',
        name: name,
        phone: phone,
        email: email,
        password: password,
      );

  Future<UserCredential> registerDelivery({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) =>
      _registerStaff(
        role: 'delivery',
        name: name,
        phone: phone,
        email: email,
        password: password,
      );

  Future<UserCredential> _registerStaff({
    required String role,
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    if (name.trim().length < 2 ||
        phone.trim().length < 8 ||
        password.length < 6) {
      throw Exception(
        'नाम, सही मोबाइल नंबर और कम से कम 6 अक्षरों का पासवर्ड भरें।',
      );
    }

    final enteredEmail = email.trim().toLowerCase();
    await WorkerApi.postPublic('/api/checkRegistrationPhone', {
      'phone': phone.trim(),
      'email': email.trim().toLowerCase(),
    });
    final signedInUser = auth.currentUser;

    // Same account already logged in: use its existing session.
    if (signedInUser != null &&
        (signedInUser.email ?? '').toLowerCase() == enteredEmail) {
      await WorkerApi.post('/api/applyStaffRegistration', {
        'role': role,
        'name': name.trim(),
        'phone': phone.trim(),
        'email': enteredEmail,
      });

      return await auth.signInWithEmailAndPassword(
        email: enteredEmail,
        password: password,
      );
    }

    // Different old account: logout automatically.
    if (signedInUser != null) {
      await auth.signOut();
    }

    // Create and login the new staff account.
    final credential = await auth.createUserWithEmailAndPassword(
      email: enteredEmail,
      password: password,
    );

    // Submit application through Cloudflare Worker.
    try {
      await WorkerApi.post('/api/applyStaffRegistration', {
        'role': role,
        'name': name.trim(),
        'phone': phone.trim(),
        'email': enteredEmail,
      });
    } catch (_) {
      try {
        await credential.user?.delete();
      } catch (_) {
        // Preserve the profile-registration error.
      }
      rethrow;
    }

    return credential;
  }

  Future<void> logout() async {
    try {
      if (!kIsWeb) await GoogleSignIn().signOut();
    } catch (_) {
      // Continue Firebase sign-out even if Google session cleanup fails.
    }
    await auth.signOut();
  }

  Future<void> resetPassword(String email) =>
      auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
}
