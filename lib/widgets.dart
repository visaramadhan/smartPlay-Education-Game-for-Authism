import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_icons.dart';
import 'core/constants/app_palette.dart';
import 'services.dart';

class BackToMenuButton extends StatelessWidget {
  const BackToMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(0, 8, 0, 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ElevatedButton.icon(
          onPressed: () async {
            await context.read<AudioService>().playClick();
            if (!context.mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/menu',
              (route) => false,
            );
          },
          icon: const Icon(AppIcons.home, size: 32),
          label: const Text(
            'Kembali ke Menu Utama',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppPalette.brandBrown,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 2,
            shadowColor: Colors.black12,
          ),
        ),
      ),
    );
  }
}

class FlashCard extends StatefulWidget {
  final String name;
  final String imagePath;
  final String audioPath;
  final String? description;

  const FlashCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.audioPath,
    this.description,
  });

  @override
  State<FlashCard> createState() => _FlashCardState();
}

class _FlashCardState extends State<FlashCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  Future<void> _onTap() async {
    final audio = context.read<AudioService>();
    await _ctrl.forward();
    await _ctrl.reverse();
    await audio.playClick();
    await audio.play(widget.audioPath);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  widget.imagePath,
                  height: 120,
                  width: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.image_not_supported,
                    size: 120,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.charcoalBlack,
                ),
                textAlign: TextAlign.center,
              ),
              if (widget.description != null) ...[
                const SizedBox(height: 6),
                Text(
                  widget.description!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppPalette.darkTaupe,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              const Icon(
                AppIcons.speaker,
                color: AppPalette.brandBrown,
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  final int stars;

  const StarRating({super.key, required this.stars});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        return Icon(
          i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < stars ? AppPalette.terracotta : Colors.grey,
          size: 48,
        );
      }),
    );
  }
}

int getStarsFromScore(int total) {
  if (total == 30) return 5;
  if (total >= 26) return 4;
  if (total >= 21) return 3;
  if (total >= 11) return 2;
  return 1;
}

class SectionTitle extends StatelessWidget {
  final String title;
  final Color color;

  const SectionTitle({
    super.key,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(38),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? assetIconPath;
  final Color color;
  final VoidCallback onTap;
  final double iconSize;
  final double height;

  const MenuCard({
    super.key,
    required this.label,
    this.icon,
    this.assetIconPath,
    required this.color,
    required this.onTap,
    this.iconSize = 80,
    this.height = 160,
  }) : assert(icon != null || assetIconPath != null);

  @override
  Widget build(BuildContext context) {
    final visualIconSize = iconSize.clamp(40.0, 64.0);
    final labelStyle = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.1,
    );
    final iconWidget = assetIconPath != null
        ? Image.asset(
            assetIconPath!,
            width: visualIconSize,
            height: visualIconSize,
            fit: BoxFit.contain,
          )
        : Icon(icon, size: visualIconSize, color: color);

    return InkWell(
      onTap: () async {
        await context.read<AudioService>().playClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: BoxConstraints(minHeight: height < 132 ? 132 : height),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(89), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: color.withAlpha(28),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(child: iconWidget),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: labelStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
