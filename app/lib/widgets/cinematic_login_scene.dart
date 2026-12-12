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
  void initState(){super.initState();_motion=AnimationController(vsync:this,duration:const Duration(seconds:10))..repeat();}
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
    canvas.drawRect(rect,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF0B2943),Color(0xFF17645F),Color(0xFFE99B4C)]).createShader(rect));
    final sun=Offset(w*.5,h*.25);
    canvas.drawCircle(sun,math.min(w*.2,65.0),Paint()..shader=RadialGradient(colors:[const Color(0xFFFFE7A8).withValues(alpha:.75),const Color(0xFFFFD17B).withValues(alpha:0)]).createShader(Rect.fromCircle(center:sun,radius:math.min(w*.2,65))));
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
    final center=Offset(w*.5,h*.30);
    final pulse=.5+.5*math.sin(progress*math.pi*2);
    final sealR=math.min(22.0,w*.07);
    canvas.drawCircle(center,sealR+7,Paint()..color=const Color(0xFFFFD47B).withValues(alpha:.13+.12*pulse)..maskFilter=const MaskFilter.blur(BlurStyle.normal,12));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center:center,width:sealR*2.25,height:sealR*2.25),const Radius.circular(11)),Paint()..shader=const LinearGradient(colors:[Color(0xFFFFF1C9),Color(0xFFE7A943)]).createShader(Rect.fromCircle(center:center,radius:sealR)));
    final icon=TextPainter(text:TextSpan(text:'🏪',style:TextStyle(fontSize:sealR*1.35)),textDirection:TextDirection.ltr)..layout();
    icon.paint(canvas,center-Offset(icon.width/2,icon.height/2));
    final title=TextPainter(text:const TextSpan(text:'SANCHORE BAZAAR',style:TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w900,letterSpacing:.5,shadows:[Shadow(color:Colors.black87,blurRadius:8)])),textDirection:TextDirection.ltr)..layout(maxWidth:w-24);
    title.paint(canvas,Offset((w-title.width)/2,center.dy+sealR+5));
    final sub=TextPainter(text:const TextSpan(text:'APNA BAZAAR  •  APNI PEHCHAAN',style:TextStyle(color:Color(0xFFFFE6B2),fontSize:7,fontWeight:FontWeight.w800,letterSpacing:1.3)),textDirection:TextDirection.ltr)..layout();
    sub.paint(canvas,Offset((w-sub.width)/2,center.dy+sealR+23));
    // Hero Splendor Plus-inspired commuter motorcycle (not a scooter):
    // long saddle, sculpted fuel tank, exposed engine, twin shocks and exhaust.
    final rideX=-160+progress*(w+320);
    final roadY=h*.91;
    canvas.drawRect(Rect.fromLTWH(0,roadY,w,2),Paint()..color=const Color(0xFFFFDDA0).withValues(alpha:.8));
    final wheelY=roadY-13;
    final rear=Offset(rideX+27,wheelY),front=Offset(rideX+137,wheelY);
    final tire=Paint()..color=const Color(0xFF11191D);
    final rim=Paint()..color=const Color(0xFFB9C6C8)..style=PaintingStyle.stroke..strokeWidth=1.7;
    for(final p in [rear,front]){
      canvas.drawCircle(p,12,tire);
      canvas.drawCircle(p,9,rim);
      canvas.drawCircle(p,2.5,Paint()..color=const Color(0xFF65777B));
      for(var spoke=0;spoke<8;spoke++){
        final a=spoke*math.pi/4;
        canvas.drawLine(p+Offset(math.cos(a)*3,math.sin(a)*3),p+Offset(math.cos(a)*8,math.sin(a)*8),Paint()..color=const Color(0xFF87999B)..strokeWidth=.8);
      }
      canvas.drawCircle(p,2,Paint()..color=const Color(0xFFE0B45F));
    }
    // Rear mudguard, swing arm, chain guard and twin rear suspension.
    final steel=Paint()..color=const Color(0xFF34484D)..style=PaintingStyle.stroke..strokeWidth=3..strokeCap=StrokeCap.round;
    canvas.drawLine(Offset(rideX+28,wheelY-3),Offset(rideX+72,wheelY-20),steel);
    canvas.drawLine(Offset(rideX+32,wheelY-7),Offset(rideX+76,wheelY-7),Paint()..color=const Color(0xFF59696B)..strokeWidth=2);
    canvas.drawLine(Offset(rideX+42,wheelY-12),Offset(rideX+57,wheelY-39),Paint()..color=const Color(0xFF9BA8A8)..strokeWidth=3);
    canvas.drawLine(Offset(rideX+46,wheelY-12),Offset(rideX+61,wheelY-39),Paint()..color=const Color(0xFF39494D)..strokeWidth=2);
    // Rear mudguard and front telescopic forks.
    canvas.drawArc(Rect.fromCircle(center:rear,radius:15),math.pi,math.pi,false,Paint()..color=const Color(0xFF202F34)..style=PaintingStyle.stroke..strokeWidth=3);
    canvas.drawLine(Offset(rideX+116,wheelY-11),Offset(rideX+137,wheelY-43),Paint()..color=const Color(0xFFB5C0BF)..strokeWidth=4);
    canvas.drawLine(Offset(rideX+121,wheelY-10),Offset(rideX+141,wheelY-42),Paint()..color=const Color(0xFF53666A)..strokeWidth=2);
    // Black/red Hero commuter body with fuel tank and side cover.
    final tank=Path()..moveTo(rideX+55,wheelY-36)..quadraticBezierTo(rideX+65,wheelY-48,rideX+83,wheelY-42)..lineTo(rideX+98,wheelY-31)..lineTo(rideX+89,wheelY-23)..lineTo(rideX+61,wheelY-24)..quadraticBezierTo(rideX+51,wheelY-27,rideX+55,wheelY-36)..close();
    canvas.drawPath(tank,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF37474F),Color(0xFF11191D),Color(0xFF202A30)]).createShader(Rect.fromLTWH(rideX+52,wheelY-48,48,25)));
    canvas.drawPath(tank,Paint()..color=const Color(0xFF9AB7AA)..style=PaintingStyle.stroke..strokeWidth=.8);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+43,wheelY-25,25,11),const Radius.circular(3)),Paint()..color=const Color(0xFF263238));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+40,wheelY-42,47,6),const Radius.circular(3)),Paint()..color=const Color(0xFF171F24));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+42,wheelY-43,42,3),const Radius.circular(2)),Paint()..color=const Color(0xFF505B5F));
    // Engine block, cooling fins, footrest, exhaust silencer and kick lever.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+70,wheelY-22,25,19),const Radius.circular(5)),Paint()..color=const Color(0xFF778487));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+73,wheelY-19,18,13),const Radius.circular(4)),Paint()..color=const Color(0xFF29383D));
    for(var i=0;i<4;i++){canvas.drawLine(Offset(rideX+74,wheelY-17+i*3),Offset(rideX+89,wheelY-17+i*3),Paint()..color=const Color(0xFF9AA5A4)..strokeWidth=1);}
    canvas.drawLine(Offset(rideX+76,wheelY-5),Offset(rideX+116,wheelY-8),Paint()..color=const Color(0xFF7D898A)..strokeWidth=4..strokeCap=StrokeCap.round);
    canvas.drawCircle(Offset(rideX+109,wheelY-8),2,Paint()..color=const Color(0xFFBBC2BE));
    canvas.drawLine(Offset(rideX+68,wheelY-5),Offset(rideX+58,wheelY-2),Paint()..color=const Color(0xFFB8C0BE)..strokeWidth=2);
    // Front cowl, round headlamp, indicators, handlebar and rear-view mirror.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+117,wheelY-43,19,15),const Radius.circular(7)),Paint()..color=const Color(0xFF263238));
    canvas.drawCircle(Offset(rideX+130,wheelY-36),5,Paint()..color=const Color(0xFFFFF1C9));
    canvas.drawCircle(Offset(rideX+130,wheelY-36),3,Paint()..color=const Color(0xFFFFFFFF));
    canvas.drawCircle(Offset(rideX+119,wheelY-26),2,Paint()..color=const Color(0xFFFFD16D));
    canvas.drawLine(Offset(rideX+119,wheelY-45),Offset(rideX+139,wheelY-48),Paint()..color=const Color(0xFF26383D)..strokeWidth=2.5..strokeCap=StrokeCap.round);
    canvas.drawLine(Offset(rideX+133,wheelY-48),Offset(rideX+139,wheelY-61),Paint()..color=const Color(0xFF293A3E)..strokeWidth=1.5);
    canvas.drawOval(Rect.fromCenter(center:Offset(rideX+140,wheelY-63),width:5,height:7),Paint()..color=const Color(0xFF9EAFB0));
    // Realistic rider silhouette: helmet, neck, jacket, bent elbows, gloves and legs.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+46,wheelY-79,24,31),const Radius.circular(7)),Paint()..color=const Color(0xFF16734E));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+48,wheelY-75,20,23),const Radius.circular(4)),Paint()..color=const Color(0xFF1B8057));
    final bagLabel=TextPainter(text:const TextSpan(text:'SANCHORE',style:TextStyle(color:Color(0xFF173E35),fontSize:3.8,fontWeight:FontWeight.w900)),textDirection:TextDirection.ltr)..layout(maxWidth:19);
    bagLabel.paint(canvas,Offset(rideX+48,wheelY-66));
    // Jacket torso leans forward naturally over the tank.
    final torso=Path()..moveTo(rideX+70,wheelY-84)..quadraticBezierTo(rideX+82,wheelY-88,rideX+91,wheelY-78)..lineTo(rideX+99,wheelY-55)..lineTo(rideX+81,wheelY-47)..lineTo(rideX+66,wheelY-60)..close();
    canvas.drawPath(torso,Paint()..color=const Color(0xFF176B4D));
    canvas.drawPath(torso,Paint()..color=const Color(0xFF8ED5A9)..style=PaintingStyle.stroke..strokeWidth=1);
    // Neck and full-face helmet with visor.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+82,wheelY-96,8,12),const Radius.circular(3)),Paint()..color=const Color(0xFFB87956));
    canvas.drawCircle(Offset(rideX+86,wheelY-103),12,Paint()..color=const Color(0xFF263238));
    canvas.drawArc(Rect.fromCircle(center:Offset(rideX+86,wheelY-104),radius:12),math.pi,math.pi,false,Paint()..color=const Color(0xFF1B6B4A)..style=PaintingStyle.fill);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+87,wheelY-106,10,5),const Radius.circular(2)),Paint()..color=const Color(0xFF9EC5C9));
    canvas.drawLine(Offset(rideX+76,wheelY-103),Offset(rideX+96,wheelY-103),Paint()..color=const Color(0xFF10191E)..strokeWidth=2);
    // Arms reach the bars; hands grip the controls.
    final skin=Paint()..color=const Color(0xFFB87956)..strokeWidth=5..strokeCap=StrokeCap.round;
    canvas.drawLine(Offset(rideX+91,wheelY-76),Offset(rideX+111,wheelY-64),Paint()..color=const Color(0xFF176B4D)..strokeWidth=7..strokeCap=StrokeCap.round);
    canvas.drawLine(Offset(rideX+111,wheelY-64),Offset(rideX+134,wheelY-48),skin);
    canvas.drawCircle(Offset(rideX+135,wheelY-48),3,Paint()..color=const Color(0xFF202B30));
    // Bent riding legs, dark trousers and shoes on foot pegs.
    canvas.drawLine(Offset(rideX+75,wheelY-51),Offset(rideX+84,wheelY-29),Paint()..color=const Color(0xFF26343C)..strokeWidth=8..strokeCap=StrokeCap.round);
    canvas.drawLine(Offset(rideX+84,wheelY-29),Offset(rideX+103,wheelY-13),Paint()..color=const Color(0xFF26343C)..strokeWidth=7..strokeCap=StrokeCap.round);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+98,wheelY-15,11,5),const Radius.circular(2)),Paint()..color=const Color(0xFF111A1E));
    canvas.drawLine(Offset(rideX+81,wheelY-50),Offset(rideX+69,wheelY-30),Paint()..color=const Color(0xFF26343C)..strokeWidth=7..strokeCap=StrokeCap.round);
    canvas.drawLine(Offset(rideX+69,wheelY-30),Offset(rideX+58,wheelY-14),Paint()..color=const Color(0xFF26343C)..strokeWidth=6..strokeCap=StrokeCap.round);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rideX+53,wheelY-16,12,5),const Radius.circular(2)),Paint()..color=const Color(0xFF111A1E));
    // A small home marker at the delivery end of the street.
    final home=Offset(w*.91,h*.72);
    final roof=Path()..moveTo(home.dx-9,home.dy)..lineTo(home.dx,home.dy-9)..lineTo(home.dx+9,home.dy)..close();
    canvas.drawPath(roof,Paint()..color=const Color(0xFFFFD47B));
    canvas.drawRect(Rect.fromLTWH(home.dx-6,home.dy,12,12),Paint()..color=const Color(0xFFFFE7B0));
    canvas.drawRect(Rect.fromLTWH(home.dx-1.5,home.dy+5,3,7),Paint()..color=const Color(0xFF17645F));
    // Animated hanging lanterns.
    for(var i=0;i<5;i++){
      final x=w*(.12+i*.19);
      final y=h*(.18+(i.isEven ? .12 : .24));
      final glow=.45+.5*(.5+.5*math.sin(progress*math.pi*4+i));
      canvas.drawCircle(Offset(x,y),2.2,Paint()..color=const Color(0xFFFFE2A0).withValues(alpha:glow)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5));
    }
    if(success){
      final check=Offset(w*.88,h*.2);
      canvas.drawCircle(check,13,Paint()..color=const Color(0xFF19B77B));
      final path=Path()..moveTo(check.dx-6,check.dy)..lineTo(check.dx-1,check.dy+5)..lineTo(check.dx+7,check.dy-6);
      canvas.drawPath(path,Paint()..color=Colors.white..strokeWidth=2.5..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);
    }
    if(passwordActive){
      canvas.drawCircle(Offset(w*.88,h*.2),5,Paint()..color=const Color(0xFFFFE2A0)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5));
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBazaarPainter old)=>old.progress!=progress||old.dark!=dark||old.passwordActive!=passwordActive||old.success!=success;
}
