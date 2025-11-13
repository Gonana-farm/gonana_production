import 'package:flutter/material.dart';
import 'package:gonana/consts.dart';

/// Base loading button widget that all buttons should extend
/// Ensures consistent loading state across the app
abstract class BaseLoadingButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;

  const BaseLoadingButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
  });

  Widget buildButtonContent(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return buildButtonContent(context);
  }
}

/// Standard gradient button with loading state
class LoadingGradientButton extends BaseLoadingButton {
  final double? width;
  final double? height;
  final Gradient? gradient;
  final Color? textColor;
  final IconData? icon;

  const LoadingGradientButton({
    super.key,
    required super.title,
    required super.onPressed,
    super.isLoading = false,
    super.isEnabled = true,
    this.width,
    this.height = 60,
    this.gradient,
    this.textColor = Colors.white,
    this.icon,
  });

  @override
  Widget buildButtonContent(BuildContext context) {
    final effectiveWidth = width ?? MediaQuery.of(context).size.width * 0.9;
    final effectiveGradient = gradient ??
        const LinearGradient(
          colors: [Color(0xff29844B), Color(0xff072C27)],
        );
    
    final isButtonEnabled = !isLoading && isEnabled && onPressed != null;
    final effectiveTextColor = isButtonEnabled ? textColor : Colors.white.withOpacity(0.6);

    return AbsorbPointer(
      absorbing: !isButtonEnabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isButtonEnabled ? onPressed : () {},
          borderRadius: BorderRadius.circular(5),
          splashColor: isButtonEnabled ? Colors.white.withOpacity(0.2) : Colors.transparent,
          highlightColor: isButtonEnabled ? Colors.white.withOpacity(0.1) : Colors.transparent,
          child: Container(
            height: height,
            width: effectiveWidth,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: isButtonEnabled 
                  ? effectiveGradient 
                  : LinearGradient(
                      colors: effectiveGradient.colors.map((c) => c.withOpacity(0.5)).toList(),
                    ),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: effectiveTextColor),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(color: effectiveTextColor),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Icon(
                        Icons.arrow_forward,
                        color: effectiveTextColor,
                        size: 20,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Border button with loading state
class LoadingBorderButton extends BaseLoadingButton {
  final Color borderColor;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;

  const LoadingBorderButton({
    super.key,
    required super.title,
    required super.onPressed,
    super.isLoading = false,
    super.isEnabled = true,
    this.borderColor = const Color(0xff29844B),
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 60,
  });

  @override
  Widget buildButtonContent(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: (isLoading || !isEnabled) ? null : onPressed,
        style: ElevatedButton.styleFrom(
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
          backgroundColor: backgroundColor ?? Colors.transparent,
          disabledBackgroundColor: Colors.grey.shade200,
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: borderColor,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor ?? borderColor,
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Icon(
                    Icons.arrow_forward,
                    color: textColor ?? borderColor,
                  ),
                ],
              ),
      ),
    );
  }
}

/// Small button with loading state
class LoadingSmallButton extends BaseLoadingButton {
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double? height;

  const LoadingSmallButton({
    super.key,
    required super.title,
    required super.onPressed,
    super.isLoading = false,
    super.isEnabled = true,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height,
  });

  @override
  Widget buildButtonContent(BuildContext context) {
    final effectiveBgColor = backgroundColor ?? const Color(0xff29844B);
    final effectiveTextColor = textColor ?? Colors.white;

    return GestureDetector(
      onTap: (isLoading || !isEnabled) ? null : onPressed,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          border: borderColor != null
              ? Border.all(color: borderColor!)
              : null,
          borderRadius: BorderRadius.circular(15),
          color: (isLoading || !isEnabled)
              ? Colors.grey
              : (borderColor != null ? Colors.transparent : effectiveBgColor),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    color: effectiveTextColor,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  title,
                  style: TextStyle(color: effectiveTextColor),
                ),
        ),
      ),
    );
  }
}

