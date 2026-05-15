import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart' as g_auth;

class AuthApiService {
  final String baseUrl = 'http://localhost:8000';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Using the prefixed class name with the Correct Original Web Client ID
  final g_auth.GoogleSignIn _googleSignIn = g_auth.GoogleSignIn(
    clientId: '169165339541-i3djkqlirlbnn9cv5lu3i8efg9bcm40s.apps.googleusercontent.com',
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
      print('Signup error: $e');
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
      print('Login error: $e');
      rethrow;
    }
  }

  // 3. Google Sign-In (Improved Native Firebase Flow for Web)
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      // Create a Google Provider
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      
      // Force account selection every time
      googleProvider.setCustomParameters({
        'prompt': 'select_account'
      });

      // Trigger the Popup (This is the standard Firebase way for Web)
      UserCredential result = await _auth.signInWithPopup(googleProvider);
      User? user = result.user;

      if (user != null) {
        print('Firebase Google Sign-In Success: ${user.email}');
        
        // Check if user exists in our FastAPI backend
        final existingUser = await getUserByUid(user.uid);
        if (existingUser != null) return existingUser;

        // If new, sync with backend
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
      print('DETAILED Google Sign-In error: $e');
      rethrow; // Catch this in the UI to show the red bar
    }
  }

  Future<Map<String, dynamic>?> getUserByUid(String uid) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/uid/$uid'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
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
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': uid,
          'name': name,
          'email': email,
          'phone': phone,
          'address': address,
          'role': 'user',
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['user'];
      }
      return null;
    } catch (e) {
      print('Sync error: $e');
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
