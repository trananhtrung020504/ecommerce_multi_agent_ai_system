import 'package:flutter/material.dart';
class ButtonAuth extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isLoginGoogle;
  final ColorScheme colors;
  final bool isLoading;
  const ButtonAuth({super.key, required this.colors,required this.isLoginGoogle,required this.title,required this.onTap,required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: isLoginGoogle ? 8 : 12),
        decoration: BoxDecoration(
          color: !isLoginGoogle ? colors.onPrimaryFixedVariant : colors.surface,
            borderRadius: BorderRadius.circular(12),
          border: !isLoginGoogle ? null : Border.all(
              color: colors.onSecondaryFixedVariant,

              width: 1
          )
        ),
        child: !isLoginGoogle ? Center(
          child: isLoading ? SizedBox(height: 26,width: 26, child: CircularProgressIndicator(color: colors.onSecondary,strokeWidth: 2,)) : Text(title,style: TextStyle(fontSize: 16,color: colors.onSecondary),),
        ) : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/google_logo.png',fit: BoxFit.cover,width: 35,height: 35,),
            SizedBox(width: 10,),
            Text(title,style: TextStyle(color: !isLoginGoogle ? colors.onSecondary :  colors.onPrimaryFixed),)
          ],
        ),
      ),
    );
  }
}
