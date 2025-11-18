import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class CustomTextFormFieldWidget extends StatelessWidget {
  final String hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextStyle? textStyle;
  final Color? fillColor;
  final Color? iconColor;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? hintStyle;
  final InputBorder? border;
  final int maxLines;

  // 🔥 Dropdown Props (Advanced)
  final bool isDropdown;
  final List<String>? items; // for simple dropdowns
  final List<DropdownMenuItem<String>>? dropdownItems; // for advanced dropdowns
  final String? value;
  final void Function(String?)? onChanged;

  const CustomTextFormFieldWidget({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.obscureText = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textStyle,
    this.fillColor,
    this.iconColor,
    this.contentPadding =
    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.hintStyle,
    this.border,
    this.maxLines = 1,
    this.suffixIcon,
    this.isDropdown = false,
    this.items,
    this.dropdownItems,
    this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final inputDecoration = InputDecoration(
      hintText: hintText,
      hintStyle: hintStyle ??
          TextStyle(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
            fontFamily: "Poppins",
          ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: iconColor ?? AppColors.primary)
          : null,
      filled: true,
      fillColor: fillColor ?? (isDark ? AppColors.darkCard : AppColors.lightCard),
      contentPadding: contentPadding,
      suffixIcon: suffixIcon,
      border: border ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(3.0),
            borderSide: BorderSide.none,
          ),
    );

    // ✅ Dropdown Mode
    if (isDropdown) {
      final safeValue = value;

      // 🎯 Prefer dropdownItems if provided (for API-based lists)
      final effectiveItems = dropdownItems ??
          items
              ?.map((e) => DropdownMenuItem<String>(
            value: e,
            child: Text(
              e,
              style: textStyle ??
                  TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black,
                    fontFamily: "Poppins",
                  ),
            ),
          ))
              .toList();

      return DropdownButtonFormField<String>(
        value: safeValue,
        isExpanded: true,
        hint: Text(
          hintText,
          style: textStyle ??
              TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
                fontFamily: "Poppins",
                fontSize: 13,
              ),
        ),
        items: effectiveItems ?? [],
        onChanged: onChanged,
        decoration: inputDecoration,
        validator: validator,
        dropdownColor: isDark ? AppColors.darkCard : Colors.white,
      );
    }

    // ✅ Normal TextFormField Mode
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      style: textStyle ??
          const TextStyle(
            fontFamily: "Poppins",
          ),
      validator: validator,
      decoration: inputDecoration,
    );
  }
}
