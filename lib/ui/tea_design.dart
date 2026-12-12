import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class Tea {
  static const brown = Color(0xff503729);
  static const brownDeep = Color(0xff3b2820);
  static const brownSoft = Color(0xff705245);
  static const yellow = Color(0xffe7cb16);
  static const sand = Color(0xffede1c8);
  static const cream = Color(0xfffaf7f0);
  static const ink = Color(0xff26231f);
  static const muted = Color(0xff8a7f72);
  static const line = Color(0xffe5dfd5);
  static const green = Color(0xff398052);
  static const red = Color(0xffc14444);
  static const amber = Color(0xffb07a1e);
  static const radius = BorderRadius.all(Radius.circular(12));
  static const radiusSmall = BorderRadius.all(Radius.circular(8));
  static const radiusLarge = BorderRadius.all(Radius.circular(18));
}

ThemeData teaTheme() {
  const colors = ColorScheme.light(
    primary: Tea.brown,
    onPrimary: Colors.white,
    secondary: Tea.sand,
    onSecondary: Tea.brown,
    tertiary: Tea.yellow,
    onTertiary: Tea.ink,
    surface: Tea.cream,
    onSurface: Tea.ink,
    onSurfaceVariant: Tea.brownSoft,
    outline: Tea.muted,
    outlineVariant: Tea.line,
    error: Tea.red,
  );
  const shape = RoundedRectangleBorder(borderRadius: Tea.radius);
  final outline = OutlineInputBorder(
    borderRadius: Tea.radius,
    borderSide: const BorderSide(color: Tea.line),
  );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: colors,
    scaffoldBackgroundColor: Tea.cream,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: Tea.ink,
      displayColor: Tea.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Tea.brown,
      foregroundColor: Colors.white,
      toolbarHeight: 56,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: IconThemeData(color: Colors.white, size: 22),
      actionsIconTheme: IconThemeData(color: Colors.white, size: 22),
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: Tea.cream,
      indicatorColor: Tea.sand,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: 'Inter',
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Tea.ink,
        ),
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(size: 22, color: Tea.brown),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Tea.yellow,
        foregroundColor: Tea.ink,
        disabledBackgroundColor: Tea.sand,
        disabledForegroundColor: Tea.muted,
        minimumSize: const Size(48, 48),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Tea.brown,
        minimumSize: const Size(48, 46),
        side: const BorderSide(color: Tea.line),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Tea.brown,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Tea.muted, fontSize: 14),
      labelStyle: const TextStyle(color: Tea.brownSoft, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: Tea.brown, width: 1.4),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      iconColor: Tea.brown,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: Tea.ink,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12.5,
        color: Tea.brownSoft,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Tea.line,
      thickness: 1,
      space: 1,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: Tea.radius,
        side: BorderSide(color: Tea.line),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: Tea.sand,
      side: const BorderSide(color: Tea.line),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: Tea.brown,
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Tea.brownDeep,
      contentTextStyle: TextStyle(fontFamily: 'Inter', color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Tea.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: Tea.radiusLarge),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Tea.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
  );
}

class Wordmark extends StatelessWidget {
  const Wordmark({
    super.key,
    this.size = 40,
    this.subtitle = 'Point of Sale',
    this.start = false,
    this.light = false,
  });
  final double size;
  final String subtitle;
  final bool start;
  final bool light;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: start
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
    children: [
      Text(
        'Tea Time.',
        style: TextStyle(
          fontFamily: 'Cormorant Garamond',
          fontWeight: FontWeight.w700,
          fontSize: size,
          height: 1.02,
          color: light ? Colors.white : Tea.brown,
        ),
      ),
      if (subtitle.isNotEmpty)
        Text(
          subtitle,
          style: TextStyle(
            fontSize: size >= 30 ? 13 : 8.5,
            height: 1.2,
            letterSpacing: size >= 30 ? .2 : 1.1,
            fontWeight: size >= 30 ? FontWeight.w500 : FontWeight.w600,
            color: light ? Colors.white70 : Tea.brownSoft,
          ),
        ),
    ],
  );
}

class TeaScaffold extends StatelessWidget {
  const TeaScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.leading,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.automaticallyImplyLeading = true,
    this.resizeToAvoidBottomInset,
  });
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool automaticallyImplyLeading;
  final bool? resizeToAvoidBottomInset;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
    ),
    body: SafeArea(top: false, child: body),
    bottomNavigationBar: bottomNavigationBar,
    floatingActionButton: floatingActionButton,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
  );
}

class TeaCard extends StatelessWidget {
  const TeaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
    this.onTap,
    this.radius = Tea.radius,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final BorderRadius radius;
  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: borderColor ?? Tea.line),
    );
    final content = Padding(padding: padding, child: child);
    if (onTap == null) {
      return Material(
        color: color ?? Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }
    return Material(
      color: color ?? Colors.white,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.padding});
  final String title;
  final Widget? trailing;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? const EdgeInsets.fromLTRB(2, 20, 2, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Tea.ink,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

enum TeaTone { neutral, success, warning, danger, dark }

class TeaPill extends StatelessWidget {
  const TeaPill(this.label, {super.key, this.tone = TeaTone.neutral});
  final String label;
  final TeaTone tone;
  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      TeaTone.success => (const Color(0xffe4f1e7), Tea.green),
      TeaTone.warning => (const Color(0xfffbf0d5), Tea.amber),
      TeaTone.danger => (const Color(0xfffbe6e6), Tea.red),
      TeaTone.dark => (Tea.brown, Colors.white),
      TeaTone.neutral => (Tea.sand, Tea.brown),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

class TeaIcon extends StatelessWidget {
  const TeaIcon(this.icon, {super.key, this.size = 38, this.color = Tea.sand});
  final IconData icon;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, borderRadius: Tea.radius),
    child: Icon(icon, size: size * .5, color: Tea.brown),
  );
}

class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, this.size = 46});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Tea.sand,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(Icons.liquor, size: size * .52, color: Tea.brown),
  );
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: Tea.radius,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 48,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Tea.sand,
              borderRadius: Tea.radius,
            ),
            child: Icon(icon, color: Tea.brown, size: 23),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Tea.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class TeaMenuGroup extends StatelessWidget {
  const TeaMenuGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: Tea.radius,
      border: Border.fromBorderSide(BorderSide(color: Tea.line)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const Divider(),
        ],
      ],
    ),
  );
}

class TeaMenuRow extends StatelessWidget {
  const TeaMenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.badge,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? badge;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          TeaIcon(icon, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Tea.ink,
                        ),
                      ),
                    ),
                    if (badge != null) ...[const SizedBox(width: 8), badge!],
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 11.5, color: Tea.muted),
                  ),
              ],
            ),
          ),
          trailing ??
              const Icon(Icons.chevron_right, color: Tea.muted, size: 20),
        ],
      ),
    ),
  );
}

class TeaListFab extends StatelessWidget {
  const TeaListFab(this.label, this.onPressed, {super.key, this.tooltip});
  final String label;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    heroTag: null,
    backgroundColor: const Color(0xffe5a93b),
    foregroundColor: Tea.brownDeep,
    tooltip: tooltip ?? label,
    shape: const CircleBorder(),
    onPressed: onPressed,
    child: const Icon(Icons.add, size: 24),
  );
}

class TeaSearchFilterBar extends StatelessWidget {
  const TeaSearchFilterBar({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.onFilter,
    this.filterCount = 0,
    this.filterLabel = 'Filter',
  });
  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilter;
  final int filterCount;
  final String filterLabel;
  @override
  Widget build(BuildContext context) {
    final search = hint == null || hint!.isEmpty
        ? null
        : TeaSearchField(
            controller: controller,
            hint: hint!,
            onChanged: onChanged,
          );
    final filter = onFilter == null
        ? null
        : OutlinedButton.icon(
            onPressed: onFilter,
            icon: const Icon(Icons.filter_list, size: 17),
            label: Text(
              filterCount == 0 ? filterLabel : '$filterLabel ($filterCount)',
            ),
          );
    if (search == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: filter ?? const SizedBox.shrink(),
      );
    }
    if (filter == null) return search;
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: 8),
        filter,
      ],
    );
  }
}

class TeaEmpty extends StatelessWidget {
  const TeaEmpty({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.message,
    this.action,
    this.title,
  });
  final IconData icon;
  final String message;
  final Widget? action;
  final String? title;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: title == null ? 64 : 72,
            height: title == null ? 64 : 72,
            decoration: const BoxDecoration(
              color: Tea.sand,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Tea.brown, size: title == null ? 28 : 34),
          ),
          const SizedBox(height: 14),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Tea.ink,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: Tea.brownSoft),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    ),
  );
}

class TeaRefreshEmpty extends StatelessWidget {
  const TeaRefreshEmpty({
    super.key,
    required this.onRefresh,
    this.icon = Icons.inbox_outlined,
    required this.message,
    this.action,
    this.title,
  });
  final Future<void> Function() onRefresh;
  final IconData icon;
  final String message;
  final Widget? action;
  final String? title;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: Tea.brown,
    onRefresh: onRefresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: TeaEmpty(
            icon: icon,
            title: title,
            message: message,
            action: action,
          ),
        ),
      ],
    ),
  );
}

class TeaLoading extends StatelessWidget {
  const TeaLoading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox(
      width: 26,
      height: 26,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: Tea.brown),
    ),
  );
}

class TeaErrorView extends StatelessWidget {
  const TeaErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => TeaEmpty(
    icon: Icons.wifi_off_rounded,
    message: message,
    action: onRetry == null
        ? null
        : OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
  );
}

class TeaPeriodButton extends StatelessWidget {
  const TeaPeriodButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Tea.sand,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Tea.brown,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, size: 16, color: Tea.brown),
          ],
        ),
      ),
    ),
  );
}

class TeaSearchField extends StatelessWidget {
  const TeaSearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.controller,
  });
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search, size: 20, color: Tea.muted),
      isDense: true,
    ),
  );
}

class ValueLine extends StatelessWidget {
  const ValueLine(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.color,
  });
  final String label, value;
  final bool strong;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              color: strong ? Tea.ink : Tea.brownSoft,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 4,
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color ?? Tea.ink,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class TeaPanel extends StatelessWidget {
  const TeaPanel({
    super.key,
    required this.child,
    this.dark = false,
    this.padding = 16,
  });
  final Widget child;
  final bool dark;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: dark ? Tea.brown : Colors.white,
      borderRadius: Tea.radius,
      border: Border.all(color: dark ? Tea.brown : Tea.line),
    ),
    child: DefaultTextStyle.merge(
      style: TextStyle(color: dark ? Colors.white : Tea.ink),
      child: child,
    ),
  );
}

/// A destination that supplies its own route header.
abstract interface class TeaRoutePage {}

Future<T?> openTeaBuilder<T>(
  BuildContext context,
  String title,
  WidgetBuilder builder,
) {
  final child = builder(context);
  if (child is Scaffold || child is TeaRoutePage || child is TeaScaffold) {
    return Navigator.of(context)
        .push<T>(MaterialPageRoute(builder: (_) => child));
  }
  return Navigator.of(context).push<T>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(top: false, child: child),
      ),
    ),
  );
}

Future<T?> openTeaPage<T>(BuildContext context, String title, Widget body) =>
    Navigator.of(context).push<T>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(top: false, child: body),
        ),
      ),
    );
