import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// LdTextField — campo de texto reutilizable de LinguaDark.
///
/// Este widget encapsula el estilo visual y la lógica repetida
/// de todos los campos del formulario. En vez de repetir el mismo
/// InputDecoration en cada pantalla, lo centralizamos aquí.
///
/// Parámetros opcionales vs requeridos:
/// - Los requeridos usan [required] en el constructor o no tienen default.
/// - Los opcionales tienen valores por defecto (null, false, etc.).
class LdTextField extends StatefulWidget {
  const LdTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.focusNode,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.obscure = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscure;

  @override
  State<LdTextField> createState() => _LdTextFieldState();
}

class _LdTextFieldState extends State<LdTextField> {
  // Gestionamos el estado de obscureText internamente (toggle ojo).
  // _obscured empieza igual que widget.obscure.
  late bool _obscured;

  // Detectamos si el campo tiene foco para cambiar el color del borde.
  // Podemos usar el FocusNode externo si se pasó, o crear uno propio.
  late FocusNode _effectiveFocusNode;
  bool _ownsFocusNode = false; // Para saber si debemos disponer el nodo

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscure;

    if (widget.focusNode != null) {
      _effectiveFocusNode = widget.focusNode!;
    } else {
      // Creamos un FocusNode propio y lo disponemos en dispose()
      _effectiveFocusNode = FocusNode();
      _ownsFocusNode = true;
    }

    // Escuchar cambios de foco para actualizar el estilo
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() {}); // Reconstruir para aplicar el estilo de foco
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    // Solo disponemos el nodo si lo creamos nosotros
    if (_ownsFocusNode) _effectiveFocusNode.dispose();
    super.dispose();
  }

  bool get _isFocused => _effectiveFocusNode.hasFocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label superior
        Text(
          widget.label,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: _isFocused ? AppColors.amber : AppColors.textMuted,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: _obscured,
          // autocorrect: false en campos de contraseña y nombre propio
          autocorrect: !widget.obscure,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
          // cursorColor: aplica el color del cursor de texto
          cursorColor: AppColors.amber,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: GoogleFonts.spaceGrotesk(
              fontSize: 15,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            // prefixIcon: icono a la izquierda
            prefixIcon: Icon(
              widget.icon,
              color: _isFocused ? AppColors.amber : AppColors.textMuted,
              size: 20,
            ),
            // suffixIcon: toggle de visibilidad en campos obscure
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : null,
            filled: true,
            fillColor: AppColors.bgCard,
            // Usar OutlineInputBorder para control completo del borde
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.amber, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.error.withOpacity(0.5),
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error),
            ),
            errorStyle: GoogleFonts.spaceGrotesk(
              fontSize: 11,
              color: AppColors.error,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}