import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Home/state/state.dart';
import 'package:laptrinhdidong/model/category/category_model.dart';

class Categories extends ConsumerStatefulWidget {
  final List<CategoryModel> categories;
  final String curCateId;
  final bool isDark;
  final ColorScheme colors;

  const Categories({
    super.key,
    required this.isDark,
    required this.categories,
    required this.colors,
    required this.curCateId,
  });

  @override
  ConsumerState<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends ConsumerState<Categories> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.categories.length,
        itemBuilder: (context, idx) {
          final category = widget.categories[idx];
          final isSelected = category.id == widget.curCateId;
          return GestureDetector(
            onTap: () {
              if (widget.curCateId == category.id) return;
              ref.read(SelectedCategoryId.notifier).state = category.id;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              margin: EdgeInsets.only(left: idx == 0 ? 0 : 8),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected
                    ? null
                    : widget.isDark
                        ? const Color(0xFF161B22)
                        : const Color(0xFFF6F8FA),
                border: isSelected
                    ? null
                    : Border.all(
                        color: widget.isDark
                            ? const Color(0xFF30363D)
                            : const Color(0xFFD0D7DE),
                      ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFF6BCB).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  widget.categories[idx].name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : widget.isDark
                            ? const Color(0xFF8B949E)
                            : const Color(0xFF656D76),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
