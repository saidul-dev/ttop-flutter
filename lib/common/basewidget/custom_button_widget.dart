import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class CustomButton extends StatelessWidget {
  final Function()? onTap;
  final String? buttonText;
  final bool isBuy;
  final bool isBorder;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? radius;
  final double? fontSize;
  final String? leftIcon;
  final double? borderWidth;
  final bool isLoading;

  const CustomButton({
    super.key,
    this.onTap,
    required this.buttonText,
    this.isBuy = false,
    this.isBorder = false,
    this.backgroundColor,
    this.radius,
    this.textColor,
    this.fontSize,
    this.leftIcon,
    this.borderColor,
    this.borderWidth,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? (isBorder ? 8.0 : 12.0);
    final effectiveBgColor = onTap == null
        ? Theme.of(context).disabledColor
        : backgroundColor ??
            (isBuy ? const Color(0xFFFE961C) : Theme.of(context).primaryColor);
    final effectiveTextColor = textColor ??
        (Provider.of<ThemeController>(context, listen: false).darkTheme
            ? Colors.white
            : Theme.of(context).highlightColor);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Ink(
          height: 48,
          // alignment: Alignment.center,
          decoration: BoxDecoration(
            color: effectiveBgColor,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: isBorder
                ? Border.all(
                    color: borderColor ?? Theme.of(context).primaryColor,
                    width: borderWidth ?? 1.2,
                  )
                : null,
            boxShadow: (onTap != null && !isBorder && !isLoading)
                ? [
                    BoxShadow(
                      color: effectiveBgColor.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: isLoading
              ? Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2.2,
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Text(
                        getTranslated('loading', context) ?? 'Loading...',
                        style: textBold.copyWith(
                          color: Colors.white,
                          fontSize: fontSize ?? 15,
                        ),
                      ),
                    ],
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leftIcon != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: Image.asset(
                            leftIcon!,
                            color: effectiveTextColor,
                          ),
                        ),
                      ),
                    Flexible(
                      child: Text(
                        buttonText ?? '',
                        style: titilliumSemiBold.copyWith(
                          fontSize: fontSize ?? 16,
                          color: effectiveTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
