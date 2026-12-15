import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated 3D-style login companion. Authentication stays in LoginScreen.
class CinematicLoginScene extends StatefulWidget {
  final bool passwordActive;
  final bool success;
  final bool error;
  const CinematicLoginScene({super.key,this.passwordActive=false,this.success=false,this.error=false});
  @override State<CinematicLoginScene> createState()=>_CinematicLoginSceneState();
}
class _CinematicLoginSceneState extends State<CinematicLoginScene> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  @override void initState(){super.initState();_motion=AnimationController(vsync:this,duration:const Duration(seconds:4))..repeat();}
  @override void dispose(){_motion.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final wide=MediaQuery.sizeOf(context).width>=700;
    return ClipRRect(borderRadius:BorderRadius.circular(25),child:SizedBox(height:wide?250:205,width:double.infinity,
      child:AnimatedBuilder(animation:_motion,builder:(context,_)=>CustomPaint(
        painter:_LoginCompanionPainter(progress:_motion.value,passwordActive:widget.passwordActive,success:widget.success,error:widget.error)))));
  }
}
class _LoginCompanionPainter extends CustomPainter {
 final double progress; final bool passwordActive,success,error;
 const _LoginCompanionPainter({required this.progress,required this.passwordActive,required this.success,required this.error});
 @override void paint(Canvas canvas,Size size){
  final w=size.width,h=size.height;final bounds=Offset.zero&size;
  final top=error?const Color(0xFF1B253B):success?const Color(0xFF173D36):const Color(0xFF07182D);
  final bottom=error?const Color(0xFF9C5D62):success?const Color(0xFFB59A62):const Color(0xFF14594F);
  canvas.drawRect(bounds,Paint()..shader=LinearGradient(colors:[top,const Color(0xFF103B4A),bottom],begin:Alignment.topCenter,end:Alignment.bottomCenter).createShader(bounds));
  for(var i=0;i<32;i++){final x=(i*73.0+19)%w;final y=(i*37.0+13)%h;final a=.3+.5*math.sin(progress*math.pi*2+i).abs();canvas.drawCircle(Offset(x,y),i%4==0?1.8:1,Paint()..color=Colors.white.withValues(alpha:a));}
  for(var layer=0;layer<3;layer++){final path=Path()..moveTo(-w*.1,h*(.35+layer*.1))..cubicTo(w*.2,h*(.02+layer*.12),w*.55,h*(.62-layer*.08),w*1.1,h*(.2+layer*.12))..lineTo(w*1.1,h*.58)..cubicTo(w*.7,h*.78,w*.3,h*.4,-w*.1,h*.68)..close();
   canvas.drawPath(path,Paint()..shader=LinearGradient(colors:[Colors.transparent,layer==1?const Color(0xAA35D6B0):const Color(0x776C9EF1),Colors.transparent]).createShader(bounds)..maskFilter=const MaskFilter.blur(BlurStyle.normal,18)..blendMode=BlendMode.screen);}
  final ground=h*.86;canvas.drawRect(Rect.fromLTWH(0,ground,w,h-ground),Paint()..color=const Color(0x99071925));
  for(var i=0;i<10;i++){final x=i*w/10;final bh=h*(.1+(i%4)*.025);canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,ground-bh,w/13,bh+8),const Radius.circular(3)),Paint()..color=const Color(0xAA092535));}
  final boyX=w*.73+math.sin(progress*math.pi*2)*3;final base=h*.83+math.sin(progress*math.pi*2)*3;
  final skin=Paint()..shader=const LinearGradient(colors:[Color(0xFFFFD5AE),Color(0xFFB97555)],begin:Alignment.topLeft,end:Alignment.bottomRight).createShader(Rect.fromLTWH(boyX-25,base-130,60,55));
  canvas.drawOval(Rect.fromCenter(center:Offset(boyX,base+2),width:75,height:9),Paint()..color=Colors.black.withValues(alpha:.25));
  // Legs, shoes and green shirt.
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(boyX-17,base-28,13,28),const Radius.circular(5)),Paint()..color=const Color(0xFF24364A));
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(boyX+5,base-28,13,28),const Radius.circular(5)),Paint()..color=const Color(0xFF182A3C));
  canvas.drawOval(Rect.fromLTWH(boyX-22,base-5,20,8),Paint()..color=const Color(0xFF111E2B));
  canvas.drawOval(Rect.fromLTWH(boyX+1,base-5,20,8),Paint()..color=const Color(0xFF111E2B));
  final shirt=Paint()..shader=LinearGradient(colors:error?[const Color(0xFFE9A0A0),const Color(0xFF963B4B)]:success?[const Color(0xFFE5C77A),const Color(0xFF287A55)]:[const Color(0xFF42D2A0),const Color(0xFF08704F)],begin:Alignment.topLeft,end:Alignment.bottomRight).createShader(Rect.fromLTWH(boyX-27,base-78,54,55));
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(boyX-27,base-78,54,55),const Radius.circular(15)),shirt);
  final neck=Paint()..color=const Color(0xFFD79A73);canvas.drawRect(Rect.fromLTWH(boyX-7,base-91,14,17),neck);
  canvas.drawCircle(Offset(boyX,base-108),24,skin);
  canvas.drawArc(Rect.fromCenter(center:Offset(boyX,base-126),width:48,height:27),math.pi,math.pi, false,Paint()..color=const Color(0xFF182537)..style=PaintingStyle.fill);
  final face=Paint()..color=const Color(0xFF192535);
  canvas.drawCircle(Offset(boyX-8,base-110),2,face);canvas.drawCircle(Offset(boyX+8,base-110),2,face);
  canvas.drawArc(Rect.fromCenter(center:Offset(boyX,base-100),width:13,height:8),0,math.pi,false,Paint()..color=const Color(0xFF8B4542)..style=PaintingStyle.stroke..strokeWidth=1.5);
  // Pointing arm gestures toward the form on the left.
  final arm=Paint()..color=const Color(0xFFD99A74)..strokeWidth:9..strokeCap=StrokeCap.round;
  final shoulder=Offset(boyX-21,base-69);final hand=Offset(boyX-63,base-89+(passwordActive?0:math.sin(progress*math.pi*2)*3));
  canvas.drawLine(shoulder,hand,arm);canvas.drawCircle(hand,5,skin);
  final finger=Paint()..color=const Color(0xFFD99A74)..strokeWidth=4..strokeCap=StrokeCap.round;
  canvas.drawLine(hand,Offset(hand.dx-9,hand.dy-5),finger);
  final brand=TextPainter(text:const TextSpan(text:'SANCHORE BAZAAR',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16,letterSpacing:1.1,shadows:[Shadow(color:Colors.black87,blurRadius:8)])),textDirection:TextDirection.ltr)..layout(maxWidth:w*.62);
  brand.paint(canvas,Offset(15,h*.33));
  final tagline=TextPainter(text:TextSpan(text:error?'पासवर्ड मेल नहीं हुआ':success?'लॉगिन सफल • स्वागत है':passwordActive?'यहाँ पासवर्ड लिखें':'अपना बाज़ार • अपनी पहचान',style:TextStyle(color:error?const Color(0xFFFFDADA):success?const Color(0xFFFFE9B8):const Color(0xFFE5FFF5),fontSize:11,fontWeight:FontWeight.w800)),textDirection:TextDirection.ltr)..layout(maxWidth:w*.62);
  tagline.paint(canvas,Offset(15,h*.33+27));
  if(error){final red=Paint()..color=const Color(0xFFFF8B8B)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);for(var i=0;i<15;i++){final x=(i*47.0+progress*70)%w;final y=((progress*1.4+i*.09)%1)*h;canvas.drawCircle(Offset(x,y),2.2,red);}}
  if(success){final glow=Paint()..color=const Color(0xFFB9E58B)..maskFilter=const MaskFilter.blur(BlurStyle.normal,14);canvas.drawCircle(Offset(boyX+29,base-115),12,glow);}
 }
 @override bool shouldRepaint(covariant _LoginCompanionPainter old)=>old.progress!=progress||old.passwordActive!=passwordActive||old.success!=success||old.error!=error;
}
