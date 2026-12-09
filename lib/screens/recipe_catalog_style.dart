import 'package:flutter/material.dart';

class RecipeColors {
  RecipeColors._();

  static const background = Color(0xFFF4F3EA);
  static const olive = Color(0xFF313E1A);
  static const textDark = Color(0xFF232E10);
  static const textMuted = Color(0xFF6B7280);
  static const accent = Color(0xFF7D9A3C);
  static const yellow = Color(0xFFFCE762);
  static const yellowBorder = Color(0xFFEAB308);
  static const tagBackground = Color(0xFFFEF08A);
  static const tagText = Color(0xFF713F12);
  static const border = Color(0xFFE5E7EB);
  static const cardBorder = Color(0xFFF0F0F0);
}

class RecipeText {
  RecipeText._();

  static const heading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: RecipeColors.textDark,
  );

  static const cardTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: RecipeColors.textDark,
  );

  static const section = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: RecipeColors.textDark,
  );

  static const body = TextStyle(
    fontSize: 14,
    height: 1.5,
    color: RecipeColors.textDark,
  );

  static const muted = TextStyle(fontSize: 13, color: RecipeColors.textMuted);
}

AppBar recipeAppBar({required Widget title, List<Widget>? actions}) {
  return AppBar(
    title: title,
    titleSpacing: 0,
    toolbarHeight: 68,
    backgroundColor: RecipeColors.olive,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    actions: actions,
  );
}

class RecipeBrandTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const RecipeBrandTitle({
    super.key,
    required this.title,
    this.subtitle = 'KOSEHAT • DAPUR KOS PINTAR',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: RecipeColors.yellow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.eco_outlined,
            size: 22,
            color: RecipeColors.olive,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFFD2DCB6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RecipeCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const RecipeCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Material(
          color: RecipeColors.yellow,
          shape: const CircleBorder(),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(icon, color: RecipeColors.olive, size: 20),
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}

class RecipeSegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const RecipeSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: RecipeColors.border),
      ),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(
              child: Material(
                color: index == selectedIndex
                    ? RecipeColors.olive
                    : Colors.transparent,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => onSelect(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Center(
                      child: Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: index == selectedIndex
                              ? Colors.white
                              : RecipeColors.textDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class RecipePanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const RecipePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RecipeColors.cardBorder),
      ),
      child: child,
    );
  }
}

class RecipeTagPill extends StatelessWidget {
  final String label;

  const RecipeTagPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: RecipeColors.tagBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: RecipeColors.tagText,
        ),
      ),
    );
  }
}

class RecipeMetaLine extends StatelessWidget {
  final List<String> parts;
  final Color color;

  const RecipeMetaLine({
    super.key,
    required this.parts,
    this.color = RecipeColors.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.schedule, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            parts.where((part) => part.isNotEmpty).join(' • '),
            style: TextStyle(fontSize: 12, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class RecipeMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const RecipeMessage({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: RecipeText.muted),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: RecipeColors.olive),
              child: const Text('Coba lagi'),
            ),
        ],
      ),
    );
  }
}
