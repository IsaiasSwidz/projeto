import 'dart:convert';

import 'package:flutter/services.dart';

class SupabaseConfig {
  const SupabaseConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;

  static Future<SupabaseConfig> load() async {
    final raw = await rootBundle.loadString('supabase/config.example.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;

    return SupabaseConfig(
      supabaseUrl: json['supabaseUrl'] as String,
      supabaseAnonKey: json['supabaseAnonKey'] as String,
    );
  }
}
