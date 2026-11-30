import 'package:auth_flow_app/core/error/exceptions.dart';
import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:auth_flow_app/features/auth/data/models/user_model.dart';
import 'package:auth_flow_app/features/auth/data/datasources/social_auth_datasource.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

class SocialAuthDataSourceImpl implements SocialAuthDataSource {
  final AuthClient _authClient;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isGoogleSignInInitialized = false;

  SocialAuthDataSourceImpl(this._authClient);

  Future<void> ensureGoogleSignInInitialized() async {
    if (_isGoogleSignInInitialized) return;
    await _googleSignIn.initialize(
      serverClientId: '593794415929-kqb7sb3vfd9o91l2qptkdrsg1t643quf.apps.googleusercontent.com',
    );
    _isGoogleSignInInitialized = true;
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      await ensureGoogleSignInInitialized();
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      if (googleUser.authentication.idToken == null) {
        throw AuthException('Google sign-in canceled');
      }
      final AuthResponse authResponse = await _authClient.signInWithIdToken(
        idToken: googleUser.authentication.idToken!,
        provider: OAuthProvider.google,
      );
      if (authResponse.user == null) {
        throw AuthException('Failed to sign in with Google');
      }
      return UserModel.fromSupabaseUser(authResponse.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with Google: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithApple() async {
    try {
      // TODO: Implement signInWithApple
      throw UnimplementedError('signInWithApple not implemented yet');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with Apple: ${e.toString()}');
    }
  }

  @override
  Future<void> signInWithGitHub() async {
    try {
      final bool launched = await _authClient.signInWithOAuth(
        callbackUrl: 'com.mo3taz.authflow://login-callback/',
        provider: OAuthProvider.github,
      );
      if (!launched) {
        throw AuthException('GitHub sign-in canceled');
      }
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with GitHub: ${e.toString()}');
    }
  }
}
