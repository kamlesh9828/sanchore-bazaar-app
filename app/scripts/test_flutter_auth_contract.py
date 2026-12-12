from pathlib import Path

main = Path('lib/main.dart').read_text()
auth_service = Path('lib/services/auth_service.dart').read_text()
pubspec = Path('pubspec.yaml').read_text()
website = Path('website/index.html').read_text()

checks = {
    'customer registration keeps Firebase session': 'await auth.signOut();\n\n      if (!mounted) return;\n      _msg(\'आपका अकाउंट बन गया है। अब लॉगिन करें।\');' not in main,
    'customer registration validates created profile before navigation': "final profile = await db.collection('users').doc(createdUser.uid).get();" in main and "profile.data()?['role'] != 'customer'" in main,
    'customer registration routes directly to Customer Home': 'pushAndRemoveUntil(' in main and 'MaterialPageRoute(builder: (_) => const CustomerHome())' in main,
    'login confirms the active Firebase UID matches the credential': 'verifiedUser.uid != result.user!.uid' in main,
    'login normalizes email casing': "email: email.text.trim().toLowerCase()" in main,
    'inactive accounts are blocked on email login': "if (!active)" in main and 'आपका खाता निष्क्रिय है।' in main,
    'inactive accounts are blocked on Google login': "if (profile['active'] == false)" in main,
    'password reset normalizes email': 'sendPasswordResetEmail(email: email.trim().toLowerCase())' in auth_service,
    'customer registration uses the same normalized email in Firebase and profile': 'email: normalizedEmail,' in auth_service and auth_service.count('final normalizedEmail = email.trim().toLowerCase();') == 1,
    'website login checks Firestore profile and account active status': 'const profile=await db.collection(\"users\").doc(credential.user.uid).get()' in website and 'if(data.active===false)' in website,
    'website Google login checks account active status': 'if(profile.active===false)' in website,
    'website auth normalizes email': 'const email=$(\"email\").value.trim().toLowerCase()' in website,
    'release version is 1.6.3+56': 'version: 1.6.3+56' in pubspec,
}
for label, passed in checks.items():
    print(('PASS' if passed else 'FAIL') + ': ' + label)
if not all(checks.values()):
    raise SystemExit(1)
