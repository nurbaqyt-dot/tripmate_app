import 'package:flutter/material.dart';

IconData weatherIcon(int code) => switch (code) {
  0 || 1 => Icons.wb_sunny_rounded,
  2 => Icons.wb_cloudy_rounded,
  3 => Icons.cloud_rounded,
  45 || 48 => Icons.foggy,
  51 ||
  53 ||
  55 ||
  56 ||
  57 ||
  61 ||
  63 ||
  65 ||
  66 ||
  67 ||
  80 ||
  81 ||
  82 => Icons.grain_rounded,
  71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit_rounded,
  95 || 96 || 99 => Icons.thunderstorm_rounded,
  _ => Icons.cloud_queue_rounded,
};
