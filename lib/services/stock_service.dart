// ============================================================================
// FICHIER PARTAGÉ (Tickets 1 à 5) — Couche réseau HTTP / JSON (Supabase PostgREST)
// Chaque section ci-dessous correspond au ticket d'un membre précis.
// ============================================================================

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import '../models/assignment.dart';
import '../models/equipment.dart';
import '../models/user.dart';

/// Pure network/JSON service talking to Supabase PostgREST via package:http.
class StockService {
  // ==================== TICKET 1 (Membre 1) — Configuration HTTP & Utilisateurs ====================
  static const Duration _timeout = Duration(seconds: 15);

  static bool get isConfigured =>
      Env.supabaseUrl.isNotEmpty && Env.supabasePublishableKey.isNotEmpty;

  String get _restBase => '${Env.supabaseUrl}/rest/v1';

  Map<String, String> get _headers {
    final key = Env.supabasePublishableKey;
    return {
      'apikey': key,
      if (key.startsWith('eyJ')) 'Authorization': 'Bearer $key',
      'Content-Type': 'application/json',
      'Prefer': 'return=representation',
    };
  }

  void _ensureConfigured() {
    if (!isConfigured) {
      throw Exception('Configuration Supabase manquante dans .env');
    }
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}');
    }
  }

  List<Map<String, dynamic>> _decodeList(http.Response response) {
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List<dynamic>) {
      throw Exception('Format JSON inattendu');
    }
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<List<User>> fetchUsers() async {
    _ensureConfigured();
    final uri = Uri.parse('$_restBase/users?select=*&order=name.asc');
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    _ensureSuccess(response);
    return _decodeList(response).map(User.fromJson).toList();
  }

  Future<User> insertUser(User user) async {
    _ensureConfigured();
    final uri = Uri.parse('$_restBase/users');
    final response = await http
        .post(uri, headers: _headers, body: jsonEncode(user.toJson()))
        .timeout(_timeout);
    _ensureSuccess(response);
    final rows = _decodeList(response);
    return rows.isEmpty ? user : User.fromJson(rows.first);
  }

  // ==================== TICKET 2 (Membre 2) — Lecture de l'inventaire ====================
  Future<List<Equipment>> fetchEquipments() async {
    _ensureConfigured();
    final uri = Uri.parse(
      '$_restBase/equipments?select=*&order=reference.asc',
    );
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    _ensureSuccess(response);
    return _decodeList(response).map(Equipment.fromJson).toList();
  }

  // ==================== TICKET 3 (Membre 3) — Suppression d'équipement ====================
  Future<void> deleteEquipment(String id) async {
    _ensureConfigured();
    final uri = Uri.parse(
      '$_restBase/equipments?id=eq.${Uri.encodeComponent(id)}',
    );
    final response = await http
        .delete(uri, headers: _headers)
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  // ==================== TICKET 4 (Membre 4) — Création & Modification d'équipement ====================
  Future<Equipment> insertEquipment(Equipment equipment) async {
    _ensureConfigured();
    final uri = Uri.parse('$_restBase/equipments');
    final response = await http
        .post(uri, headers: _headers, body: jsonEncode(equipment.toJson()))
        .timeout(_timeout);
    _ensureSuccess(response);
    final rows = _decodeList(response);
    return rows.isEmpty ? equipment : Equipment.fromJson(rows.first);
  }

  Future<Equipment> updateEquipment(Equipment equipment) async {
    _ensureConfigured();
    final uri = Uri.parse(
      '$_restBase/equipments?id=eq.${Uri.encodeComponent(equipment.id)}',
    );
    final response = await http
        .patch(uri, headers: _headers, body: jsonEncode(equipment.toJson()))
        .timeout(_timeout);
    _ensureSuccess(response);
    final rows = _decodeList(response);
    return rows.isEmpty ? equipment : Equipment.fromJson(rows.first);
  }

  // ==================== TICKET 5 (Membre 5) — Affectations & Restitutions ====================
  Future<List<Assignment>> fetchAssignments() async {
    _ensureConfigured();
    final uri = Uri.parse(
      '$_restBase/assignments?select=*&order=start_date.desc',
    );
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    _ensureSuccess(response);
    return _decodeList(response).map(Assignment.fromJson).toList();
  }

  Future<Assignment> insertAssignment(Assignment assignment) async {
    _ensureConfigured();
    final uri = Uri.parse('$_restBase/assignments');
    final response = await http
        .post(uri, headers: _headers, body: jsonEncode(assignment.toJson()))
        .timeout(_timeout);
    _ensureSuccess(response);
    final rows = _decodeList(response);
    return rows.isEmpty ? assignment : Assignment.fromJson(rows.first);
  }

  Future<Assignment> closeAssignment(String id, DateTime endDate) async {
    _ensureConfigured();
    final uri = Uri.parse(
      '$_restBase/assignments?id=eq.${Uri.encodeComponent(id)}',
    );
    final response = await http
        .patch(
          uri,
          headers: _headers,
          body: jsonEncode({'end_date': endDate.toIso8601String()}),
        )
        .timeout(_timeout);
    _ensureSuccess(response);
    final rows = _decodeList(response);
    if (rows.isEmpty) {
      throw Exception('Affectation introuvable');
    }
    return Assignment.fromJson(rows.first);
  }
}
