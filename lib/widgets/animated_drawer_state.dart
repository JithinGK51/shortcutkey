import 'package:flutter/material.dart';

class AnimatedDrawerState {
  final VoidCallback toggle;
  final VoidCallback close;
  final VoidCallback open;

  AnimatedDrawerState({
    required this.toggle,
    required this.close,
    required this.open,
  });
}

