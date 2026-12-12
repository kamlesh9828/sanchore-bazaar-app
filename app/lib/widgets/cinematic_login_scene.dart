import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated marketplace welcome scene. Presentation only; authentication stays
/// in the existing login flow.
class CinematicLoginScene extends StatefulWidget {
  final bool passwordActive;
  final bool success;
  const CinematicLoginScene({super.key, this.passwordActive=false, this.success=false});
  @override
  State<CinematicLoginScene> createState()=>_CinematicLoginSceneState();
}
class _CinematicLoginSceneState extends State<CinematicLoginScene> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  @override
  void initState(){super.initState();_motion=AnimationController(vsync:this,duration:const Duration(seconds:12))..repeat();}
  @override
  void dispose(){_motion.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final dark=Theme.of(context).brightness==Brightness.dark;
    final wide=MediaQuery.sizeOf(context).width>=700;
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child:SizedBox(height:wide?250:190,width:double.infinity,
        child:AnimatedBuilder(animation:_motion,builder:(context,_){
          return CustomPaint(
            painter:_MarketOrbPainter(progress:_motion.value,dark:dark,passwordActive:widget.passwordActive,success:widget.success),
            child:Align(alignment:Alignment.bottomLeft,child:Padding(
              padding:const EdgeInsets.fromLTRB(18,0,12,13),
              child:AnimatedSwitcher(duration:const Duration(milliseconds:350),child:Text(
                widget.success?'स्वागत है! आपका बाज़ार तैयार है।':widget.passwordActive?'आपकी सुरक्षित खरीदारी बस शुरू होने वाली है…':'हर दुकान, हर ज़रूरत — अब आपके फोन पर।',
                key:ValueKey('${widget.success}-${widget.passwordActive}'),
                style:TextStyle(color:dark?const Color(0xFFF5FFF9):const Color(0xFF153C2D),fontSize:11,fontWeight:FontWeight.w800,shadows:dark?[const Shadow(color:Colors.black54,blurRadius:8)]:const []),
              )),
            )),
          );
        }),
      ),
    );
  }
}
class _MarketOrbPainter extends CustomPainter {
  final double progress; final bool dark,passwordActive,success;
  const _MarketOrbPainter({required this.progress,required this.dark,required this.passwordActive,required this.success});
  @override
  void paint(Canvas c,Size s){
    final r=Offset.zero& s; final w=s.width,h=s.height;
    final bg=dark?[const Color(0xFF091A25),const Color(0xFF123C39),const Color(0xFF172B39)]:[const Color(0xFFF1FFF5),const Color(0xFFD9F3E5),const Color(0xFFFFF0D0)];
    c.drawRect(r,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:bg).createShader(r));
    final center=Offset(w*.5,h*.43); final pulse=math.sin(progress*math.pi*2);
    final orbR=math.min(w*.19,h*.36);
    c.drawCircle(center,orbR*1.75,Paint()..color=const Color(0xFF2BD6A2).withValues(alpha:dark ? .12 : .18)..maskFilter=const MaskFilter.blur(BlurStyle.normal,22));
    c.drawCircle(center,orbR,Paint()..shader=RadialGradient(colors:dark?[const Color(0xFF8CFFE0),const Color(0xFF159B79),const Color(0xFF07534F)]:[const Color(0xFFFFFFFF),const Color(0xFF9DEBC4),const Color(0xFF24986C)],stops:const [0,.55,1]).createShader(Rect.fromCircle(center:center,radius:orbR)));
    c.drawCircle(center,orbR*1.12,Paint()..color=const Color(0xFFFFC96A).withValues(alpha:.65)..style=PaintingStyle.stroke..strokeWidth=1.3);
    // Orbiting market symbols.
    const symbols=['🛍️','🥬','🏪','📦','🛒'];
    for(var i=0;i<symbols.length;i++){
      final a=progress*math.pi*2+i*math.pi*2/symbols.length;
      final p=center+Offset(math.cos(a)*orbR*1.48,math.sin(a)*orbR*.78);
      c.drawCircle(p,15,Paint()..color=dark?const Color(0xFF173B3A):Colors.white.withValues(alpha:.94));
      final tp=TextPainter(text:TextSpan(text:symbols[i],style:const TextStyle(fontSize:15)),textDirection:TextDirection.ltr)..layout();
      tp.paint(c,p-Offset(tp.width/2,tp.height/2));
    }
    // Minimal storefront silhouette beneath the orb.
    final baseY=h*.78; final shop=Rect.fromCenter(center:Offset(w*.5,baseY),width:w*.43,height:h*.22);
    c.drawRRect(RRect.fromRectAndRadius(shop,const Radius.circular(9)),Paint()..color=dark?const Color(0xFF102C32):const Color(0xFFFFFFFF).withValues(alpha:.88));
    final awning=Path()..moveTo(shop.left-5,shop.top+8)..lineTo(shop.right+5,shop.top+8)..lineTo(shop.right-2,shop.top+24)..lineTo(shop.left+2,shop.top+24)..close();
    c.drawPath(awning,Paint()..color=const Color(0xFF159B70));
    c.drawRect(Rect.fromLTWH(w*.475,shop.top+26,w*.05,shop.height-26),Paint()..color=const Color(0xFFFFC45C));
    for(var i=0;i<3;i++){final x=shop.left+shop.width*(.18+i*.32);c.drawRect(Rect.fromLTWH(x,shop.top+29,shop.width*.14,shop.height*.28),Paint()..color=dark?const Color(0xFF7EDFC0):const Color(0xFFB9EBD0));}
    // Floating gold particles.
    for(var i=0;i<12;i++){final a=i*2.4+progress*math.pi*2;final rr=orbR*(1.8+(i%3)*.25);final p=center+Offset(math.cos(a)*rr,math.sin(a)*rr*.55);c.drawCircle(p,1.4+(i%2),Paint()..color=const Color(0xFFFFC96A).withValues(alpha:.35+.35*(.5+.5*pulse)));}
    if(success){c.drawCircle(Offset(w*.84,h*.22),15,Paint()..color=const Color(0xFF18B77B));final path=Path()..moveTo(w*.84-7,h*.22)..lineTo(w*.84-2,h*.22+5)..lineTo(w*.84+8,h*.22-7);c.drawPath(path,Paint()..color=Colors.white..strokeWidth=2.6..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);}
  }
  @override
  bool shouldRepaint(covariant _MarketOrbPainter old)=>old.progress!=progress||old.dark!=dark||old.passwordActive!=passwordActive||old.success!=success;
}
