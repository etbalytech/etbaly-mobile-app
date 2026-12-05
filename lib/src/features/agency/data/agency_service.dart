import 'package:flutter/material.dart';

enum AgencyService {
  design(Icons.palette_outlined, Color(0xffa687eb), ['hierarchy', 'space']),
  writing(Icons.edit_note_rounded, Color(0xffd6a350), ['voice', 'headline']),
  video(Icons.movie_creation_outlined, Color(0xff68b6ab),
      ['cutaway', 'roomTone']),
  web(Icons.devices_rounded, Color(0xff819bdc), ['wireframe', 'breakpoint']);

  const AgencyService(this.icon, this.accent, this.terms);
  final IconData icon;
  final Color accent;
  final List<String> terms;
}
