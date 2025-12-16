import 'package:flutter/material.dart';

/// Utilitários de responsividade para o app
class Responsive {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;
  static late bool isMobile;
  static late bool isTablet;
  static late bool isDesktop;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;

    safeAreaHorizontal = _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    safeAreaVertical = _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;

    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;

    // Breakpoints
    isMobile = screenWidth < 600;
    isTablet = screenWidth >= 600 && screenWidth < 1024;
    isDesktop = screenWidth >= 1024;
  }

  /// Retorna valor baseado no tipo de dispositivo
  static T value<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  /// Escala horizontal (% da largura da tela)
  static double wp(double percentage) => blockSizeHorizontal * percentage;

  /// Escala vertical (% da altura da tela)
  static double hp(double percentage) => blockSizeVertical * percentage;

  /// Escala de fonte responsiva
  static double sp(double size) {
    final scaleFactor = isMobile ? 1.0 : (isTablet ? 1.1 : 1.2);
    return size * scaleFactor;
  }

  /// Padding responsivo
  static EdgeInsets paddingH(double value) {
    return EdgeInsets.symmetric(horizontal: wp(value));
  }

  static EdgeInsets paddingV(double value) {
    return EdgeInsets.symmetric(vertical: hp(value));
  }

  static EdgeInsets paddingAll(double value) {
    return EdgeInsets.all(wp(value));
  }

  /// Largura máxima para conteúdo (útil para desktop)
  static double get maxContentWidth => value(
    mobile: screenWidth,
    tablet: 600,
    desktop: 500,
  );
}

/// Widget wrapper responsivo
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, bool isMobile, bool isTablet, bool isDesktop) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    return builder(
      context,
      Responsive.isMobile,
      Responsive.isTablet,
      Responsive.isDesktop,
    );
  }
}

/// Wrapper para conteúdo centralizado com largura máxima
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double? maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? Responsive.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}



