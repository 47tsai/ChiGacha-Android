import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';

const double _buttonHeight = 48;
const double _buttonRadius = 12;

/// Full width filled button.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.title,
    this.bgColor,
    this.isEnable = true,
    this.onTap,
  });

  final String title;
  final Color? bgColor;
  final bool isEnable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = bgColor ?? ChiColors.accent;
    // 次要按鈕（sunken 底）用淺色字＋邊框，主要按鈕（accent 底）用深色字
    final bool secondary = color == ChiColors.surfaceSunken;
    return FilledButton(
      onPressed: isEnable ? onTap : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(_buttonHeight),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_buttonRadius)),
        side: secondary
            ? const BorderSide(color: ChiColors.borderStrong)
            : null,
        backgroundColor: color,
        foregroundColor:
            secondary ? ChiColors.textPrimary : ChiColors.onAccent,
        disabledBackgroundColor: ChiColors.surfaceRaised,
        disabledForegroundColor: ChiColors.textMuted,
        textStyle: const TextStyle(fontSize: 16),
      ),
      child: Text(title),
    );
  }
}

/// Full width button with a light background, used for secondary actions.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.title,
    this.bgColor,
    this.titleColor,
    this.onTap,
  });

  final String title;
  final Color? bgColor;
  final Color? titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(_buttonHeight),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_buttonRadius)),
        backgroundColor: bgColor ?? ChiColors.surfaceSunken,
        foregroundColor: titleColor ?? ChiColors.textPrimary,
        side: const BorderSide(color: ChiColors.borderStrong),
        textStyle: const TextStyle(fontSize: 16),
      ),
      child: Text(title),
    );
  }
}

/// Dialog showing a long text with a single action button.
/// The dialog stays open after the action, close it with the close icon or by tapping outside.
class ScrollableTextDialog extends StatelessWidget {
  const ScrollableTextDialog({
    super.key,
    required this.title,
    required this.contentText,
    required this.submitText,
    this.submitBgColor,
    this.onSubmitClick,
  });

  final String title;
  final String contentText;
  final String submitText;
  final Color? submitBgColor;
  final VoidCallback? onSubmitClick;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ChiColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ChiColors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        color: ChiColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close,
                      color: ChiColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                child: SingleChildScrollView(
                  child: SelectableText(
                    contentText,
                    style: const TextStyle(
                        color: ChiColors.textSecondary, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: MainButton(
                title: submitText,
                bgColor: submitBgColor,
                onTap: onSubmitClick,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Show a short message in the center of the screen.
void showCenterToast({
  required String text,
  required BuildContext context,
  Duration duration = const Duration(seconds: 2),
}) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final OverlayEntry entry = OverlayEntry(
    builder: (context) => Center(
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Material(
            color: ChiColors.surfaceRaised,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: ChiColors.textPrimary, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(duration, () {
    if (entry.mounted) {
      entry.remove();
    }
  });
}
