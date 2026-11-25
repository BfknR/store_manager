import 'package:flutter/material.dart';

/// Looks like a text field but opens a picker (date, time…) when tapped.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.text,
    required this.onTap,
    this.onClear,
    this.errorText,
  });

  final String label;
  final IconData icon;

  /// Shown value, or null to show it empty.
  final String? text;
  final VoidCallback onTap;

  /// When set and there is a value, shows a button to empty the field.
  final VoidCallback? onClear;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        isEmpty: text == null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          errorText: errorText,
          suffixIcon: onClear != null && text != null
              ? IconButton(
                  tooltip: "Clear",
                  icon: Icon(Icons.clear),
                  onPressed: onClear,
                )
              : null,
        ),
        child: Text(text ?? ""),
      ),
    );
  }
}
