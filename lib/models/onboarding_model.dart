class OnboardingModel {
  final String title;
  final String description;
  final String badgeText;
  final String imagePath;

  const OnboardingModel({
    required this.title,
    required this.description,
    required this.badgeText,
    required this.imagePath,
  });

  static const List<OnboardingModel> items = [
    OnboardingModel(
      title: 'متابعة الحفظ والتسميع',
      description:
          'تابعوا تقدّم أبنائكم في حفظ القرآن وتسميعه،\nفأهل القرآن هم أهل الله وخاصته',
      badgeText: 'ورد القرآن الكريم',
      imagePath: 'assets/images/onboarding_1.png',
    ),
    OnboardingModel(
      title: 'متابعة الحضور',
      description:
          'احرصوا على التزام أبنائكم بدورات القرآن الكريم\nفخير الأعمال عند الله أدومها وإن قل',
      badgeText: 'الحضور والغياب',
      imagePath: 'assets/images/onboarding_2.png',
    ),
    OnboardingModel(
      title: 'تواصل دائم مع الإدارة',
      description:
          'غرس محبة القرآن في قلوب أبنائكم هي\nمسؤوليتكم، فكُلُّكم راعٍ وكلُّكُم مسؤولٌ عن رعيّته',
      badgeText: 'التواصل المستمر',
      imagePath: 'assets/images/onboarding_3.png',
    ),
  ];
}
