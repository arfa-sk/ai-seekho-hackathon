import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart' as g_auth;
import 'package:flutter/foundation.dart';
import 'package:xidmat_app/core/config/api_config.dart';

class AuthApiService {
  String get baseUrl => ApiConfig.baseUrl;
  
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  final g_auth.GoogleSignIn _googleSignIn = g_auth.GoogleSignIn(
    clientId: kIsWeb ? ApiConfig.webClientId : null,
    serverClientId: kIsWeb ? null : ApiConfig.webClientId,
  );

  // 1. Email + Password Signup
  Future<Map<String, dynamic>?> signupWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      if (user != null) {
        return await _syncUserWithBackend(
          uid: user.uid,
          name: name,
          email: email,
          phone: phone ?? '',
          address: address ?? '',
        );
      }
      return null;
    } catch (e) {
      debugPrint('Signup error: $e');
      rethrow;
    }
  }

  // 2. Email + Password Login
  Future<Map<String, dynamic>?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user != null) {
        return await getUserByUid(result.user!.uid);
      }
      return null;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  // 3. Google Sign-In (Cross-Platform)
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      User? user;

      if (kIsWeb) {
        // WEB FLOW
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        UserCredential result = await _auth.signInWithPopup(googleProvider);
        user = result.user;
      } else {
        // MOBILE FLOW
        final g_auth.GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null;

        final g_auth.GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        UserCredential result = await _auth.signInWithCredential(credential);
        user = result.user;
      }

      if (user != null) {
        debugPrint('Firebase Google Sign-In Success: ${user.email}');
        
        // 1. Check if user exists in backend (timeout handled internally)
        debugPrint('Checking backend for UID: ${user.uid}...');
        final existingUser = await getUserByUid(user.uid);

        if (existingUser != null) {
          debugPrint('User found in backend, returning.');
          return existingUser;
        }

        // 2. If new, sync with backend (timeout handled internally)
        debugPrint('User not found, syncing with backend...');
        return await _syncUserWithBackend(
          uid: user.uid,
          name: user.displayName ?? 'New User',
          email: user.email ?? '',
          phone: user.phoneNumber ?? '',
          address: '',
        );
      }
      return null;
    } catch (e) {
      debugPrint('DETAILED Google Sign-In error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUserByUid(String uid) async {
    try {
      final url = '$baseUrl/users/uid/$uid';
      debugPrint('AUTH_API: Requesting user from URL: $url');
      final response = await http.get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      
      debugPrint('AUTH_API: Response status: ${response.statusCode}');
      debugPrint('AUTH_API: Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('AUTH_API: Error getting user by UID: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _syncUserWithBackend({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      final url = '$baseUrl/users';
      debugPrint('AUTH_API: Syncing user to URL: $url');
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': uid,
          'name': name,
          'email': email,
          'phone': phone,
          'address': address,
          'role': 'user',
        }),
      ).timeout(const Duration(seconds: 10));

      debugPrint('AUTH_API: Sync status: ${response.statusCode}');
      debugPrint('AUTH_API: Sync body snippet: ${response.body.length > 100 ? response.body.substring(0, 100) : response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map && data.containsKey('user')) {
            return Map<String, dynamic>.from(data['user']);
          }
          if (data is Map) {
            return Map<String, dynamic>.from(data);
          }
        } catch (e) {
          debugPrint('AUTH_API: JSON Parse Error: $e');
        }
      }
      return null;
    } catch (e) {
      debugPrint('AUTH_API: Sync error/timeout: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserByPhone(String phone) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/$phone'));
      if (response.statusCode == 200) return jsonDecode(response.body);
      return null;
    } catch (e) {
      return null;
    }
  }
}
