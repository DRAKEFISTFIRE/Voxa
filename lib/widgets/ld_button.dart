import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// LdButton — botón primario y secundario de LinguaDark.
class LdButton extends StatelessWidget {
  const LdButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: secondary ? Colors.transparent : AppColors.amber,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: secondary ? AppColors.border : AppColors.amber,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: loading ? null : onPressed,
            splashColor: secondary
                ? AppColors.amber.withOpacity(0.1)
                : AppColors.bgPrimary.withOpacity(0.15),
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                          secondary ? AppColors.amber : AppColors.bgPrimary,
                        ),
                      ),
                    )
                  : Text(
                      label,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: secondary
                            ? AppColors.textSecondary
                            : AppColors.bgPrimary,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}