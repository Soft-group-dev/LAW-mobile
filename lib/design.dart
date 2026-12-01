import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const navy = Color(0xFF050F2A);
const mobileCanvas = Color(0xFFF8FBF8);
const deepBlue = Color(0xFF071B45);
const ink = Color(0xFF0B1939);
const muted = Color(0xFF526383);
const blue = Color(0xFF045DD0);
const light = Color(0xFFF0F3FF);
const gold = Color(0xFFF5D292);

const goldGradient = LinearGradient(
  colors: [Color(0xFFFFE4B0), Color(0xFFEDC785), Color(0xFFC6904B)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const darkSystemBars = SystemUiOverlayStyle(
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: navy,
  systemNavigationBarIconBrightness: Brightness.light,
);

const lightSystemBars = SystemUiOverlayStyle(
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: light,
  systemNavigationBarIconBrightness: Brightness.dark,
);

String art(String name) => 'assets/design/$name.webp';

class CanvasBackground extends StatelessWidget {
  const CanvasBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.2, 0.12),
          radius: 1.1,
          colors: [Color(0xFF10356D), deepBlue, navy],
          stops: [0, 0.48, 1],
        ),
      ),
      child: child,
    );
  }
}

class DarkPage extends StatelessWidget {
  const DarkPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: CanvasBackground(
        child: SafeArea(top: false, child: SizedBox.expand(child: child)),
      ),
    );
  }
}

class LightPage extends StatelessWidget {
  const LightPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: light,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: light,
        foregroundColor: ink,
        titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle
            ?.copyWith(color: ink),
        systemOverlayStyle: lightSystemBars,
        actions: actions,
      ),
      body: SafeArea(top: false, child: SizedBox.expand(child: child)),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.65,
        height: 1.12,
      ),
    );
  }
}

class SilverCard extends StatelessWidget {
  const SilverCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 20,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final border = BorderRadius.circular(radius);
    return Material(
      color: Colors.transparent,
      borderRadius: border,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: border,
          border: Border.all(color: const Color(0xFFC3D2FB)),
          gradient: const LinearGradient(
            colors: [Color(0xFFFCFDFF), Color(0xFFDCE6FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SilverCard(
      radius: compact ? 17 : 23,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF1688FF), Color(0xFF00358C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Icon(icon, size: compact ? 37 : 48, color: Colors.white),
          ),
          SizedBox(height: compact ? 7 : 9),
          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: compact ? 13 : 16,
                fontWeight: FontWeight.w800,
                height: 1.04,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(gradient: goldGradient),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: navy, size: 21),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.hint,
    this.onChanged,
    this.onTap,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      onTap: onTap,
      autofocus: autofocus,
      readOnly: onTap != null && onChanged == null,
      style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded, color: ink),
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF2F5FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
      ),
    );
  }
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(
    this.message, {
    super.key,
    this.icon = Icons.inbox_outlined,
    this.onDark = false,
  });
  final String message;
  final IconData icon;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? const Color(0xFFCEDDFF) : muted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 38, color: color),
          const SizedBox(height: 9),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<T?> openScreen<T>(BuildContext context, Widget screen) {
  return Navigator.of(context)
      .push<T>(MaterialPageRoute(builder: (_) => screen));
}

Future<void> openLink(BuildContext context, Uri url) async {
  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } on Exception {
    // The user can retry after enabling a browser.
  }
  if (context.mounted) showMessage(context, 'Havolani ochib bo‘lmadi.');
}
