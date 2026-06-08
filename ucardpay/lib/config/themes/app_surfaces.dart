import 'package:flutter/material.dart';

@immutable
class AppSurfaces extends ThemeExtension<AppSurfaces> {
  final Color container;
  final Color card;
  final Color elevated;
  final Color border;

  const AppSurfaces({
    required this.container,
    required this.card,
    required this.elevated,
    required this.border,
  });

  @override
  AppSurfaces copyWith({
    Color? container,
    Color? card,
    Color? elevated,
    Color? border,
  }) {
    return AppSurfaces(
      container: container ?? this.container,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
    );
  }

  @override
  AppSurfaces lerp(ThemeExtension<AppSurfaces>? other, double t) {
    if (other is! AppSurfaces) return this;
    return AppSurfaces(
      container: Color.lerp(container, other.container, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}
