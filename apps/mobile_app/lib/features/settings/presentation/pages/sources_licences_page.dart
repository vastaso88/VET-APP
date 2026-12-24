import 'package:flutter/material.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../sources_and_licences.dart';

/// Local font/package notice, with the canonical online source catalogue retained.
class SourcesLicencesPage extends StatelessWidget {
  const SourcesLicencesPage({super.key, this.onlineAvailable = sourcesPageOnline});
  final bool onlineAvailable;
  @override
  Widget build(BuildContext context) {
    final t=context.l10n;
    return Scaffold(
      backgroundColor:AppColors.background,
      appBar:PageHeader(title:t.settingsSourcesLicencesTitle),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        Text(t.canvasTypography,style:AppTextStyles.heading),
        for(final name in ['Figtree','Fraunces'])
          Card(child:ListTile(leading:const Icon(Icons.menu_book_outlined),title:Text(name),subtitle:Text(t.placesSourceLicense('SIL Open Font License 1.1')))),
        const SizedBox(height:16),
        OutlinedButton.icon(onPressed:()=>showLicensePage(context:context,applicationName:'Quokka'),icon:const Icon(Icons.description_outlined),label:Text(t.placesSourceLicenseLink)),
        const SizedBox(height:16),
        if(onlineAvailable) OutlinedButton.icon(
          onPressed:() async {
            if(!await openSourcesAndLicences() && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(sourcesAndLicencesPage.toString())));
            }
          },icon:const Icon(Icons.open_in_new),label:Text(t.settingsSourcesLicencesSubtitle)),
      ]),
    );
  }
}
