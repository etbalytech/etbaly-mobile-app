part of '../presentation/screens/careers_screen.dart';

enum _JobDiscipline { creative, tech, business }

class _Job {
  const _Job({
    required this.title,
    required this.discipline,
    this.type = 'دوام كامل',
    required this.experience,
    required this.icon,
    required this.color,
    required this.fullAr,
    required this.fullEn,
    required this.responsibilitiesAr,
    required this.responsibilitiesEn,
    required this.requirementsAr,
    required this.requirementsEn,
    required this.skillsAr,
    required this.skillsEn,
  });

  final String title;
  final _JobDiscipline discipline;
  final String type;
  final String experience;
  final IconData icon;
  final Color color;
  final String fullAr;
  final String fullEn;
  final List<String> responsibilitiesAr;
  final List<String> responsibilitiesEn;
  final List<String> requirementsAr;
  final List<String> requirementsEn;
  final List<String> skillsAr;
  final List<String> skillsEn;
}

/// Arabic value → English label, for the job chips (type / location / experience).
const _valuesEn = <String, String>{
  'دوام كامل': 'Full time',
  'أقل من سنة': 'Less than a year',
  'سنة': '1 year',
  'أكثر من خمس سنين': 'More than 5 years',
};

String _valueLabel(String ar, bool isAr) => isAr ? ar : (_valuesEn[ar] ?? ar);

// Role titles match the options on the recruitment website.
const _jobs = <_Job>[
  _Job(
    title: 'CEO',
    discipline: _JobDiscipline.business,
    experience: 'أكثر من خمس سنين',
    icon: Icons.manage_accounts_rounded,
    color: Color(0xFF6F3FF5),
    fullAr:
        'قدّم على دور قيادي يركز على وضع الاستراتيجية، توجيه الفريق، متابعة التشغيل، ودفع نمو الشركة.',
    fullEn:
        'Apply for a leadership role focused on strategy, team direction, operations, and business growth.',
    responsibilitiesAr: [
      'قيادة الفريق وتوجيهه',
      'وضع الخطط الاستراتيجية',
      'متابعة الأداء والنمو'
    ],
    responsibilitiesEn: ['Leadership', 'Strategic planning', 'Team management'],
    requirementsAr: [
      'قدرة عالية على تحمل المسؤولية',
      'خبرة في الإدارة وقيادة الفرق'
    ],
    requirementsEn: ['Strong ownership mindset', 'Management experience'],
    skillsAr: ['قيادة', 'استراتيجية', 'تواصل'],
    skillsEn: ['Leadership', 'Strategy', 'Communication'],
  ),
  _Job(
    title: 'Account Manager',
    discipline: _JobDiscipline.business,
    experience: 'سنة',
    icon: Icons.handshake_rounded,
    color: Color(0xFF22C55E),
    fullAr:
        'قدّم على وظيفة إدارة حسابات تركز على التواصل مع العملاء، متابعة الحملات، وضمان تسليم العمل بسلاسة.',
    fullEn:
        'Apply for an account management role focused on client communication, campaign follow-up, and smooth delivery.',
    responsibilitiesAr: [
      'التواصل المستمر مع العملاء',
      'متابعة حسابات العملاء',
      'تنسيق تنفيذ الحملات'
    ],
    responsibilitiesEn: [
      'Client communication',
      'Account follow-up',
      'Campaign coordination'
    ],
    requirementsAr: ['مهارات تواصل قوية', 'قدرة على التنظيم والمتابعة الدقيقة'],
    requirementsEn: [
      'Good communication skills',
      'Organized follow-up mindset'
    ],
    skillsAr: ['إدارة حسابات', 'تواصل', 'متابعة'],
    skillsEn: ['Account management', 'Communication', 'Follow-up'],
  ),
  _Job(
    title: 'Assistant Account Manager',
    discipline: _JobDiscipline.business,
    experience: 'سنة',
    icon: Icons.group_rounded,
    color: Color(0xFF14B8A6),
    fullAr:
        'ساعد الأكونت مانيجر في تنظيم طلبات العملاء، متابعة الحملات، وتنسيق التسليم مع الفريق.',
    fullEn:
        'Support the account manager by organizing client requests, following up on campaigns, and coordinating delivery with the team.',
    responsibilitiesAr: [
      'متابعة العملاء',
      'تنظيم بيانات وطلبات الحسابات',
      'التنسيق مع فريق التنفيذ'
    ],
    responsibilitiesEn: [
      'Client follow-up',
      'Organizing account details',
      'Team coordination'
    ],
    requirementsAr: ['مهارات تواصل جيدة', 'الدقة والتنظيم في المتابعة'],
    requirementsEn: [
      'Good communication skills',
      'Attention to detail and organized follow-up'
    ],
    skillsAr: ['تواصل', 'تنظيم', 'متابعة'],
    skillsEn: ['Communication', 'Organization', 'Follow-up'],
  ),
  _Job(
    title: 'Web Developer',
    discipline: _JobDiscipline.tech,
    experience: 'سنة',
    icon: Icons.code_rounded,
    color: Color(0xFF0EA5E9),
    fullAr:
        'قدّم على وظيفة تطوير ويب تركز على بناء مواقع متجاوبة، تحسين الأداء، وكتابة كود منظم وسهل الصيانة.',
    fullEn:
        'Apply for a web development role focused on responsive websites, performance, and maintainable code.',
    responsibilitiesAr: [
      'تطوير صفحات ومواقع ويب',
      'تنفيذ واجهات أمامية متجاوبة',
      'تحسين الأداء وإصلاح المشاكل'
    ],
    responsibilitiesEn: [
      'Website development',
      'Frontend implementation',
      'Performance fixes'
    ],
    requirementsAr: [
      'معرفة جيدة بـ HTML وCSS وJavaScript',
      'خبرة في التصميم المتجاوب'
    ],
    requirementsEn: [
      'HTML, CSS, JavaScript knowledge',
      'Responsive design experience'
    ],
    skillsAr: ['HTML', 'CSS', 'JavaScript'],
    skillsEn: ['HTML', 'CSS', 'JavaScript'],
  ),
  _Job(
    title: 'Sales',
    discipline: _JobDiscipline.business,
    experience: 'أقل من سنة',
    icon: Icons.trending_up_rounded,
    color: Color(0xFF22C55E),
    fullAr:
        'تأهيل العملاء وشرح الخدمات ومتابعة العروض والاعتراضات حتى إتمام التعاقد.',
    fullEn:
        'Own lead qualification, service presentation, follow-up, objections, and closing.',
    responsibilitiesAr: [
      'تأهيل العملاء المحتملين',
      'شرح الخدمات والأسعار',
      'المتابعة وإتمام التعاقد'
    ],
    responsibilitiesEn: [
      'Qualify leads',
      'Present services',
      'Follow up and close'
    ],
    requirementsAr: [
      'مهارات تواصل قوية',
      'التزام بالمتابعة',
      'القدرة على تحقيق الأهداف'
    ],
    requirementsEn: [
      'Strong communication',
      'Consistent follow-up',
      'Target ownership'
    ],
    skillsAr: ['مبيعات', 'تفاوض', 'إغلاق الصفقات'],
    skillsEn: ['Sales', 'Negotiation', 'Closing'],
  ),
  _Job(
    title: 'Moderator',
    discipline: _JobDiscipline.business,
    experience: 'أقل من سنة',
    icon: Icons.forum_rounded,
    color: Color(0xFF8B5CF6),
    fullAr:
        'متابعة الرسائل والتعليقات وتأهيل العملاء وتسجيل الفرص وتصعيد الشكاوى المهمة.',
    fullEn:
        'Handle brand inboxes, qualify conversations, track leads, and escalate complaints.',
    responsibilitiesAr: [
      'الرد على الرسائل والتعليقات',
      'تأهيل المحادثات',
      'تسجيل المشكلات وتصعيدها'
    ],
    responsibilitiesEn: [
      'Reply to messages',
      'Qualify conversations',
      'Track and escalate issues'
    ],
    requirementsAr: ['كتابة سليمة', 'سرعة في الرد', 'الالتزام بالشفتات'],
    requirementsEn: ['Accurate writing', 'Fast response', 'Shift commitment'],
    skillsAr: ['مودريشن', 'خدمة عملاء', 'متابعة'],
    skillsEn: ['Moderation', 'Customer service', 'Follow-up'],
  ),
  _Job(
    title: 'Mobile App Developer',
    discipline: _JobDiscipline.tech,
    experience: 'سنة',
    icon: Icons.phone_android_rounded,
    color: Color(0xFFF59E0B),
    fullAr:
        'قدّم على وظيفة تطوير تطبيقات موبايل تركز على واجهات واضحة، خصائص مستقرة، وتجربة استخدام سلسة.',
    fullEn:
        'Apply for a mobile app role focused on clean app interfaces, stable features, and smooth user flows.',
    responsibilitiesAr: [
      'تطوير تطبيقات موبايل',
      'تنفيذ واجهات المستخدم',
      'إصلاح الأخطاء وتحسين التجربة'
    ],
    responsibilitiesEn: [
      'Mobile development',
      'UI implementation',
      'Bug fixing'
    ],
    requirementsAr: [
      'خبرة في تطوير تطبيقات الموبايل',
      'قدرة جيدة على حل المشاكل'
    ],
    requirementsEn: [
      'Mobile app development experience',
      'Good problem solving'
    ],
    skillsAr: ['تطبيقات موبايل', 'واجهات مستخدم', 'APIs'],
    skillsEn: ['Mobile apps', 'UI', 'APIs'],
  ),
  _Job(
    title: 'UGC Creator & Editor',
    discipline: _JobDiscipline.creative,
    type: '',
    experience: '',
    icon: Icons.movie_creation_outlined,
    color: Color(0xFFA855F7),
    fullAr:
        'حوّل فكرة الإعلان إلى سيناريو ولقطات منتج، ثم صمّم الجرافيك ونفّذ المونتاج حتى تسليم النسخة النهائية.',
    fullEn:
        'Take a product brief from the first storyboard through filming, graphics and the final edit.',
    responsibilitiesAr: [
      'كتابة فكرة الفيديو وتصوير المنتج',
      'تصميم جرافيك الحملة',
      'مونتاج نسخة مناسبة لكل منصة'
    ],
    responsibilitiesEn: [
      'Plan and shoot UGC videos',
      'Design campaign graphics',
      'Edit platform-specific versions'
    ],
    requirementsAr: [
      'مهارات في التصميم ومونتاج الفيديو',
      'القدرة على عرض المنتج أمام الكاميرا'
    ],
    requirementsEn: [
      'Creative design and video editing skills',
      'Ability to demonstrate a product on camera'
    ],
    skillsAr: ['UGC', 'جرافيك', 'مونتاج'],
    skillsEn: ['UGC', 'Graphic design', 'Video editing'],
  ),
  _Job(
    title: 'Graphic Designer & Video Editor',
    discipline: _JobDiscipline.creative,
    experience: 'سنة',
    icon: Icons.movie_creation_rounded,
    color: Color(0xFFD946EF),
    fullAr:
        'قدّم على وظيفة إبداعية تجمع بين تصميم الجرافيك، مونتاج الفيديو، وتجهيز محتوى السوشيال ميديا.',
    fullEn:
        'Apply for a creative role covering graphic design, video editing, and social media content.',
    responsibilitiesAr: [
      'تصميم المواد البصرية',
      'مونتاج الفيديوهات',
      'تجهيز محتوى الحملات'
    ],
    responsibilitiesEn: [
      'Design assets',
      'Edit videos',
      'Prepare campaign visuals'
    ],
    requirementsAr: [
      'بورتفوليو تصميم ومونتاج',
      'خبرة في أدوات Adobe للتصميم والمونتاج'
    ],
    requirementsEn: ['Design and editing portfolio', 'Adobe tools experience'],
    skillsAr: ['تصميم', 'مونتاج فيديو', 'سوشيال ميديا'],
    skillsEn: ['Design', 'Video editing', 'Social media'],
  ),
  _Job(
    title: 'Sales & Moderator',
    discipline: _JobDiscipline.business,
    experience: 'أقل من سنة',
    icon: Icons.chat_rounded,
    color: Color(0xFF14B8A6),
    fullAr:
        'قدّم على وظيفة تركز على محادثات البيع، متابعة العملاء، وإدارة التعليقات والرسائل على السوشيال ميديا.',
    fullEn:
        'Apply for a role focused on sales conversations, customer follow-up, and social media moderation.',
    responsibilitiesAr: [
      'الرد على العملاء',
      'متابعة فرص البيع',
      'إدارة التعليقات والرسائل'
    ],
    responsibilitiesEn: [
      'Reply to customers',
      'Follow sales leads',
      'Moderate comments and messages'
    ],
    requirementsAr: ['مهارات تواصل جيدة', 'سرعة في الرد والمتابعة'],
    requirementsEn: ['Good communication', 'Fast response and follow-up'],
    skillsAr: ['مبيعات', 'مودريشن', 'خدمة عملاء'],
    skillsEn: ['Sales', 'Moderation', 'Customer care'],
  ),
  _Job(
    title: 'Videographer & Content Creator',
    discipline: _JobDiscipline.creative,
    experience: 'سنة',
    icon: Icons.videocam_rounded,
    color: Color(0xFFF97316),
    fullAr:
        'تطوير الأفكار والهوكات والسكريبتات وتجهيز التصوير وتنفيذ الريلز والإعلانات ومحتوى UGC.',
    fullEn:
        'Develop ideas, hooks, and scripts, prepare shoots, and capture reels, ads, and UGC content.',
    responsibilitiesAr: [
      'ابتكار أفكار الفيديو',
      'تنفيذ جلسات التصوير',
      'تنظيم وتسليم الخامات'
    ],
    responsibilitiesEn: [
      'Develop video concepts',
      'Execute shoots',
      'Organize and deliver footage'
    ],
    requirementsAr: [
      'خبرة في تصوير الفيديو',
      'فهم المحتوى القصير',
      'حس بصري قوي'
    ],
    requirementsEn: [
      'Videography experience',
      'Short-form content knowledge',
      'Strong visual sense'
    ],
    skillsAr: ['تصوير فيديو', 'صناعة محتوى', 'كتابة سكريبت'],
    skillsEn: ['Videography', 'Content creation', 'Scriptwriting'],
  ),
  _Job(
    title: 'Social Media Specialist',
    discipline: _JobDiscipline.creative,
    experience: 'سنة',
    icon: Icons.tag_rounded,
    color: Color(0xFF06B6D4),
    fullAr:
        'قدّم على وظيفة سوشيال ميديا تركز على تخطيط المحتوى، النشر، التقارير، وتحسين نمو الحسابات.',
    fullEn:
        'Apply for a social media role focused on content planning, publishing, reporting, and account growth.',
    responsibilitiesAr: [
      'تخطيط المحتوى',
      'تنظيم النشر',
      'إعداد التقارير ومتابعة الأداء'
    ],
    responsibilitiesEn: ['Content planning', 'Publishing', 'Reports'],
    requirementsAr: [
      'معرفة جيدة بمنصات السوشيال ميديا',
      'حس قوي في صناعة المحتوى'
    ],
    requirementsEn: ['Social media knowledge', 'Content sense'],
    skillsAr: ['محتوى', 'تخطيط', 'تحليل أداء'],
    skillsEn: ['Content', 'Planning', 'Analytics'],
  ),
  _Job(
    title: 'Media Buyer',
    discipline: _JobDiscipline.creative,
    experience: 'سنة',
    icon: Icons.gps_fixed_rounded,
    color: Color(0xFFF97316),
    fullAr:
        'قدّم على وظيفة ميديا باير تركز على دراسة السوق، إعداد الاستراتيجية، اختبار الحملات وتحسينها وتوسيعها، وقياس النتائج عبر Meta وTikTok وGoogle.',
    fullEn:
        'Apply for a media buying role focused on research, campaign strategy, testing, optimization, scaling, and measurable performance across Meta, TikTok, and Google.',
    responsibilitiesAr: [
      'إعداد استراتيجيات شراء إعلاني متكاملة',
      'إطلاق الحملات المدفوعة وتحسينها وتوسيعها',
      'تحليل الأداء وإعداد تقارير واضحة'
    ],
    responsibilitiesEn: [
      'Build media buying strategies',
      'Launch and optimize paid campaigns',
      'Analyze performance and prepare reports'
    ],
    requirementsAr: [
      'خبرة عملية في إدارة الإعلانات المدفوعة',
      'فهم قوي لمؤشرات CTR وCPC وCPA وROAS',
      'القدرة على دراسة الجمهور والمنافسين'
    ],
    requirementsEn: [
      'Hands-on paid ads experience',
      'Strong understanding of CTR, CPC, CPA, and ROAS',
      'Ability to research audiences and competitors'
    ],
    skillsAr: [
      'إعلانات Meta',
      'إعلانات TikTok',
      'إعلانات Google',
      'تحليل البيانات'
    ],
    skillsEn: ['Meta Ads', 'TikTok Ads', 'Google Ads', 'Analytics'],
  ),
  _Job(
    title: 'PR - Public Relations',
    discipline: _JobDiscipline.business,
    experience: 'سنة',
    icon: Icons.campaign_rounded,
    color: Color(0xFFA855F7),
    fullAr:
        'قدّم على وظيفة علاقات عامة تركز على التواصل الاحترافي، متابعة فرص التعاون، وتمثيل الشركة بصورة قوية أمام الجهات الخارجية.',
    fullEn:
        'Apply for a public relations role focused on professional outreach, partnership follow-up, and clear communication with external contacts.',
    responsibilitiesAr: [
      'التواصل مع جهات خارجية باحتراف',
      'متابعة فرص التعاون',
      'تنسيق الاجتماعات والردود الرسمية'
    ],
    responsibilitiesEn: [
      'Professional outreach',
      'Partnership follow-up',
      'Meeting coordination'
    ],
    requirementsAr: [
      'مهارات تواصل ممتازة',
      'قدرة قوية على المتابعة',
      'كتابة رسائل رسمية باحتراف'
    ],
    requirementsEn: [
      'Excellent communication',
      'Strong follow-up',
      'Professional writing'
    ],
    skillsAr: ['علاقات عامة', 'تواصل', 'متابعة'],
    skillsEn: ['Public relations', 'Communication', 'Follow-up'],
  ),
  _Job(
    title: 'Hospitality & Services Officer',
    discipline: _JobDiscipline.business,
    experience: 'أقل من سنة',
    icon: Icons.room_service_rounded,
    color: Color(0xFFD4AF37),
    fullAr:
        'وظيفة خدمات وضيافة مسؤولة عن تجهيز مقر العمل يوميًا، متابعة النظافة والترتيب، تجهيز المشروبات والضيافة، متابعة المستلزمات، واستقبال الزوار بصورة لائقة.',
    fullEn:
        'A workplace services role responsible for daily hospitality, office organization, cleanliness follow-up, supplies, and welcoming visitors professionally.',
    responsibilitiesAr: [
      'تجهيز الضيافة والمشروبات للموظفين والزوار',
      'الحفاظ على نظافة وترتيب أماكن العمل والاجتماعات',
      'متابعة مستلزمات الضيافة والنظافة والإبلاغ عن النواقص',
      'دعم احتياجات الخدمات اليومية داخل مقر العمل',
    ],
    responsibilitiesEn: [
      'Prepare hospitality for employees and visitors',
      'Keep work and meeting areas clean and organized',
      'Monitor hospitality and cleaning supplies',
      'Support daily workplace service needs',
    ],
    requirementsAr: [
      'الأمانة والاهتمام بالنظافة والالتزام بالمواعيد',
      'حسن التعامل والمظهر اللائق',
      'القدرة على العمل بدوام كامل من مقر الشركة في الإسكندرية',
    ],
    requirementsEn: [
      'Reliability, cleanliness, and punctuality',
      'Professional and respectful communication',
      'Ability to work full-time from Alexandria',
    ],
    skillsAr: ['ضيافة', 'تنظيم', 'نظافة', 'التزام'],
    skillsEn: ['Hospitality', 'Organization', 'Cleanliness', 'Commitment'],
  ),
];
