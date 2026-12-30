import 'package:flutter/material.dart';
import 'package:movie_app/utiles/appColors.dart';

Widget builtElevation({
  required Color backcolor,
  required String text,
  required Color textcolor,
  required double height,
  required double widht,
  Image? exitIcon,

}) {


  // TODO: implement builtElevation
  return ElevatedButton(onPressed: (){

  },
      style: ElevatedButton.styleFrom(
        backgroundColor: backcolor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(15)
        ),
        minimumSize: Size(widht,height)
      ),
      child:Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: widht*0.06,
        children: [
          Text(text,style: TextStyle(color: textcolor,fontSize: 20),),
          ?exitIcon
        ],
      ) );
}
