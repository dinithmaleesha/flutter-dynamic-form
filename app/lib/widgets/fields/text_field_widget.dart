import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class TextFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const TextFieldWidget({super.key, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.placeholder,
        prefixIcon: const Icon(Icons.text_fields_rounded),
      ),
      validator: (v) => validate(v, field.validations, field.type),
      onSaved: (v) =>
          ref.read(formValuesProvider.notifier).setValue(field.id, v),
    );
  }
}
