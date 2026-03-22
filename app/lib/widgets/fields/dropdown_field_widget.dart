import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class DropdownFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const DropdownFieldWidget({super.key, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: field.label,
        prefixIcon: const Icon(Icons.unfold_more_rounded),
      ),
      hint: const Text('Select an option'),
      items: field.options
          ?.map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
      onChanged: (_) {}, // required to make the field interactive
      validator: (v) => validate(v, field.validations, field.type),
      onSaved: (v) =>
          ref.read(formValuesProvider.notifier).setValue(field.id, v),
    );
  }
}
