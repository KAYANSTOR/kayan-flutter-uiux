library;
export 'src/advanced.dart';
import 'package:material_ui/material_ui.dart';

abstract final class KayanSpace {
  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32;
}

@immutable
class KayanTokens extends ThemeExtension<KayanTokens> {
  const KayanTokens({this.radius = 16, this.spacing = 16});
  final double radius, spacing;
  @override
  KayanTokens copyWith({double? radius, double? spacing}) =>
      KayanTokens(radius: radius ?? this.radius, spacing: spacing ?? this.spacing);
  @override
  KayanTokens lerp(covariant KayanTokens? other, double t) => other == null
      ? this
      : KayanTokens(radius: radius + (other.radius - radius) * t,
          spacing: spacing + (other.spacing - spacing) * t);
}

ThemeData kayanTheme({required Brightness brightness, Color seed = const Color(0xFF1F3B22)}) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  return ThemeData(useMaterial3: true, colorScheme: scheme,
      extensions: const [KayanTokens()],
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)))));
}

enum KayanButtonKind { primary, secondary, text }

class KayanButton extends StatelessWidget {
  const KayanButton({super.key, required this.label, this.onPressed, this.icon,
    this.loading = false, this.kind = KayanButtonKind.primary, this.loadingLabel = 'جارٍ التنفيذ'});
  final String label, loadingLabel;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final KayanButtonKind kind;
  @override
  Widget build(BuildContext context) {
    final callback = loading ? null : onPressed;
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      if (loading) ...[const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 8)]
      else if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
      Flexible(child: Text(loading ? loadingLabel : label, textAlign: TextAlign.center)),
    ]);
    return Semantics(button: true, enabled: callback != null, liveRegion: loading,
      child: switch (kind) {
        KayanButtonKind.primary => FilledButton(onPressed: callback, child: child),
        KayanButtonKind.secondary => OutlinedButton(onPressed: callback,
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)), child: child),
        KayanButtonKind.text => TextButton(onPressed: callback,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)), child: child),
      });
  }
}

class KayanCard extends StatelessWidget {
  const KayanCard({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final radius = Theme.of(context).extension<KayanTokens>()?.radius ?? 16;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    return Card(clipBehavior: Clip.antiAlias, elevation: 0, shape: shape,
      child: InkWell(onTap: onTap, child: Padding(
        padding: const EdgeInsets.all(KayanSpace.md), child: child)));
  }
}

class KayanField extends StatelessWidget {
  const KayanField({super.key, required this.label, this.controller, this.validator,
    this.keyboardType, this.obscureText = false});
  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  @override
  Widget build(BuildContext context) => TextFormField(controller: controller,
    validator: validator, keyboardType: keyboardType, obscureText: obscureText,
    decoration: InputDecoration(labelText: label));
}

class KayanStatePanel extends StatelessWidget {
  const KayanStatePanel({super.key, required this.title, required this.icon,
    this.message, this.action});
  final String title;
  final IconData icon;
  final String? message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
      if (message != null) ...[const SizedBox(height: 8), Text(message!, textAlign: TextAlign.center)],
      if (action != null) ...[const SizedBox(height: 16), action!],
    ])));
}

Future<T?> showKayanSheet<T>(BuildContext context, {required WidgetBuilder builder}) =>
  showModalBottomSheet<T>(context: context, isScrollControlled: true, useSafeArea: true,
    showDragHandle: true, builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: builder(context)));

class KayanAdaptiveNavigation extends StatelessWidget {
  const KayanAdaptiveNavigation({super.key, required this.destinations, required this.index,
    required this.onSelected, required this.child});
  final List<NavigationDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    if (constraints.maxWidth >= 840) {
      return Scaffold(body: Row(children: [
        NavigationRail(selectedIndex: index, onDestinationSelected: onSelected,
          labelType: NavigationRailLabelType.all,
          destinations: destinations.map((d) => NavigationRailDestination(
            icon: d.icon, selectedIcon: d.selectedIcon, label: Text(d.label))).toList()),
        const VerticalDivider(width: 1), Expanded(child: child),
      ]));
    }
    return Scaffold(body: child, bottomNavigationBar: NavigationBar(
      destinations: destinations, selectedIndex: index, onDestinationSelected: onSelected));
  });
}


