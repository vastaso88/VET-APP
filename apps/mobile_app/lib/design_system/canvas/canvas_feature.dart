import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_text_styles.dart';
import 'canvas_artwork.dart';

/// Atlas feature or compact tile; grows with translations and text scaling.
class CanvasFeature extends StatelessWidget {
  const CanvasFeature({super.key, required this.title, required this.subtitle,
    required this.onTap, required this.art, this.compact=false, this.warm=false});
  final String title, subtitle;
  final VoidCallback onTap;
  final CanvasArt art;
  final bool compact, warm;

  @override
  Widget build(BuildContext context) {
    final text=Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children:[
      Text(title,style:AppTextStyles.title.copyWith(fontSize:compact?18:23), textScaler:MediaQuery.textScalerOf(context).clamp(maxScaleFactor:1.5)),
      const SizedBox(height:4),
      Text(subtitle,style:AppTextStyles.bodySmall),
    ]);
    final illustration=CanvasArtwork(art,size:compact?54:76);
    return Material(
      color:warm?AppColors.backgroundDeep:AppColors.secondarySoft,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(compact?20:24),
        side:BorderSide(color:AppColors.borderStrong)),
      clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:onTap, child:Padding(padding:const EdgeInsets.all(16),
        child:LayoutBuilder(builder: (context, constraints) {
          final stacked = compact || constraints.maxWidth < 270 || MediaQuery.textScalerOf(context).scale(16) > 20;
          return stacked?Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween, children:[illustration,Icon(Icons.arrow_outward_rounded,size:20,color:AppColors.primary)]),
          const SizedBox(height:8),text,
        ]):Row(children:[
          Expanded(child:text),const SizedBox(width:8),illustration,
          Icon(Icons.chevron_right_rounded,color:AppColors.primary),
        ]);}),
      )),
    );
  }
}
