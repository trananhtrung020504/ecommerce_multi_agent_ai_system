import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class SearchContent extends StatelessWidget {
  final GlobalKey formKey;
  final ColorScheme colors;
  final bool isDark;
  final BuildContext context;
  const SearchContent({
    super.key,
    required this.formKey,
    required this.colors,
    required this.isDark,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Form(
          key: formKey,
          child: TextFormField(
            readOnly: true,
            onTap: () {
              context.pushNamed(GoRouteNames.mainSearch);
            },
            style: TextStyle(fontSize: 14, color: colors.onSurface),
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.onSurfaceVariant,
                size: 22,
              ),
              hintText: 'Tìm kiếm gấu bông, mèo...',
              hintStyle: TextStyle(
                color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                fontSize: 14,
              ),
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF161B22)
                  : Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xFF30363D)
                      : const Color(0xFFE8ECF0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFFF6BCB),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
