import 'package:flutter/material.dart';

enum AppButtonStyle { primary, secondary, text, destructive }

/// Общая кнопка с тремя стилями; высота основных кнопок — 56 px.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.icon,
    this.expand = true,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final IconData? icon;
  final bool expand;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isPrimary = style == AppButtonStyle.primary;
    final isText = style == AppButtonStyle.text;
    final isDestructive = style == AppButtonStyle.destructive;
    final foreground = isDestructive
        ? Theme.of(context).colorScheme.onError
        : isPrimary
        ? Theme.of(context).colorScheme.onPrimary
        : Theme.of(context).colorScheme.primary;
    final background = isDestructive
        ? Theme.of(context).colorScheme.error
        : isPrimary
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
    final VoidCallback? enabledAction = isLoading ? null : onPressed;
    if (isLoading) {
      buttonContent = Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: foreground),
        ),
      );
    } else if (isText) {
      buttonContent = icon == null
          ? TextButton(
              onPressed: enabledAction,
              style: TextButton.styleFrom(foregroundColor: foreground),
              child: Text(label),
            )
          : TextButton.icon(
              onPressed: enabledAction,
              icon: Icon(icon),
              label: Text(label),
              style: TextButton.styleFrom(foregroundColor: foreground),
            );
    } else {
      buttonContent = icon == null
          ? FilledButton(
              onPressed: enabledAction,
              style: filledStyle,
              child: Text(label),
            )
          : FilledButton.icon(
              onPressed: enabledAction,
              icon: Icon(icon),
              label: Text(label),
              style: filledStyle,
            );
    }

    final button = SizedBox(
      height: isText ? 48 : 56,
      child: isLoading
          ? FilledButton(
              onPressed: null,
              style: filledStyle,
              child: buttonContent,
            )
          : buttonContent,
    );

    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
