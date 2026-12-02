import 'package:flutter/material.dart';

const _seed = Color(0xFF0F766E);

ThemeData buildTheme(Brightness brightness) => ThemeData(
      colorSchemeSeed: _seed,
      brightness: brightness,
      useMaterial3: true,
    );
