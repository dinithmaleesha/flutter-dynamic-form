import '../models/form_definition.dart';

/// Returns an error message string, or null when the value is valid.
String? validate(dynamic value, List<ValidationRule> rules, FieldType type) {
  for (final rule in rules) {
    final error = _check(value, rule, type);
    if (error != null) return error;
  }
  return null;
}

String? _check(dynamic value, ValidationRule rule, FieldType type) {
  switch (rule.type) {
    // ── Presence ──────────────────────────────────────────────────────────────
    case 'required':
      if (type == FieldType.checkbox) {
        return (value == true) ? null : rule.message;
      }
      final isEmpty = value == null ||
          (value is String && value.trim().isEmpty);
      return isEmpty ? rule.message : null;

    // ── String length ─────────────────────────────────────────────────────────
    case 'minLength':
      final str = (value as String? ?? '').trim();
      final min = (rule.value as num).toInt();
      return str.length < min ? rule.message : null;

    case 'maxLength':
      final str = (value as String? ?? '').trim();
      final max = (rule.value as num).toInt();
      return str.length > max ? rule.message : null;

    // ── Number range ──────────────────────────────────────────────────────────
    case 'min':
      final num? parsed = _parseNum(value);
      if (parsed == null) return null;
      return parsed < (rule.value as num) ? rule.message : null;

    case 'max':
      final num? parsed = _parseNum(value);
      if (parsed == null) return null;
      return parsed > (rule.value as num) ? rule.message : null;

    // ── Patterns ──────────────────────────────────────────────────────────────
    case 'email':
      final str = (value as String? ?? '').trim();
      if (str.isEmpty) return null;
      final regex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w]{2,}$');
      return regex.hasMatch(str) ? null : rule.message;

    case 'pattern':
      final str = (value as String? ?? '').trim();
      if (str.isEmpty) return null;
      final regex = RegExp(rule.value as String);
      return regex.hasMatch(str) ? null : rule.message;

    default:
      return null;
  }
}

num? _parseNum(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString());
}
