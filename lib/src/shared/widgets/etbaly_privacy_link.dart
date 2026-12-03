import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import '../../extensions/context_extension.dart';
import '../../routing/app_routes.dart';

class EtbalyPrivacyLink extends StatelessWidget {
  const EtbalyPrivacyLink({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Center(
      child: InkWell(
        onTap: () => context.push(AppRoutes.privacy),
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user_outlined,
                  size: 15.sp, color: colors.textMuted),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  context.tr('privacy.title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textMuted,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: colors.textMuted,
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
