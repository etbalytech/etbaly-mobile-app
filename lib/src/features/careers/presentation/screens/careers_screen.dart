import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../extensions/context_extension.dart';
import '../../../../services/url_launcher_service.dart';
import '../../../../shared/app_assets.dart';
import '../../../../shared/widgets/etbaly_privacy_link.dart';
import '../../../../shared/widgets/studio_cover.dart';

part '../../data/career_roles.dart';

const _careersUrl = 'https://etba3ly-dm.com/careers';

class CareersScreen extends StatefulWidget {
  const CareersScreen({super.key});

  @override
  State<CareersScreen> createState() => _CareersScreenState();
}

class _CareersScreenState extends State<CareersScreen> {
  _JobDiscipline? _discipline;

  void _showRole(BuildContext context, _Job role) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      backgroundColor: context.etbalyColors.bgMain,
      builder: (sheet) => FractionallySizedBox(
        heightFactor: .86,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(sheet.tr('careers.roleDetails'),
                            style: Theme.of(sheet).textTheme.titleMedium)),
                    IconButton(
                        tooltip:
                            MaterialLocalizations.of(sheet).closeButtonTooltip,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(sheet)),
                  ],
                ),
              ),
              Expanded(
                  child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      children: [
                    _JobDetailCard(
                        job: role, isArabic: sheet.locale.languageCode == 'ar'),
                  ])),
              const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _ApplyButton()),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final style = Theme.of(context).textTheme;
    final isAr = context.locale.languageCode == 'ar';
    final roles = _jobs
        .where((role) => _discipline == null || role.discipline == _discipline);
    return ColoredBox(
      color: colors.bgMain,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 108),
              children: [
                StudioCover(
                  image: AppAssets.studioShoot,
                  photoAspectRatio: 3.1,
                  title: context.tr('careers.title'),
                  description: context.tr('careers.studioIntro'),
                  actions: const [_ApplyButton()],
                ),
                const SizedBox(height: 10),
                Material(
                  color: colors.bgCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: colors.borderSubtle),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
                        ? AnimationStyle.noAnimation : null,
                    leading: const Icon(Icons.design_services_outlined),
                    title: Text(context.tr('careers.studioServices')),
                    children: [
                      for (final service in const [
                        ('studioDesign', Icons.draw_outlined),
                        ('studioReels', Icons.movie_outlined),
                        ('studioStrategy', Icons.campaign_outlined),
                      ])
                        ListTile(
                          leading: Icon(service.$2, color: colors.textMuted),
                          title: Text(context.tr('careers.${service.$1}')),
                          subtitle: Text(context.tr('careers.${service.$1}Detail')),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Semantics(
                    header: true,
                    child: Text(context.tr('careers.directory'),
                        style: style.titleLarge?.copyWith(
                            color: colors.textMain,
                            fontWeight: FontWeight.w800))),
                const SizedBox(height: 4),
                Text(context.tr('careers.workplace'), style: style.bodySmall?.copyWith(color: colors.textMuted)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final group in [null, ..._JobDiscipline.values])
                      ChoiceChip(
                        label: Text(context
                            .tr('careers.disciplines.${group?.name ?? 'all'}')),
                        selected: _discipline == group,
                        onSelected: (_) => setState(() => _discipline = group),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final role in roles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: colors.bgCard,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: colors.borderSubtle)),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding:
                            const EdgeInsetsDirectional.fromSTEB(14, 5, 10, 5),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                              color: role.color.withValues(alpha: .13),
                              borderRadius: BorderRadius.circular(12)),
                          child:
                              Icon(role.icon, color: colors.textMain, size: 21),
                        ),
                        title: Text(role.title,
                            textDirection: TextDirection.ltr,
                            textAlign: isAr ? TextAlign.right : TextAlign.left,
                            locale: const Locale('en'),
                            style: style.titleSmall?.copyWith(
                                color: colors.textMain,
                                fontWeight: FontWeight.w700)),
                        subtitle: Text(context.tr('careers.workplace'),
                            style: style.bodySmall
                                ?.copyWith(color: colors.textMuted)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 15),
                        onTap: () => _showRole(context, role),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const EtbalyPrivacyLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () async {
          final result = await UrlLauncherService.instance.launch(_careersUrl);
          if (!context.mounted || result.isRight()) return;
          await showDialog<void>(
            context: context,
            builder: (dialog) => AlertDialog(
              content: SelectableText(dialog.tr('careers.openError')),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialog),
                  child:
                      Text(MaterialLocalizations.of(dialog).closeButtonLabel),
                ),
              ],
            ),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFEBD394),
          foregroundColor: const Color(0xFF281B32),
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        label: Text(context.tr('careers.apply'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _JobDetailCard extends StatelessWidget {
  const _JobDetailCard({required this.job, required this.isArabic});
  final _Job job;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final c = context.etbalyColors;
    final respAr = job.responsibilitiesAr;
    final respEn = job.responsibilitiesEn;
    final reqAr = job.requirementsAr;
    final reqEn = job.requirementsEn;
    final skills = isArabic ? job.skillsAr : job.skillsEn;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgCard,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: job.color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
              color: job.color.withValues(alpha: 0.1),
              blurRadius: 28.r,
              offset: Offset(0, 8.h)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section (job icon + title)
          Container(
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  job.color.withValues(alpha: 0.12),
                  job.color.withValues(alpha: 0.04)
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.r),
                topRight: Radius.circular(18.r),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: job.color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: job.color.withValues(alpha: 0.3)),
                  ),
                  child: Icon(job.icon, color: job.color, size: 26.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        textDirection: TextDirection.ltr,
                        textAlign: isArabic ? TextAlign.right : TextAlign.left,
                        locale: const Locale('en'),
                        style: TextStyle(
                            color: c.textMain,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (job.type.isNotEmpty)
                            _Chip(_valueLabel(job.type, isArabic),
                                Icons.work_outline_rounded, job.color),
                          _Chip(context.tr('careers.workplace'),
                              Icons.place_outlined, job.color),
                          if (job.experience.isNotEmpty)
                            _Chip(
                                _valueLabel(job.experience, isArabic),
                                Icons.star_border_rounded,
                                const Color(0xFFD4AF37)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Full desc
                Text(
                  isArabic ? job.fullAr : job.fullEn,
                  style: TextStyle(
                      color: c.textMuted, fontSize: 13.sp, height: 1.65),
                ),
                SizedBox(height: 16.h),

                // Responsibilities
                _DetailBlock(
                  icon: Icons.checklist_rounded,
                  title: isArabic ? 'المسؤوليات' : 'Responsibilities',
                  items: isArabic ? respAr : respEn,
                  color: job.color,
                ),
                SizedBox(height: 14.h),

                // Requirements
                _DetailBlock(
                  icon: Icons.star_border_rounded,
                  title: isArabic ? 'المتطلبات والخبرة' : 'Requirements',
                  items: isArabic ? reqAr : reqEn,
                  color: const Color(0xFFD4AF37),
                ),
                SizedBox(height: 14.h),

                // Skills
                Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: job.color, size: 16.sp),
                    SizedBox(width: 6.w),
                    Text(
                      isArabic ? 'المهارات المطلوبة' : 'Required skills',
                      style: TextStyle(
                          color: c.textMain,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children:
                      skills.map((s) => _SkillPill(s, job.color)).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock(
      {required this.icon,
      required this.title,
      required this.items,
      required this.color});
  final IconData icon;
  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.etbalyColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: color, size: 16.sp),
          SizedBox(width: 6.w),
          Text(title,
              style: TextStyle(
                  color: c.textMain,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w900)),
        ]),
        SizedBox(height: 8.h),
        ...items.map((item) => Padding(
              padding: EdgeInsets.only(bottom: 5.h),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: EdgeInsets.only(top: 5.h, right: 8.w, left: 8.w),
                  child: Container(
                      width: 5.w,
                      height: 5.w,
                      decoration:
                          BoxDecoration(color: color, shape: BoxShape.circle)),
                ),
                Expanded(
                    child: Text(item,
                        style: TextStyle(
                            color: c.textMuted,
                            fontSize: 12.sp,
                            height: 1.55))),
              ]),
            )),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: context.etbalyColors.textMuted, size: 13.sp),
        SizedBox(width: 4.w),
        Flexible(
            child: Text(label,
                style: TextStyle(
                    color: context.etbalyColors.textMain,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800))),
      ]),
    );
  }
}

class _SkillPill extends StatelessWidget {
  const _SkillPill(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(label,
          style: TextStyle(
              color: context.etbalyColors.textMain,
              fontSize: 11.sp,
              fontWeight: FontWeight.w800)),
    );
  }
}
