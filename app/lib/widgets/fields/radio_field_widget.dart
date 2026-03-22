import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class RadioFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const RadioFieldWidget({super.key, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) => validate(v, field.validations, field.type),
      onSaved: (v) =>
          ref.read(formValuesProvider.notifier).setValue(field.id, v),
      builder: (state) {
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Label ──────────────────────────────────────────────────────
            Row(
              children: [
                Icon(
                  Icons.radio_button_checked_rounded,
                  size: 20,
                  color: hasError ? colorScheme.error : colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  field.label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: hasError ? colorScheme.error : null,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Options ────────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError
                      ? colorScheme.error
                      : colorScheme.outlineVariant,
                  width: hasError ? 1.5 : 1,
                ),
              ),
              child: RadioGroup<String>(
                groupValue: state.value,
                onChanged: (v) => state.didChange(v),
                child: Column(
                  children: field.options
                          ?.asMap()
                          .entries
                          .map(
                            (entry) => Column(
                              children: [
                                RadioListTile<String>(
                                  title: Text(entry.value),
                                  value: entry.value,
                                  dense: true,
                                ),
                                if (entry.key < (field.options!.length - 1))
                                  Divider(
                                    height: 1,
                                    indent: 52,
                                    color: colorScheme.outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                              ],
                            ),
                          )
                          .toList() ??
                      [],
                ),
              ),
            ),

            // ── Error text ─────────────────────────────────────────────────
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Text(
                  state.errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
