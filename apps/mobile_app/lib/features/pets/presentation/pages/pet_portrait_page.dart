import 'package:flutter/material.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../domain/pet_identity_colors.dart';
import '../../domain/pet_value_labels.dart';
import '../widgets/pet_avatar.dart';

/// Edits the existing, persisted identity colour for the pet's vector
/// portrait. Species comes from the actual profile; no separate fake species
/// or animated-avatar state is stored.
class PetPortraitPage extends StatefulWidget {
  const PetPortraitPage({super.key,required this.species,this.breed,required this.initialColor});
  final String species;
  final String? breed;
  final Color initialColor;
  @override
  State<PetPortraitPage> createState()=>_PetPortraitPageState();
}
class _PetPortraitPageState extends State<PetPortraitPage> {
  late Color _color=widget.initialColor;
  @override
  Widget build(BuildContext context) {
    final t=context.l10n;
    return Scaffold(
      backgroundColor:AppColors.background,
      appBar:PageHeader(title:t.canvasPortraitTitle),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        Card(child:Padding(padding:const EdgeInsets.all(24),child:Center(
          child:PetRingAvatar.draft(species:widget.species,breed:widget.breed,color:_color,size:164)))),
        const SizedBox(height:12),
        Text(t.petsFormSpeciesLabel),
        ListTile(leading:const Icon(Icons.pets),title:Text(localizedSpeciesLabel(widget.species))),
        const SizedBox(height:12),
        Text(t.petsFormIdentityColor),
        Wrap(spacing:8,runSpacing:8,children:[
          for(final color in petIdentityColors)
            ChoiceChip(label:Text(petIdentityColorName(color,t)),
              avatar:CircleAvatar(backgroundColor:AppIdentityColors.shown(color)),
              selected:_color==color,onSelected:(_)=>setState(()=>_color=color)),
        ]),
        const SizedBox(height:24),
        FilledButton(onPressed:()=>Navigator.of(context).pop(_color),child:Text(t.commonSave)),
        TextButton(onPressed:()=>Navigator.of(context).pop(),child:Text(t.commonCancel)),
      ]),
    );
  }
}
