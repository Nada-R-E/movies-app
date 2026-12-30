import 'package:flutter/material.dart';
import 'package:movie_app/utiles/appColors.dart';

Widget buildGenreChip(String title, bool isSelected) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: isSelected ? Appcolors.yellowColor : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Appcolors.yellowColor, width: 1.5),
    ),
    child: Text(
      title,
      maxLines: 1,
      style: TextStyle(
        color: isSelected ? Appcolors.blackColor : Appcolors.yellowColor,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    ),
  );
}