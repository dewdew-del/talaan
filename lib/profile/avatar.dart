import 'package:flutter/material.dart';

/// A person's photo, or their initials on a pale tint picked from their name (spec §10).
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.url, required this.name, this.size = 40});

  final String? url;
  final String name;
  final double size;

  // Pale tint + ink pairs from the mockups.
  static const _tints = [
    (Color(0xFFFCE4EC), Color(0xFF8E1D46)),
    (Color(0xFFFDE7D7), Color(0xFF8A3B12)),
    (Color(0xFFDDF3E4), Color(0xFF1E6B3E)),
    (Color(0xFFE6EEF9), Color(0xFF234E86)),
    (Color(0xFFEDE3F3), Color(0xFF5B2C75)),
    (Color(0xFFF3EAD3), Color(0xFF6B5212)),
  ];

  static String initials(String name) {
    final parts = name.split(RegExp(r'[\s@.]+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : '')).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // Own hash (sum of code units): String.hashCode isn't promised to be stable.
    final (bg, fg) = _tints[name.codeUnits.fold(0, (a, b) => a + b) % _tints.length];
    final fallback = Container(
      width: size,
      height: size,
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initials(name),
        style: TextStyle(color: fg, fontSize: size * 0.35, fontWeight: FontWeight.w600),
      ),
    );
    return Semantics(
      label: name,
      image: true,
      child: ClipOval(
        child: url == null
            ? fallback
            : Image.network(
                url!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
