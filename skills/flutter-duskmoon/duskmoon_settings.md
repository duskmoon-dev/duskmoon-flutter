# Preferences and settings

Import `package:duskmoon_settings/duskmoon_settings.dart` or the umbrella. Group independently applied preferences with `SettingsList` → `SettingsSection` → `SettingsTile`. For a shared submit, dependent validation, or multi-step draft, use the [form guide](duskmoon_form.md).

## Bind the displayed value to the owner

The parent supplies the current values and rebuilds after a callback. Keep storage IDs stable when translating labels. Handle persistence errors in the owner by restoring the last saved value and offering retry.

```dart
import 'package:duskmoon_settings/duskmoon_settings.dart';
import 'package:flutter/material.dart';

Widget notificationSettings({
  required bool enabled,
  required String frequency,
  required ValueChanged<bool> setEnabled,
  required ValueChanged<String> setFrequency,
}) {
  return SettingsList(
    sections: [
      SettingsSection(
        title: const Text('Notifications'),
        tiles: [
          SettingsTile.switchTile(
            title: const Text('Email summaries'),
            initialValue: enabled,
            onToggle: setEnabled,
          ),
          SettingsTile.select(
            title: const Text('Frequency'),
            enabled: enabled,
            options: const [
              SettingsOption(value: 'daily', label: 'Daily'),
              SettingsOption(value: 'weekly', label: 'Weekly'),
            ],
            selectValue: frequency,
            onSelectChanged: (value) {
              if (value != null) setFrequency(value);
            },
          ),
        ],
      ),
    ],
  );
}
```

## Pick a row

| Job | Constructor and state |
| --- | --- |
| Show a value or open a nested route | `SettingsTile` or `SettingsTile.navigation` with `title`, `value` and `onPressed: (context) { … }` |
| Toggle immediately | `.switchTile(initialValue: …, onToggle: …)` receives a `bool` |
| Show a checked choice | `.checkTile(checked: …, onPressed: …)` receives a context. Update the selection yourself. |
| Edit text | `.input(inputValue: …, onInputChanged: …)` or `.textarea(textareaValue: …, onTextareaChanged: …)`. Set a hint and appropriate length limit. |
| Adjust a quantity | `.slider(sliderValue: …, onSliderChanged: …)` uses doubles. Keep the value between `sliderMin` and `sliderMax`. Use `sliderDivisions` for steps. |
| Choose one | `.select` uses `selectValue`/`onSelectChanged`. `.radioGroup` uses `radioValue`/`onRadioChanged`. Both use `List<SettingsOption>` and nullable string callbacks. |
| Choose several | `.checkboxGroup(options: …, checkboxValues: …, onCheckboxChanged: …)` uses a `Set<String>` of option values. |
| Supply a specialized row | `CustomSettingsTile(child: …)`. Provide keyboard, disabled and semantics behavior in the child. |

## Composition checks

- A list manages its own scrolling. Give it a bounded height, usually the scaffold body. In an existing short scrolling form use `shrinkWrap: true` and `NeverScrollableScrollPhysics` to keep one scroll owner.
- The list resolves the app's platform style by default. Its optional `platform` takes `DevicePlatform`, such as `DevicePlatform.windows`. Keep list, inherited `SettingsTheme` and [platform overrides](duskmoon_theme.md) aligned. Individual tiles also consult the inherited settings platform. Avoid mixing conflicting overrides.
- `SettingsThemeData.withContext` derives colors from the host. Inspect a section with long labels and disabled rows in the actual target style. Verify a change, rebuild, reload and failed write. Avoid saving every keystroke to a remote service.
