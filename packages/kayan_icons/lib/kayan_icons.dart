library;
import 'package:material_ui/material_ui.dart';

abstract final class KayanIcons {
  static const home = Icons.home_outlined;
  static const settings = Icons.settings_outlined;
  static const assistant = Icons.auto_awesome_outlined;
  static const report = Icons.analytics_outlined;
  static const notification = Icons.notifications_none;
  static const search = Icons.search;
  static const back = Icons.arrow_back;
  static const forward = Icons.arrow_forward;
}

class KayanAnimatedIcon extends StatelessWidget {
  const KayanAnimatedIcon({super.key, required this.selected, required this.label,
    required this.inactive, required this.active, this.onPressed});
  final bool selected;
  final String label;
  final IconData inactive, active;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(tooltip: label, isSelected: selected,
    onPressed: onPressed, icon: AnimatedSwitcher(
      duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
        ? Duration.zero : const Duration(milliseconds: 180),
      child: Icon(selected ? active : inactive, key: ValueKey(selected))));
}

