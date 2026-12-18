# Forms that validate and submit

Use `package:duskmoon_form/duskmoon_form.dart` or the umbrella. The form package re-exports `flutter_bloc`. It keeps names such as `FormBloc` and `TextFieldBloc`, with `Dm` on the UI builders. For an independent toggle with no draft see [settings](duskmoon_settings.md).

## Connect a form from field to result

This example assumes a save function that completes on success and throws an `Exception` on failure. The caller owns persistence and the successful navigation. The field remains mounted on failure. Use an ancestor `Scaffold` for the error toast.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

class EmailForm extends FormBloc<String, String> {
  EmailForm(this.save) {
    addFieldBlocs(fieldBlocs: [email]);
  }

  final Future<void> Function(String) save;
  final email = TextFieldBloc<void>(
    validators: [FieldBlocValidators.required, FieldBlocValidators.email],
  );

  @override
  Future<void> onSubmitting() async {
    final address = email.value;
    try {
      await save(address);
    } on Exception {
      if (!isClosed) {
        emitFailure(failureResponse: 'Could not save the address.');
      }
      return;
    }
    if (!isClosed) {
      emitSuccess(successResponse: address);
    }
  }
}

Widget emailEditor({
  required Future<void> Function(String) save,
  required VoidCallback onSaved,
}) =>
    BlocProvider(
      create: (_) => EmailForm(save),
      child: Builder(
        builder: (context) {
          final form = context.read<EmailForm>();
          return DmFormBlocListener<EmailForm, String, String>(
            onSuccess: (_, state) => onSaved(),
            onFailure: (context, state) => showDmErrorToast(
              context: context,
              message: state.failureResponse ?? 'Please try again.',
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DmTextFieldBlocBuilder(
                  textFieldBloc: form.email,
                  enableOnlyWhenFormBlocCanSubmit: true,
                  decoration: const InputDecoration(labelText: 'Email address'),
                  keyboardType: TextInputType.emailAddress,
                  errorBuilder: (_, error) =>
                      error == FieldBlocValidatorsErrors.required
                          ? 'Enter an email address.'
                          : 'Check the email format.',
                ),
                const SizedBox(height: 16),
                BlocBuilder<EmailForm, FormBlocState<String, String>>(
                  builder: (_, state) => DmButton(
                    onPressed: state.canSubmit ? form.submit : null,
                    child:
                        Text(state is FormBlocSubmitting ? 'Saving…' : 'Save'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
```

The `BlocProvider(create:)` owns the form and closes it. The form closes its registered fields. Read the form below the provider. Keep `onSubmitting` free of widget contexts. Trigger navigation, feedback and focus changes from the listener.

## Choose the field and builder together

| Data | Field BLoC | Builder and required inputs |
| --- | --- | --- |
| Single or multi-line text | `TextFieldBloc` | `DmTextFieldBlocBuilder(textFieldBloc: …)`, `decoration`, optional `suffixButton` and `maxLines` |
| Boolean | `BooleanFieldBloc` | `DmCheckboxFieldBlocBuilder` or `DmSwitchFieldBlocBuilder` with `booleanFieldBloc` and `body` |
| One option | `SelectFieldBloc<T, E>` | `DmDropdownFieldBlocBuilder` or `DmRadioButtonGroupFieldBlocBuilder` with `selectFieldBloc` and `itemBuilder` returning `FieldItem(child: …)` |
| Several options | `MultiSelectFieldBloc<T, E>` | `DmCheckboxGroupFieldBlocBuilder` with `multiSelectFieldBloc` and a `FieldItem` builder |
| Selectable chips | Single or multi-select field | `DmChoiceChipFieldBlocBuilder` or `DmFilterChipFieldBlocBuilder` respectively. Return `ChipFieldItem(label: …)`. |
| Quantity | `InputFieldBloc<double, E>` | `DmSliderFieldBlocBuilder(inputFieldBloc: …)` with a valid initial value, min and max |
| Date or time | `InputFieldBloc<DateTime?, E>` or `InputFieldBloc<TimeOfDay?, E>` | `DmDateTimeFieldBlocBuilder` takes `dateTimeFieldBloc`, `format`, `initialDate`, `firstDate` and `lastDate`. `DmTimeFieldBlocBuilder` takes `timeFieldBloc`, `format` and `initialTime`. |
| Markdown or code | `MarkdownFieldBloc` or `CodeEditorFieldBloc` | `DmMarkdownFieldBlocBuilder(markdownFieldBloc: …)` or `DmCodeEditorFieldBlocBuilder(codeEditorFieldBloc: …)` |
| Nested or repeated inputs | `GroupFieldBloc` or `ListFieldBloc` | Register the parent. Use stable field identities when adding, removing or reordering rows. |

Here `T` is the option value and `E` is optional extra data. Check the resolved constructor when using a specialized field. Provide localized display strings separately from stored values.

## Handle validation and lifecycle

- A `Validator` returns `null` on success and an error value on failure. `FieldBlocValidators.email` permits empty input, so add `required` for a mandatory address. `required` also rejects `false`. Use it on a checkbox only for required consent. Revalidate dependent fields when the source changes.
- Use `asyncValidators` with `asyncValidatorDebounceTime` for remote checks. Avoid submitting while validation or a save is pending. Render field errors inline. `onSubmissionFailed` handles validation failure. `onFailure` handles an explicit `emitFailure` from the form.
- `state.canSubmit` governs whether a submit attempt is allowed. Final success normally prevents re-submission. Use `emitSuccess(canSubmitAgain: true)` for repeated saves. For initial remote data use `isLoading: true`, `onLoading`, `emitLoaded` or `emitLoadFailed`.
- For conditional and multi-step paths, register the right fields with `addFieldBlocs(step: …, fieldBlocs: …)`. Remove inactive required fields from validation when they no longer apply. `DmCanShowFieldBlocBuilder` controls visibility. Use `DmStepperFormBlocBuilder` with a `stepsBuilder` returning `FormBlocStep` items. Handle `currentStep`, `isLastStep` and `previousStep()`. Complete the flow only after final success.
- A long form can use `DmScrollableFormBlocManager` and `DmScrollableFieldBlocTarget` for error navigation. Use `DmFormThemeProvider` for localized field styles. Test empty and malformed input, failed save, retry, duplicate submission and preservation of entered values.
