import 'package:flutter/material.dart';

/// A syllabus section that groups questions of a common subject.
class Section {
  const Section({
    required this.id,
    required this.title,
    required this.blurb,
    required this.icon,
    required this.accent,
  });

  final String id;
  final String title;
  final String blurb;
  final IconData icon;
  final Color accent;
}
