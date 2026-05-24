import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final bool outlined;
  final double? width;
  final double height;

  const CustomButton({super.key, required this.text, this.onPressed,
    this.isLoading = false, this.color, this.textColor, this.icon,
    this.outlined = false, this.width, this.height = 52});

  @override
  Widget build(BuildContext context) {
    final bg = color ?? Colors.black;
    final fg = textColor ?? Colors.white;
    if (outlined) {
      return SizedBox(width: width ?? double.infinity, height: height,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(foregroundColor: bg,
            side: BorderSide(color: bg, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: _child(bg)));
    }
    return SizedBox(width: width ?? double.infinity, height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg, foregroundColor: fg, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: _child(fg)));
  }

  Widget _child(Color fg) {
    if (isLoading) return SizedBox(height: 20, width: 20,
        child: CircularProgressIndicator(strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(fg)));
    if (icon != null) return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 18, color: fg), const SizedBox(width: 8),
      Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: fg)),
    ]);
    return Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
        color: outlined ? null : fg));
  }
}
