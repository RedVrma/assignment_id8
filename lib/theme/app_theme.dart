import 'package:flutter/material.dart';

abstract final class AppColors {
  static const surface = Colors.white;
  static const primary = Color(0xff00685c);
  static const ink = Color(0xff152f36);
  static const background = Color(0xfff6f7f3);
  static const onlineFill = Color(0xffdef1e8);
  static const offlineFill = Color(0xffffebcf);
  static const warning = Color(0xff864400);
  static const muted = Color(0xff536962);
  static const illustration = Color(0xffdeeee6);
  static const pending = Color(0xff965400);
  static const iconFill = Color(0xffe6f2ec);
  static const border = Color(0xffe1e6e1);
  static const divider = Color(0xffe8ede9);
  static const selected = Color(0xffc7f1df);
  static const outline = Color(0xffdae1dd);
}

ThemeData appTheme() => ThemeData(
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onSurface: AppColors.ink,
    surface: AppColors.background,
  ),
  textTheme: ThemeData.light().textTheme.apply(
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      textStyle: const TextStyle(
        fontFamily: "Roboto",
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
  ),
);
