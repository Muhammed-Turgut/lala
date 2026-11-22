import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';

class ParentLearnView extends StatelessWidget {
  const ParentLearnView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Container();
  }
}
