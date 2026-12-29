import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../application/home_today.dart';

/// «Adesso»: the next thing to do for an animal, with a big «Fatto» that asks
/// "Fatto?" exactly as the reminders list does, and how much of today is done.
class HomeNowCard extends StatelessWidget {
  const HomeNowCard({
    super.key,
    required this.reminder,
    required this.pet,
    required this.now,
    required this.doneToday,
    required this.totalToday,
    required this.onDone,
    this.beforeReminder,
    this.showPetIdentity=true,
    this.familyOverview=false,
    this.onOpenCalendar,
  });

  final ReminderEntry reminder;
  final PetProfile pet;
  final DateTime now;
  final int doneToday;
  final int totalToday;
  final VoidCallback onDone;
  final Widget? beforeReminder;
  final bool showPetIdentity;
  final bool familyOverview;
  final VoidCallback? onOpenCalendar;

  /// Side of the animal's picture.
  static const _faceSize = 48.0;

  String _when(BuildContext context) {
    final l10n = context.l10n;
    final time = homeTimeLabel(reminder);
    final shown = time.isEmpty ? l10n.homeNowAllDay : time;
    if (!homeIsTomorrow(reminder, now)) return shown;
    final lower = time.isEmpty ? shown[0].toLowerCase() + shown.substring(1) : shown;
    return l10n.homeNowTomorrow(lower);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = AppColors.text;
    final dense = LayoutSettingsStore.instance.settings.homeSummaryStyle == HomeSummaryStyle.essential &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    return Container(
      key: const ValueKey('home-now'),
      decoration: BoxDecoration(color: AppColors.surface),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
        if (totalToday > 0) ListenableBuilder(
          listenable: LayoutSettingsStore.instance,
          builder: (context, _) {
            final style = LayoutSettingsStore.instance.settings.homeSummaryStyle;
            final illustrated = style == HomeSummaryStyle.illustrated;
            final essential = style == HomeSummaryStyle.essential;
            final compactFamily = (familyOverview || essential) && !illustrated;
            return Container(
              key: ValueKey(illustrated ? 'home-progress-illustrated' : essential ? 'home-progress-compact' : 'home-progress-essential'),
          decoration:BoxDecoration(color:compactFamily ? AppColors.backgroundDeep : AppColors.secondarySoft,borderRadius:BorderRadius.circular(23)),
          clipBehavior: illustrated ? Clip.antiAlias : Clip.none,
          padding:illustrated ? EdgeInsets.zero : compactFamily ? EdgeInsets.all(dense ? 8 : 12) : const EdgeInsets.fromLTRB(12,4,4,4),
          child:Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[Padding(
            padding: illustrated ? const EdgeInsets.fromLTRB(12,4,4,0) : EdgeInsets.zero,
            child:Row(children:[
            HomeTodayProgressRing(done:doneToday,total:totalToday,colour:AppColors.primary,baseSize:dense?68:HomeTodayProgressRing.size),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(l10n.remindersTitle,style:AppTextStyles.bodySmall),
              const SizedBox(height:3),
              Text(l10n.canvasTasksLeft(totalToday-doneToday),style:AppTextStyles.heading.copyWith(fontSize:20)),
            ])),
            if ((compactFamily || illustrated) && onOpenCalendar != null)
              IconButton(
                key: ValueKey(illustrated ? 'home-illustrated-progress-calendar' : essential ? 'home-essential-progress-calendar' : 'home-family-progress-calendar'),
                onPressed: onOpenCalendar,
                tooltip: l10n.remindersViewCalendar,
                icon: Icon(Icons.calendar_month_outlined, color: AppColors.primary),
              )
            else if (!illustrated && !compactFamily) SizedBox(width:104,height:100,child:Stack(alignment:Alignment.center,children:[
              Positioned(right:4,bottom:3,child:SpeciesFigure(species:pet.species,breed:pet.breed,size:90,showBackground:false)),
              Positioned(bottom:0,right:0,child:CanvasArtwork(CanvasArt.ball,size:38)),
            ])),
          ])),
          if (illustrated) ...[
            const SizedBox(height:4),
            ExcludeSemantics(child: SizedBox(height:106, child: Stack(fit:StackFit.expand,children:[
              CustomPaint(painter:_HomeLandscape(AppColors.secondarySoft,AppColors.secondary,AppColors.secondaryMid,AppColors.primary,AppColors.isDark ? AppColors.text.withValues(alpha:.72) : AppColors.surface)),
              Align(alignment:Alignment.bottomCenter,child:SpeciesFigure(species:pet.species,breed:pet.breed,size:92,showBackground:false)),
              const Align(alignment:Alignment(.48,1),child:CanvasArtwork(CanvasArt.ball,size:38)),
            ]))),
          ],
          ]),
        );}),
        if(beforeReminder!=null) ...[
          SizedBox(height:dense?4:9),
          beforeReminder!,
          SizedBox(height:dense?4:12),
        ],
        Padding(
          padding:EdgeInsets.symmetric(vertical:dense?0:6),
          child:Row(children:[Expanded(child:Text(l10n.canvasAgenda,style:AppTextStyles.heading)),if(onOpenCalendar!=null)TextButton(onPressed:onOpenCalendar,child:Text(l10n.remindersViewCalendar))]),
        ),
        Container(decoration:BoxDecoration(border:Border(bottom:BorderSide(color:AppColors.border))),padding:EdgeInsets.only(bottom:dense?4:13),child:Row(children:[
          if(showPetIdentity) PetRingAvatar(pet:pet,size:_faceSize) else CanvasArtwork(switch(reminder.effectiveCategory.key){'grooming'=>CanvasArt.brush,'other'=>CanvasArt.ball,_=>CanvasArt.med},size:_faceSize),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(reminder.title,key:const ValueKey('home-now-title'),style:AppTextStyles.body.copyWith(color:ink,fontWeight:FontWeight.w700)),
            Text('${_when(context)} · ${pet.name}',key:const ValueKey('home-now-when'),style:AppTextStyles.bodySmall),
          ])),
          const SizedBox(width:8),
          FilledButton(
            key:const ValueKey('home-now-done'),
            onPressed:onDone,
            style:FilledButton.styleFrom(minimumSize:const Size(48,48),padding:const EdgeInsets.all(12),
              backgroundColor:AppColors.secondarySoft,foregroundColor:AppColors.text,
              shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15))),
            child:Icon(Icons.check_rounded,semanticLabel:l10n.homeNowDone),
          ),
        ])),
      ]),
    );
  }
}

/// How many of today's activities are done, as a small ring with "1/3" in it;
/// read as «1 attività fatta su 3 oggi».
class HomeTodayProgressRing extends StatelessWidget {
  const HomeTodayProgressRing({
    super.key,
    required this.done,
    required this.total,
    required this.colour,
    this.baseSize = size,
  });

  final int done;
  final int total;
  final Color colour;
  final double baseSize;

  static const size = 78.0;

  @override
  Widget build(BuildContext context) {
    final side = MediaQuery.textScalerOf(context).scale(baseSize).clamp(baseSize, baseSize * 1.4);
    return Semantics(
      key: const ValueKey('home-now-progress'),
      image: true,
      label: context.l10n.homeNowProgress(done, total),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: total == 0 ? 0 : done / total,
            colour: colour,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  '$done/$total',
                  maxLines: 1,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colour,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.fraction, required this.colour});

  final double fraction;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = colour.withValues(alpha: 0.3);
    canvas.drawOval(arc, track);
    if (fraction <= 0) return;
    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = colour;
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fraction.clamp(0, 1), false, progress);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction || old.colour != colour;
}
class _HomeLandscape extends CustomPainter {
  const _HomeLandscape(this.sky,this.hill,this.foreground,this.trees,this.sun);
  final Color sky,hill,foreground,trees,sun;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size,Paint()..color=sky);
    final w=size.width,h=size.height;
    canvas.drawCircle(Offset(w*.82,h*.34),h*.17,Paint()..color=sun);
    final bird = Paint()..color=trees..style=PaintingStyle.stroke..strokeWidth=1.5..strokeCap=StrokeCap.round;
    for (final (x,y) in [(0.21,0.22),(0.30,0.15)]) {
      final px=w*x, py=h*y;
      canvas.drawPath(Path()..moveTo(px-5,py)..quadraticBezierTo(px-2,py-4,px,py)..quadraticBezierTo(px+2,py-4,px+5,py),bird);
    }
    // Three original vector planes, keeping the landscape decorative and
    // continuous with the actual reminder card in both themes.
    canvas.drawPath(Path()..moveTo(0,h*.65)
      ..quadraticBezierTo(w*.19,h*.43,w*.40,h*.69)
      ..quadraticBezierTo(w*.69,h*.76,w,h*.34)
      ..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=foreground);
    canvas.drawPath(Path()..moveTo(0,h*.81)
      ..quadraticBezierTo(w*.26,h*.96,w*.48,h*.68)
      ..quadraticBezierTo(w*.72,h*.45,w,h*.72)
      ..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=hill);
    void tree(double x,double base,double height,double width) => canvas.drawPath(Path()..moveTo(w*x,h*(base-height))..lineTo(w*(x-width),h*base)..lineTo(w*(x+width),h*base)..close(),Paint()..color=trees);
    tree(.05,.79,.51,.048);
    tree(.13,.82,.39,.042);
    tree(.89,.82,.53,.065);
    canvas.drawPath(Path()..moveTo(0,h*.95)..quadraticBezierTo(w*.53,h*.8,w,h*.91)..lineTo(w,h)..lineTo(0,h)..close(),Paint()..color=trees);
  }
  @override
  bool shouldRepaint(_HomeLandscape old)=>sky!=old.sky||hill!=old.hill||foreground!=old.foreground||trees!=old.trees||sun!=old.sun;
}
