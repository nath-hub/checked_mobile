import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthRepository {
  // Remplacez par l'IP de votre serveur (10.0.2.2 pour l'émulateur Android vers localhost)
  final String baseUrl = "https://www.checked.zeta-app.fr/public/api";

  Future<Map<String, dynamic>> register(String name, String email) async {
    debugPrint('[AuthRepository] register request: name=$name email=$email');
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'name': name, 'email': email}),
      );

      debugPrint('[AuthRepository] register status: ${response.statusCode}');
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint("Inscription réussie : ${data['message']}");
        return {'success': true, 'data': data};
      } else {
        debugPrint("Erreur API: ${response.statusCode} - ${response.body}");
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de l\'inscription',
        };
      }
    } catch (e) {
      debugPrint("Erreur attrapée : $e");
      return {'success': false, 'message': "Connexion au serveur impossible"};
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String email, String code) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-email'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'code': code}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'token': data['token'], 'user': data['user']};
      } else {
        return {
          'success': false,
          'message': data['message'],
          'expired': data['expired'] ?? false, // Capture l'expiration (410)
        };
      }
    } catch (e) {
      return {'success': false, 'message': "Erreur de connexion au serveur"};
    }
  }

  Future<Map<String, dynamic>> getUserInfo(String token) async {
    debugPrint('[AuthRepository] getUserInfo token: $token');
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/user-info'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // Envoi du token indispensable
        },
      );

      debugPrint('[AuthRepository] getUserInfo status: ${response.statusCode}');
      debugPrint('[AuthRepository] getUserInfo body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'user': data['user']};
      } else {
        String message = 'Session expirée ou non autorisée';
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic> && data['message'] != null) {
            message = data['message'];
          }
        } catch (_) {}
        return {'success': false, 'message': message};
      }
    } catch (e) {
      debugPrint('[AuthRepository] getUserInfo error: $e');
      return {'success': false, 'message': 'Erreur réseau'};
    }
  }

  Future<Map<String, dynamic>> refreshToken({required String userEmail}) async {
    try {
      debugPrint('[AuthRepository] refreshToken request for email: $userEmail');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh-token'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': userEmail}),
      );

      debugPrint('[AuthRepository] refreshToken status: ${response.statusCode}');
      debugPrint('[AuthRepository] refreshToken body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'token': data['token'], 'user': data['user']};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors du rafraîchissement du token.',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion au serveur'};
    }
  }
}
