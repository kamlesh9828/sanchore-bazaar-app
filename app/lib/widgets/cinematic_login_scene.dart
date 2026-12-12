import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Cinematic Sanchore Bazaar welcome scene. Visual-only; auth flow is unchanged.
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
  void initState(){super.initState();_motion=AnimationController(vsync:this,duration:const Duration(seconds:16))..repeat();}
  @override
  void dispose(){_motion.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final dark=Theme.of(context).brightness==Brightness.dark;
    final wide=MediaQuery.sizeOf(context).width>=700;
    return ClipRRect(
      borderRadius:BorderRadius.circular(25),
      child:SizedBox(height:wide?250:190,width:double.infinity,
        child:AnimatedBuilder(animation:_motion,builder:(context,_){
          return CustomPaint(
            painter:_CinematicBazaarPainter(progress:_motion.value,dark:dark,passwordActive:widget.passwordActive,success:widget.success),
            child:Align(alignment:Alignment.bottomLeft,child:Padding(
              padding:const EdgeInsets.fromLTRB(18,0,12,13),
              child:AnimatedSwitcher(duration:const Duration(milliseconds:350),child:Text(
                widget.success?'स्वागत है! आपका बाज़ार तैयार है।':widget.passwordActive?'आपकी सुरक्षित खरीदारी बस शुरू होने वाली है…':'हर दुकान, हर ज़रूरत — अब आपके फोन पर।',
                key:ValueKey('${widget.success}-${widget.passwordActive}'),
                style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w800,shadows:const [Shadow(color:Colors.black87,blurRadius:8)]),
              )),
            )),
          );
        }),
      ),
    );
  }
}

class _CinematicBazaarPainter extends CustomPainter {
  final double progress;
  final bool dark,passwordActive,success;
  const _CinematicBazaarPainter({required this.progress,required this.dark,required this.passwordActive,required this.success});

  @override
  void paint(Canvas canvas,Size size){
    final w=size.width,h=size.height,rect=Offset.zero&size;
    final sky=dark
      ?const [Color(0xFF071B30),Color(0xFF15565A),Color(0xFFB86F43)]
      :const [Color(0xFF123B57),Color(0xFF38877A),Color(0xFFF0B76C)];
    canvas.drawRect(rect,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF0B2943),Color(0xFF17645F),Color(0xFFE99B4C)]).createShader(rect));
    final sun=Offset(w*.5,h*.25);
    canvas.drawCircle(sun,math.min(w*.2,65),Paint()..shader=RadialGradient(colors:[const Color(0xFFFFE7A8).withValues(alpha:.75),const Color(0xFFFFD17B).withValues(alpha:0)]).createShader(Rect.fromCircle(center:sun,radius:math.min(w*.2,65))));
    // Layered town skyline with gently shifting building silhouettes.
    final shift=math.sin(progress*math.pi*2)*4;
    final heights=[.28,.43,.34,.53,.38,.47,.31,.42,.29];
    final colors=[const Color(0xFF194B4C),const Color(0xFF123B45),const Color(0xFF225D56)];
    for(var i=0;i<heights.length;i++){
      final bw=w/(heights.length+1);
      final bh=h*heights[i];
      final x=i*bw+shift*(i.isEven?1:-1);
      final building=Rect.fromLTWH(x,h*.68-bh,bw*.88,bh);
      canvas.drawRRect(RRect.fromRectAndRadius(building,const Radius.circular(4)),Paint()..color=colors[i%colors.length]);
      for(var row=0;row<3;row++){
        for(var col=0;col<2;col++){
          final win=Rect.fromLTWH(building.left+6+col*(bw*.34),building.top+9+row*13,5,6);
          canvas.drawRect(win,Paint()..color=const Color(0xFFFFD58A).withValues(alpha:.45+.35*(.5+.5*math.sin(progress*math.pi*2+i+row))));
        }
      }
    }
    // Warm market awnings and shopfronts.
    final base=h*.78;
    canvas.drawRect(Rect.fromLTWH(0,base,w,h-base),Paint()..color=const Color(0xFF0A302F));
    final shopW=w*.72,shopL=(w-shopW)/2;
    final awning=Path()..moveTo(shopL-7,base-10)..lineTo(shopL+shopW+7,base-10)..lineTo(shopL+shopW,base+10)..lineTo(shopL,base+10)..close();
    canvas.drawPath(awning,Paint()..color=const Color(0xFFF0B65C));
    for(var i=0;i<5;i++){
      final x=shopL+shopW*i/5;
      canvas.drawRect(Rect.fromLTWH(x,base-8,shopW/5-2,17),Paint()..color=i.isEven?const Color(0xFFF8DDA6):const Color(0xFF1A9875));
      canvas.drawRect(Rect.fromLTWH(x+5,base+15,shopW/5-11,h*.12),Paint()..color=const Color(0xFF77D7B2).withValues(alpha:.7));
    }
    // Brand seal rises above the animated market.
    final center=Offset(w*.5,h*.43);
    final pulse=.5+.5*math.sin(progress*math.pi*2);
    final sealR=math.min(22,w*.07);
    canvas.drawCircle(center,sealR+7,Paint()..color=const Color(0xFFFFD47B).withValues(alpha:.13+.12*pulse)..maskFilter=const MaskFilter.blur(BlurStyle.normal,12));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center:center,width:sealR*2.25,height:sealR*2.25),const Radius.circular(11)),Paint()..shader=const LinearGradient(colors:[Color(0xFFFFF1C9),Color(0xFFE7A943)]).createShader(Rect.fromCircle(center:center,radius:sealR)));
    final icon=TextPainter(text:const TextSpan(text:'🏪',style:TextStyle(fontSize:sealR*1.35)),textDirection:TextDirection.ltr)..layout();
    icon.paint(canvas,center-Offset(icon.width/2,icon.height/2));
    final title=TextPainter(text:const TextSpan(text:'SANCHORE BAZAAR',style:TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w900,letterSpacing:.5,shadows:[Shadow(color:Colors.black87,blurRadius:8)])),textDirection:TextDirection.ltr)..layout(maxWidth:w-24);
    title.paint(canvas,Offset((w-title.width)/2,center.dy+sealR+5));
    final sub=TextPainter(text:const TextSpan(text:'APNA BAZAAR  •  APNI PEHCHAAN',style:TextStyle(color:Color(0xFFFFE6B2),fontSize:7,fontWeight:FontWeight.w800,letterSpacing:1.3)),textDirection:TextDirection.ltr)..layout();
    sub.paint(canvas,Offset((w-sub.width)/2,center.dy+sealR+23));
    // Animated hanging lanterns.
    for(var i=0;i<5;i++){
      final x=w*(.12+i*.19);
      final y=h*(.18+(i.isEven?.12:.24));
      final glow=.45+.5*(.5+.5*math.sin(progress*math.pi*4+i));
      canvas.drawCircle(Offset(x,y),2.2,Paint()..color=const Color(0xFFFFE2A0).withValues(alpha:glow)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5));
    }
    if(success){
      final check=Offset(w*.88,h*.2);
      canvas.drawCircle(check,13,Paint()..color=const Color(0xFF19B77B));
      final path=Path()..moveTo(check.dx-6,check.dy)..lineTo(check.dx-1,check.dy+5)..lineTo(check.dx+7,check.dy-6);
      canvas.drawPath(path,Paint()..color=Colors.white..strokeWidth:2.5..style:PaintingStyle.stroke..strokeCap=StrokeCap.round);
    }
    if(passwordActive){
      canvas.drawCircle(Offset(w*.88,h*.2),5,Paint()..color=const Color(0xFFFFE2A0)..maskFilter:const MaskFilter.blur(BlurStyle.normal,5));
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBazaarPainter old)=>old.progress!=progress||old.dark!=dark||old.passwordActive!=passwordActive||old.success!=success;
}
