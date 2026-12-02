import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// iOS number pads have no return key, so there is no way to close them.
/// Shows a thin "Done" bar on top of any open keyboard (like the native
/// input accessory) and reserves its height so nothing hides under it.
class KeyboardDoneBar extends StatelessWidget {
  const KeyboardDoneBar({super.key, required this.child, @visibleForTesting this.force = false});

  final Widget child;
  final bool force;

  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final keyboard = mq.viewInsets.bottom;
    final enabled = force || defaultTargetPlatform == TargetPlatform.iOS;
    if (!enabled || keyboard <= 0) return child;
    final t = Theme.of(context);
    return Stack(
      children: [
        MediaQuery(
          data: mq.copyWith(viewInsets: mq.viewInsets.copyWith(bottom: keyboard + height)),
          child: child,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: keyboard,
          height: height,
          child: Material(
            color: t.colorScheme.surfaceContainerHigh,
            child: Row(
              children: [
                const Spacer(),
                TextButton(
                  key: const Key('keyboardDone'),
                  onPressed: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
