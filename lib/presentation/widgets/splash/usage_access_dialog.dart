import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

class UsageAccessDialog extends StatelessWidget {
  final VoidCallback onLater;
  final VoidCallback onOpenSettings;

  const UsageAccessDialog({
    super.key,
    required this.onLater,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.scaffoldColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text("Kullanım izini gerekli", style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black
                  )
                  ),

              ],),


              SizedBox(height: 16,),
             Image.asset(AppAssets.mostUsedApplicationDialogImage),

              SizedBox(height: 16,),

              Text("uygulama kullanım sürelerini\ngösterebilmek için kullanım erişimii\nizni vermeniz gerekiyor", style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black
                )
              ),

              SizedBox(height: 12,),

             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               crossAxisAlignment: CrossAxisAlignment.center,
               children: [
               Expanded(
                 child: CustomButton(
                   boxShadow: const [
                     BoxShadow(
                       color: Color(0xFFABABAB),
                       blurRadius: 0,
                       offset: Offset(4, 2),
                     ),
                   ],
                   width: double.infinity,
                   borderRadius: 16,
                   borderColor: Color(0xFFABABAB),
                   borderWidth: 3,
                   backgroundColor: Color(0xFFD2D2D2),
                   vertical: 12,
                   child: Text(
                     "Daha sonra",
                     style: TextStyle(
                       fontSize: 16,
                       color: Color(0xFFABABAB),
                       fontFamily: 'Sora',
                       fontWeight: FontWeight.w800,
                     ),
                   ),
                   onPressButton: onLater,
                 ),
               ),

               SizedBox(width: 8),

               Expanded(
                 child: CustomButton(
                   boxShadow: const [
                     BoxShadow(
                       color: Color(0xFFB32D02),
                       blurRadius: 0,
                       offset: Offset(4, 2),
                     ),
                   ],
                   width: double.infinity,
                   borderRadius: 16,
                   borderColor: Color(0xFFB32D02),
                   borderWidth: 3,
                   backgroundColor: AppColors.secondaryColor,
                   vertical: 12,
                   child: Text(
                     "Ayarlara git",
                     style: TextStyle(
                       fontSize: 16,
                       color: AppColors.scaffoldColor,
                       fontFamily: 'Sora',
                       fontWeight: FontWeight.w800,
                     ),
                   ),
                   onPressButton: onOpenSettings,
                 ),
               ),
             ],)

            ],
          ),
        )
    );
  }
}
/*
const Icon(Icons.insights, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Kullanım izni gerekli',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Uygulama kullanım sürelerini gösterebilmek için '
                  'kullanım erişimi izni vermen gerekiyor.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onOpenSettings,
                child: const Text('Ayarlara git'),
              ),
            ),
            TextButton(
              onPressed: onLater,
              child: const Text('Daha sonra'),
            ),
 */
