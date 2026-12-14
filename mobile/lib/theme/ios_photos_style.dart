import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:immich_mobile/generated/translations.g.dart';

/// Colours, sizes and building blocks for the iOS Photos style look.
///
/// The values follow the public iOS Human Interface Guidelines system colours.
/// No Apple artwork or icons are used.
abstract final class IosPhotosStyle {
  const IosPhotosStyle._();

  // System accent (iOS "systemBlue").
  static const Color accentLight = Color(0xFF007AFF);
  static const Color accentDark = Color(0xFF0A84FF);

  // Backgrounds.
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color groupedBackgroundLight = Color(0xFFF2F2F7);
  static const Color groupedBackgroundDark = Color(0xFF000000);
  static const Color cellLight = Color(0xFFFFFFFF);
  static const Color cellDark = Color(0xFF1C1C1E);
  static const Color fillLight = Color(0xFFE5E5EA);
  static const Color fillDark = Color(0xFF2C2C2E);

  // Labels.
  static const Color labelLight = Color(0xFF000000);
  static const Color labelDark = Color(0xFFFFFFFF);
  static const Color secondaryLabelLight = Color(0x993C3C43);
  static const Color secondaryLabelDark = Color(0x99EBEBF5);
  static const Color separatorLight = Color(0x4A3C3C43);
  static const Color separatorDark = Color(0xA6545458);

  static const Color destructiveLight = Color(0xFFFF3B30);
  static const Color destructiveDark = Color(0xFFFF453A);

  /// Gap between photo thumbnails in the grid.
  static const double gridSpacing = 1.5;

  /// Height of the floating tab bar, without the home indicator inset.
  static const double tabBarHeight = 62.0;

  static const Duration springDuration = Duration(milliseconds: 380);
  static const Curve springCurve = Curves.easeOutBack;
  static const Curve smoothCurve = Curves.easeOutCubic;

  static ColorScheme lightScheme(ColorScheme base) => base.copyWith(
    brightness: Brightness.light,
    primary: accentLight,
    onPrimary: Colors.white,
    secondary: accentLight,
    error: destructiveLight,
    surface: backgroundLight,
    onSurface: labelLight,
    onSurfaceVariant: secondaryLabelLight,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: backgroundLight,
    surfaceContainerLow: groupedBackgroundLight,
    surfaceContainer: groupedBackgroundLight,
    surfaceContainerHigh: fillLight,
    surfaceContainerHighest: fillLight,
    surfaceDim: groupedBackgroundLight,
    surfaceBright: backgroundLight,
    outline: separatorLight,
    outlineVariant: separatorLight,
    inverseSurface: cellDark,
    onInverseSurface: labelDark,
  );

  static ColorScheme darkScheme(ColorScheme base) => base.copyWith(
    brightness: Brightness.dark,
    primary: accentDark,
    onPrimary: Colors.white,
    secondary: accentDark,
    error: destructiveDark,
    surface: backgroundDark,
    onSurface: labelDark,
    onSurfaceVariant: secondaryLabelDark,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: backgroundDark,
    surfaceContainerLow: cellDark,
    surfaceContainer: cellDark,
    surfaceContainerHigh: fillDark,
    surfaceContainerHighest: fillDark,
    surfaceDim: backgroundDark,
    surfaceBright: fillDark,
    outline: separatorDark,
    outlineVariant: separatorDark,
    inverseSurface: cellLight,
    onInverseSurface: labelLight,
  );
}

/// A translucent, blurred "glass" surface used for the floating tab bar,
/// the round toolbar buttons and the photo viewer controls.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;

  /// Forces the dark glass tint, for example over a photo.
  final bool forceDark;

  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(100)),
    this.padding,
    this.blur = 24,
    this.forceDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = forceDark || Theme.of(context).brightness == Brightness.dark;
    final tint = isDark ? const Color(0xFF1C1C1E).withValues(alpha: 0.62) : Colors.white.withValues(alpha: 0.68);
    final edge = isDark ? Colors.white.withValues(alpha: 0.14) : Colors.black.withValues(alpha: 0.06);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tint,
              borderRadius: borderRadius,
              border: Border.all(color: edge, width: 0.6),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: isDark ? 0.08 : 0.35),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ),
        ),
      ),
    );
  }
}

/// A round glass button, like the buttons that float over the iOS Photos grid.
class GlassCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final double size;
  final bool forceDark;
  final String? tooltip;

  const GlassCircleButton({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.size = 40,
    this.forceDark = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = PressScale(
      onTap: onPressed,
      onLongPress: onLongPress,
      child: GlassSurface(
        forceDark: forceDark,
        child: SizedBox.square(
          dimension: size,
          child: IconTheme.merge(
            data: IconThemeData(size: size * 0.5, color: forceDark ? Colors.white : null),
            child: Center(child: child),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Semantics(button: true, label: tooltip, child: button);
  }
}

/// A rounded glass pill holding text, such as "Select".
class GlassPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool forceDark;

  const GlassPillButton({super.key, required this.label, this.onPressed, this.forceDark = false});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onPressed,
      child: GlassSurface(
        forceDark: forceDark,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: forceDark ? Colors.white : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Shrinks its child slightly while pressed, then springs back, instead of the
/// Material ink ripple.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  const PressScale({super.key, required this.child, this.onTap, this.onLongPress, this.pressedScale = 0.92});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: _pressed ? const Duration(milliseconds: 90) : IosPhotosStyle.springDuration,
        curve: _pressed ? Curves.easeOut : IosPhotosStyle.springCurve,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.4,
          duration: const Duration(milliseconds: 150),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Swaps the Material surfaces for iOS system colours. The default Immich
/// colour becomes the iOS system blue; any other accent the user picked in
/// settings is kept.
({ColorScheme light, ColorScheme dark}) iosPhotosSchemes({
  required ColorScheme light,
  required ColorScheme dark,
  required bool useSystemBlue,
}) {
  final iosLight = IosPhotosStyle.lightScheme(light);
  final iosDark = IosPhotosStyle.darkScheme(dark);
  if (useSystemBlue) {
    return (light: iosLight, dark: iosDark);
  }
  return (
    light: iosLight.copyWith(primary: light.primary, onPrimary: light.onPrimary, secondary: light.secondary),
    dark: iosDark.copyWith(primary: dark.primary, onPrimary: dark.onPrimary, secondary: dark.secondary),
  );
}

/// The iOS Photos name for the collections tab. Falls back to Immich's
/// "Library" label in other languages, where no translation exists yet.
String iosCollectionsLabel(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en' ? 'Collections' : context.t.library$;
