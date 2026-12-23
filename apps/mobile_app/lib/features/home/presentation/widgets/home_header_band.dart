import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/quokka_logo.dart';

/// The atlas has a neutral daily masthead, not the former petrol hero.
class HomeHeaderBand extends StatelessWidget {
  const HomeHeaderBand({super.key, required this.date, required this.greeting,
    required this.name, this.todayLine, this.compact = false, this.trailing,
    this.title});

  static Color get ground => AppColors.background;
  static const overlap = 0.0;
  static const mascotSize = 48.0;

  final String date, greeting, name;
  final String? title, todayLine;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final line = todayLine;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        key: const ValueKey('home-header'),
        width: double.infinity,
        decoration: BoxDecoration(color: ground),
        padding: EdgeInsets.fromLTRB(20, compact ? 8 : 12, 20, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[
                  Text(title ?? greeting, style: AppTextStyles.display.copyWith(fontSize: 33)),
                  const SizedBox(height: 4),
                  Text(date, key: const ValueKey('home-header-date'), style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                ])),
                if (trailing != null) trailing! else const QuokkaHeadRound(size: mascotSize),
              ]),
              const SizedBox(height: AppSpacing.sm),
              Row(children:[
                Text(greeting, style: AppTextStyles.bodySmall),
                const SizedBox(width: 4),
                Expanded(child: Text(name,maxLines:1,overflow:TextOverflow.ellipsis,style:AppTextStyles.bodySmall.copyWith(fontWeight:FontWeight.w700))),
              ]),
              if (line != null) Padding(padding: const EdgeInsets.only(top: 4),
                child: Text(line, key: const ValueKey('home-header-today'), style: AppTextStyles.bodySmall)),
            ]),
          ),
        ),
      ),
    );
  }
}
