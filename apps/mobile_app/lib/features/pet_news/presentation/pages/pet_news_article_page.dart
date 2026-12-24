import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../domain/pet_news_item.dart';

/// Reads the feed's existing licensed summary. Never fetches or reproduces
/// the publisher's article; the original remains at its source.
class PetNewsArticlePage extends StatelessWidget {
  const PetNewsArticlePage({super.key,required this.item});
  final PetNewsItem item;
  @override
  Widget build(BuildContext context) {
    final t=context.l10n;
    final uri=Uri.tryParse(item.sourceUrl);
    final valid=uri!=null && (uri.scheme=='https'||uri.scheme=='http') && uri.host.isNotEmpty;
    return Scaffold(
      backgroundColor:AppColors.background,
      appBar:PageHeader(title:t.petNewsTitle),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        Container(height:150,decoration:BoxDecoration(color:AppColors.secondarySoft,borderRadius:BorderRadius.circular(20)),
          child:const Center(child:CanvasArtwork(CanvasArt.news,size:130))),
        const SizedBox(height:16),
        if(uri != null && valid) Text(t.placesSourceLine(uri.host),style:AppTextStyles.caption),
        const SizedBox(height:8),
        Text(item.title,style:AppTextStyles.heading),
        const SizedBox(height:16),
        if(item.extract.trim().isNotEmpty) SelectableText(item.extract,style:AppTextStyles.body),
        const SizedBox(height:24),
        if(uri != null && valid) FilledButton.icon(onPressed:() async {
          try { await launchUrl(uri,mode:LaunchMode.externalApplication,webOnlyWindowName:'_blank'); }
          catch (_) { if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(uri.toString()))); }
        },icon:const Icon(Icons.open_in_new),label:Text(t.canvasReadOriginal)),
      ]),
    );
  }
}
