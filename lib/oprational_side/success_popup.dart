import 'dart:async';

import 'package:flutter/material.dart';

Future<void> showFailedPopup(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 5),
}) async {
  await _showStatusPopup(
    context,
    title: 'Failed',
    message: message,
    accentColor: const Color(0xFFE24545),
    iconData: Icons.close,
    duration: duration,
  );
}

Future<void> showSuccessPopup(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 5),
}) async {
  await _showStatusPopup(
    context,
    title: 'Success',
    message: message,
    accentColor: const Color(0xFF0ABF53),
    iconData: Icons.check,
    duration: duration,
  );
}

Future<void> _showStatusPopup(
  BuildContext context, {
  required String title,
  required String message,
  required Color accentColor,
  required IconData iconData,
  required Duration duration,
}) async {
  final overlay = Overlay.of(context, rootOverlay: true);

  late final OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) {
      return _StatusPopupOverlay(
        title: title,
        message: message,
        accentColor: accentColor,
        iconData: iconData,
        onDismiss: () {
          try {
            entry.remove();
          } catch (_) {}
        },
      );
    },
  );

  overlay.insert(entry);

  Timer(duration, () {
    try {
      entry.remove();
    } catch (_) {}
  });
}

class _StatusPopupOverlay extends StatelessWidget {
  const _StatusPopupOverlay({
    required this.title,
    required this.message,
    required this.accentColor,
    required this.iconData,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final Color accentColor;
  final IconData iconData;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onDismiss,
            ),
          ),
          Center(
            child: Container(
              width: 240,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF2B7DBF),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        iconData,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
