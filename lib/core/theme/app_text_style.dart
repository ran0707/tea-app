import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Headings
  static final headline = GoogleFonts.roboto(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryGreen,
  );
  static final cardTitle = GoogleFonts.roboto(
    fontSize: 19,
    fontWeight: FontWeight.bold,
    color: AppColors.textWhite,
    letterSpacing: 1,
  );
  static final sectionTitle = GoogleFonts.roboto(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  // Body
  static final body = GoogleFonts.roboto(
    fontSize: 16,
    color: AppColors.textPrimary,
  );
  static final bodySecondary = GoogleFonts.roboto(
    fontSize: 15,
    color: AppColors.textSecondary,
  );

  // Buttons
  static final button = GoogleFonts.roboto(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textWhite,
  );

  // Caption
  static final caption = GoogleFonts.roboto(
    fontSize: 13,
    color: AppColors.textSecondary,
  );
}
