import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class NumberFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const NumberFieldWidget({super.key, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9\.]'))],
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.placeholder,
        prefixIcon: const Icon(Icons.pin_rounded),
      ),
      validator: (v) => validate(num.tryParse(v ?? ''), field.validations, field.type),
      onSaved: (v) => ref
          .read(formValuesProvider.notifier)
          .setValue(field.id, num.tryParse(v ?? '')),
    );
  }
}
