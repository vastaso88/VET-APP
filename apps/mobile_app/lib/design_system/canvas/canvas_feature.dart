import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_text_styles.dart';
import 'canvas_artwork.dart';

/// Native equivalent of the original atlas .feature and .tile.
class CanvasFeature extends StatelessWidget {
  const CanvasFeature({super.key, required this.title, required this.subtitle,
    required this.onTap, required this.art, this.compact=false, this.warm=false,
    this.actionLabel});
  final String title, subtitle;
  final VoidCallback onTap;
  final CanvasArt art;
  final bool compact, warm;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.isDark ? AppColors.text : AppColors.brandDeep;
    final text=Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children:[
      Text(title,style:AppTextStyles.body.copyWith(fontSize:compact?17:18,
        color:ink,fontWeight:FontWeight.w700,height:1.26),
        textScaler:MediaQuery.textScalerOf(context).clamp(maxScaleFactor:1.5)),
      const SizedBox(height:4),
      Text(subtitle,style:AppTextStyles.bodySmall),
      if (actionLabel != null) ...[
        const SizedBox(height:10),
        Row(children:[
          Flexible(child:Text(actionLabel!,style:AppTextStyles.bodySmall.copyWith(color:AppColors.primary,fontWeight:FontWeight.w700))),
          const SizedBox(width:6),
          Icon(Icons.arrow_forward_rounded,color:AppColors.primary,size:17),
        ]),
      ],
    ]);
    final illustration=CanvasArtwork(art,size:compact?48:85);
    return Material(
      color:warm?AppColors.background:AppColors.secondarySoft,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(compact?20:24)),
      clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:onTap, child:Padding(padding:EdgeInsets.all(compact?15:16),
        child:(compact || MediaQuery.sizeOf(context).width < 300 || MediaQuery.textScalerOf(context).scale(16) > 20)?ConstrainedBox(
            constraints:const BoxConstraints(minHeight: 100),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
              Row(mainAxisAlignment:MainAxisAlignment.spaceBetween, children:[illustration,Icon(Icons.arrow_outward_rounded,size:17,color:AppColors.primary)]),
              const SizedBox(height:6),text,
            ]),
          ):Row(children:[
            Expanded(child:text),const SizedBox(width:8),illustration,
          ]),
      )),
    );
  }
}
