import 'package:flutter/material.dart';

enum ScreenType { mobile, tablet, desktop }

class ResponsiveParams {
  final ScreenType screenType;
  final double width;
  final double height;
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;

  ResponsiveParams({required this.width, required this.height})
    : screenType = _getScreenType(width),
      isMobile = width < 600,
      isTablet = width >= 600 && width < 1200,
      isDesktop = width >= 1200;

  static ScreenType _getScreenType(double width) {
    if (width < 600) return ScreenType.mobile;
    if (width < 1200) return ScreenType.tablet;
    return ScreenType.desktop;
  }
}

class ResponsivePage extends StatelessWidget {
  final Widget Function(BuildContext context, ResponsiveParams params) builder;
  final EdgeInsetsGeometry? padding;

  const ResponsivePage({super.key, required this.builder, this.padding});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final params = ResponsiveParams(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
        );

        return Padding(
          padding: padding ?? EdgeInsets.all(params.isMobile ? 16.0 : 24.0),
          child: builder(context, params),
        );
      },
    );
  }
}
