import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

import '../config/env.dart';

class Account {
  static final signedIn = ValueNotifier(false);
  static const adminEmail = String.fromEnvironment('ITSTOCK_ADMIN_EMAIL');
  static final _auth = SupabaseClient(
    Env.supabaseUrl,
    Env.supabasePublishableKey,
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
  ).auth;

  static String get token {
    final session = _auth.currentSession;
    if (!signedIn.value || session == null) throw StateError('Session expirée');
    return session.accessToken;
  }

  static Future<void> login(String email, String password) async {
    await _auth.signInWithPassword(email: email, password: password);

    signedIn.value = true;
  }

  static Future<void> register(String email, String password) async {
    final response = await _auth.signUp(email: email, password: password);

    if (response.session != null) signedIn.value = true;
  }

  static Future<void> change(String current, String next) async {
    final email = _auth.currentUser!.email!;
    await _auth.signInWithPassword(email: email, password: current);
    await _auth.updateUser(
      UserAttributes(password: next, currentPassword: current),
    );
  }

  static Future<void> logout() async {
    signedIn.value = false;
    try {
      await _auth.signOut(scope: SignOutScope.local);
    } on AuthException catch (_) {
      return;
    }
  }
}
