import 'package:fils_link/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(text, style: AppStyles.section),
    );
  }
}

/// 左上图标 + 标题，下方数字和单位。高度随内容变化，不按屏宽写死正方形。
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    this.icon,
    this.svgAsset,
    required this.title,
    required this.value,
    this.unit,
  }) : assert(icon != null || svgAsset != null);

  final IconData? icon;
  final String? svgAsset;
  final String title;
  final Widget value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Badge(icon: icon, svgAsset: svgAsset),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: SizedBox(
                  height: 40,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: DefaultTextStyle(
                      style: AppStyles.metric,
                      maxLines: 1,
                      child: value,
                    ),
                  ),
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(unit!, style: AppStyles.unit),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({this.icon, this.svgAsset});

  final IconData? icon;
  final String? svgAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.iconBadge,
        borderRadius: BorderRadius.circular(18),
      ),
      child: svgAsset != null
          ? SvgPicture.asset(
              svgAsset!,
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(
                AppColors.primary,
                BlendMode.srcIn,
              ),
            )
          : Icon(icon, size: 18, color: AppColors.primary),
    );
  }
}

/// 涨跌箭头。已有的 svg 继续用；向上时旋转 180 度，和原来的图标方向一致。
class TrendMark extends StatelessWidget {
  const TrendMark({
    super.key,
    required this.up,
    this.asset = 'assets/icons/home_5.svg',
    this.size = 22,
  });

  final bool up;
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(
        up ? AppColors.positive : AppColors.negative,
        BlendMode.srcIn,
      ),
    );
    if (!up) return icon;
    return Transform.rotate(angle: 3.14159, child: icon);
  }
}
