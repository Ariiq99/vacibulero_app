import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Where Google sends the user back to the app on Android/iOS.
/// Must match the intent-filter in AndroidManifest.xml and the Redirect URL
/// added in Supabase (Authentication -> URL Configuration).
const oauthRedirect = 'io.supabase.vacibulero://login-callback/';

class AuthViewModel extends ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;
  StreamSubscription<AuthState>? _sub;

  AuthViewModel() {
    _sub = _client.auth.onAuthStateChange.listen((_) => notifyListeners());
  }

  User? get user => _client.auth.currentUser;
  String? get userId => user?.id;
  String? get email => user?.email;
  bool get loggedIn => user != null;

  String? get displayName {
    final meta = user?.userMetadata;
    final name = meta?['full_name'] ?? meta?['name'];
    return name is String && name.isNotEmpty ? name : null;
  }

  /// Opens Google sign-in in the browser. Returns an error message, or null
  /// when the browser was opened. The session arrives through the deep link,
  /// after which the router sends the user to /home.
  Future<String?> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : oauthRedirect,
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not open Google sign-in. Check your connection and try again.';
    }
  }

  Future<void> signOut() => _client.auth.signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
