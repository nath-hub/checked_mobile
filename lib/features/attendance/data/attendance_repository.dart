import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AttendanceRepository {
  final String baseUrl = "https://www.checked.zeta-app.fr/public/api";

  Future<Map<String, dynamic>> sendScanData({
    required String qrToken,
    required double lat,
    required double lng,
    required String authToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/scan'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({'token': qrToken, 'lat': lat, 'lng': lng}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'message': 'Erreur de connexion au serveur'};
    }
  }

  // ...existing code...
  Future<Map<String, dynamic>> getTodayAttendance({
    required String authToken,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/attendance/today'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion au serveur'};
    }
  }

  Future<List<dynamic>> getHistory({required String authToken}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/attendance/history'),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body); // Retourne la liste des records
    } else {
      throw Exception('Erreur lors de la récupération de l\'historique');
    }
  }

  Future<List<dynamic>> getAllHistory({
    required String authToken,
    String? date,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/admin/attendance-records',
    ).replace(queryParameters: date != null ? {'date': date} : null);

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $authToken',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Erreur lors du chargement');
  }

  Future<List<dynamic>> getAllHistoryFull({required String authToken}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/attendance-records/full'),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 403) {
      throw Exception('Accès refusé : Droits admin requis');
    } else {
      throw Exception('Erreur serveur');
    }
  }

  Future<Map<String, dynamic>> getAllUsers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/all-users'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Erreur lors de la récupération des utilisateurs');
    }
  }

  // Dans ton AttendanceRepository
  Future<Map<String, dynamic>> activateUser(String token, int userId) async {
    // AJOUTE CE PRINT pour voir l'URL exacte générée
    print("URL d'appel : $baseUrl/admin/activate-user/$userId");

    final response = await http.get(
      Uri.parse('$baseUrl/admin/activate-user/$userId'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception(
        'Erreur serveur (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<List<dynamic>> getUserHistoryAdmin(String token, int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/attendance/history/$userId'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Impossible de charger l\'historique de l\'employé');
    }
  }

  Future<bool> logout(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Erreur logout API: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> updateMotif({
    required int attendanceId,
    required String authToken,
    required Map<String, String> motifs,
  }) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/attendance/update-motif/$attendanceId',
      ), // L'ID est utilisé ici
      headers: {
        'Authorization': 'Bearer $authToken',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    
      body: jsonEncode(motifs),
     
    );   
    debugPrint("URL d'appel: $attendanceId"); 
    debugPrint("Response Body: ${response.body}");
    return jsonDecode(response.body);
  }
}
