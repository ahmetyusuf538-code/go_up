import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/program_rules.dart';

class ProgramRulesLoader {
  static ProgramRules? _cached;

  static Future<ProgramRules> load() async {
    if (_cached != null) return _cached!;
    final jsonString = await rootBundle.loadString('assets/program_rules.json');
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    _cached = ProgramRules.fromJson(json);
    return _cached!;
  }
}
