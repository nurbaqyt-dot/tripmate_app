import 'package:flutter/material.dart';

enum AppButtonStyle { primary, secondary, text }

/// Общая кнопка с тремя стилями; высота основных кнопок — 56 px.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.icon,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final AppButtonStyle style;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isPrimary = style == AppButtonStyle.primary;
    final isText = style == AppButtonStyle.text;
    final foreground = isPrimary
        ? Theme.of(context).colorScheme.onPrimary
        : Theme.of(context).colorScheme.primary;
    final background = isPrimary
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.surface;

    final filledStyle = FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      minimumSize: const Size(0, 56),
      shape: const StadiumBorder(),
      textStyle: Theme.of(context).textTheme.titleMedium,
      side: style == AppButtonStyle.secondary
          ? BorderSide(color: Theme.of(context).dividerColor)
          : BorderSide.none,
    );

    final Widget buttonContent;
    if (isText) {
      buttonContent = icon == null
          ? TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(foregroundColor: foreground),
              child: Text(label),
            )
          : TextButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
              style: TextButton.styleFrom(foregroundColor: foreground),
            );
    } else {
      buttonContent = icon == null
          ? FilledButton(
              onPressed: onPressed,
              style: filledStyle,
              child: Text(label),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
              style: filledStyle,
            );
    }

    final button = SizedBox(height: isText ? 48 : 56, child: buttonContent);

    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
