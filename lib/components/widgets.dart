import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';

const double _buttonHeight = 48;
const double _buttonRadius = 12;

/// Full width filled button.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.title,
    this.secondary = false,
    this.success = false,
    this.isEnable = true,
    this.onTap,
  });

  final String title;
  // 次要按鈕：sunken 底＋邊框；success：成功色底（如複製連結）
  final bool secondary;
  final bool success;
  final bool isEnable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.chi;
    final Color color =
        secondary ? c.surfaceSunken : (success ? c.success : c.accent);
    return FilledButton(
      onPressed: isEnable ? onTap : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(_buttonHeight),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_buttonRadius)),
        side: secondary ? BorderSide(color: c.borderStrong) : null,
        backgroundColor: color,
        foregroundColor: secondary ? c.textPrimary : c.onAccent,
        disabledBackgroundColor: c.surfaceRaised,
        disabledForegroundColor: c.textMuted,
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
    this.onTap,
  });

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.chi;
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(_buttonHeight),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_buttonRadius)),
        backgroundColor: c.surfaceSunken,
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.borderStrong),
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
    this.submitSuccess = false,
    this.onSubmitClick,
  });

  final String title;
  final String contentText;
  final String submitText;
  final bool submitSuccess;
  final VoidCallback? onSubmitClick;

  @override
  Widget build(BuildContext context) {
    final c = context.chi;
    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.borderSubtle),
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
                    style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: c.textSecondary),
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
                    style:
                        TextStyle(color: c.textSecondary, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: MainButton(
                title: submitText,
                success: submitSuccess,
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
            color: context.chi.surfaceRaised,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: context.chi.textPrimary, fontSize: 14),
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
