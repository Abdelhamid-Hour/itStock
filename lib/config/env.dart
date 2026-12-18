// ============================================================================
// TICKET 1 (Membre 1) — App Shell, Configuration, Utilisateurs & Tableau de bord
// Rôle : Chargeur sans dépendance des variables .env (SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY).
// ============================================================================

import 'package:flutter/services.dart';

/// Zero-dependency loader for `.env` bundled as a Flutter asset.
class Env {
  static final Map<String, String> _values = {};

  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('.env');
      for (final line in raw.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final eqIndex = trimmed.indexOf('=');
        if (eqIndex <= 0) continue;

        final key = trimmed.substring(0, eqIndex).trim();
        var value = trimmed.substring(eqIndex + 1).trim();
        if ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'"))) {
          if (value.length >= 2) {
            value = value.substring(1, value.length - 1);
          }
        }
        _values[key] = value;
      }
    } catch (_) {
      // Missing .env asset falls back to empty values (local demo mode).
    }
  }

  static String get supabaseUrl {
    final raw =
        (_values['SUPABASE_URL'] ?? const String.fromEnvironment('SUPABASE_URL'))
            .trim();
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  static String get supabasePublishableKey {
    return (_values['SUPABASE_PUBLISHABLE_KEY'] ??
            _values['SUPABASE_ANON_KEY'] ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'))
        .trim();
  }
}
