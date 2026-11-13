import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          _buildHead(),

          SizedBox(height: 64,),

          SizedBox(
              width: double.infinity,
              height: 320,
              child: ListView.builder(itemBuilder: (context,index){

            return _buildAppListItem();

            },itemCount: 3,)
          ),

          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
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
                "devam Et",
                style: TextStyle(
                  fontSize: 20,
                  color: AppColors.scaffoldColor,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w800,
                ),
              ),
              onPressButton: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHead() {

    return Column(children: [

      Image.asset(AppAssets.appSplashLogo, width: 150, height: 130),

      SizedBox(height: 16,),

      Text(
        "Hey sen\ntembel hayvan",
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: AppColors.secondaryColor,
            height: 1
        ),
      ),

      SizedBox(height: 8,),

      Text(
        "vaktini alan\nuygulamları seç.",
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black,
            height: 1
        ),
       ),
      ]
    );
  }

  Widget _buildAppListItem() {

    return Container(
      decoration: BoxDecoration(

      ),
      child: Row(children: [

      ],),
    );

  }
}
