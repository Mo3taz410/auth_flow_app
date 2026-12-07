import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthClient {
  Future<AuthResponse> signUpWithEmail({required String email, required String password, required String displayName});
  Future<AuthResponse> signInWithEmail({required String email, required String password});
  Future<void> resetPassword({required String email});
  Future<AuthResponse> verifyOtp({required String otp, required String email});
  Future<UserResponse> updatePassword({required String password});
  Future<AuthResponse> signInWithIdToken({required String idToken, required OAuthProvider provider});
  Future<bool> signInWithOAuth({required String callbackUrl, required OAuthProvider provider});
  Future<void> signInWithPhoneNumber({required String phoneNumber});
  Future<AuthResponse> verifyPhoneNumber({required String phoneNumber, required String otpCode});
  User? get currentUser;
  Future<void> signOut();
  Stream<AuthState> get onAuthStateChange;
  Future<UserResponse> updateUser(UserAttributes attributes);
  Future<void> sendMagicLink({required String email});
  Future<void> deleteAccount();
}
