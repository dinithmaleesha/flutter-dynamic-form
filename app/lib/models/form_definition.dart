class FormDefinition {
  final String id;
  final String title;
  final List<FormFieldModel> fields;

  const FormDefinition({
    required this.id,
    required this.title,
    required this.fields,
  });

  factory FormDefinition.fromJson(Map<String, dynamic> json) {
    return FormDefinition(
      id: json['id'] as String,
      title: json['title'] as String,
      fields: (json['fields'] as List)
          .map((f) => FormFieldModel.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FormFieldModel {
  final String id;
  final String label;
  final FieldType type;
  final String? placeholder;
  final List<String>? options;
  final List<ValidationRule> validations;

  const FormFieldModel({
    required this.id,
    required this.label,
    required this.type,
    this.placeholder,
    this.options,
    required this.validations,
  });

  factory FormFieldModel.fromJson(Map<String, dynamic> json) {
    return FormFieldModel(
      id: json['id'] as String,
      label: json['label'] as String,
      type: FieldType.fromString(json['type'] as String),
      placeholder: json['placeholder'] as String?,
      options:
          (json['options'] as List?)?.map((o) => o as String).toList(),
      validations: (json['validations'] as List? ?? [])
          .map((v) => ValidationRule.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }
}

enum FieldType {
  text,
  number,
  dropdown,
  checkbox,
  radio,
  date;

  static FieldType fromString(String value) {
    return FieldType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FieldType.text,
    );
  }
}

class ValidationRule {
  final String type;
  final String message;
  final dynamic value;

  const ValidationRule({
    required this.type,
    required this.message,
    this.value,
  });

  factory ValidationRule.fromJson(Map<String, dynamic> json) {
    return ValidationRule(
      type: json['type'] as String,
      message: json['message'] as String,
      value: json['value'],
    );
  }
}
