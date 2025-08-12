import 'package:flutter/material.dart';
import 'package:laptrinhdidong/core/theme/dark_theme.dart';
import 'package:laptrinhdidong/core/theme/light_theme.dart';
/*
  surface: Cho nền
  onSurface : Cho text chính
  onSurfaceVariant: cho text phụ
  onPrimary: text trong Button,
  outline: Viền text mờ,
  error: Text báo lỗi

  Mục đích	Màu
  Title   	    onSurface
  Body	        onSurface
  Subtitle	    onSurfaceVariant
  Description	  onSurfaceVariant
  Hint	        onSurfaceVariant
  Disabled	    outline
  Error	        error
 */
class AppTheme {
  static ThemeData dark = darkTheme;
  static ThemeData light = lightTheme;
}