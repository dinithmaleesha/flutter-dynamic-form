import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class DateFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const DateFieldWidget({super.key, required this.field});

  static final _format = DateFormat('MMM dd, yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FormField<DateTime>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) =>
          validate(v?.toIso8601String(), field.validations, field.type),
      onSaved: (v) => ref
          .read(formValuesProvider.notifier)
          .setValue(field.id, v?.toIso8601String()),
      builder: (state) {
        final colorScheme = Theme.of(context).colorScheme;
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: state.value ?? now,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (picked != null) state.didChange(picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: field.label,
                  errorText: hasError ? state.errorText : null,
                  prefixIcon: const Icon(Icons.calendar_month_rounded),
                  suffixIcon: Icon(
                    Icons.arrow_drop_down_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                child: Text(
                  state.value != null
                      ? _format.format(state.value!)
                      : 'Select a date',
                  style: TextStyle(
                    color: state.value != null
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
