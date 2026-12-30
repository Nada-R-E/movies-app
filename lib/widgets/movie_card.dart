import 'package:flutter/material.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/appColors.dart';

Widget MovieCard(
  String image,
  double rating,
  BuildContext context, {
  VoidCallback? onTap,
}) {
  var width = MediaQuery.of(context).size.width;
  var height = MediaQuery.of(context).size.height;

  return GestureDetector(
    onTap: onTap,
    child: Stack(
      children: [
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Image.network(
            image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),

        Container(
          margin: EdgeInsets.all(width * 0.02),
          decoration: BoxDecoration(
            color: const Color(0xB5121312),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: width * 0.01,
              horizontal: height * 0.01,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: width * 0.02,
              children: [
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Appcolors.whiteColor,
                    fontSize: 16,
                  ),
                ),
                Image.asset(Appassets.fav_icon),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
