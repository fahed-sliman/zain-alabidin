import 'package:equatable/equatable.dart';
import '../core/constants/app_assets.dart';

class OnboardingModel extends Equatable {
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

  factory OnboardingModel.fromJson(Map<String, dynamic> json) {
    return OnboardingModel(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      badgeText: json['badge_text'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'badge_text': badgeText,
      'image_path': imagePath,
    };
  }

  @override
  List<Object?> get props => [title, description, badgeText, imagePath];

  static const List<OnboardingModel> items = [
    OnboardingModel(
      title: 'متابعة الحفظ والتسميع',
      description:
          'تابعوا تقدّم أبنائكم في حفظ القرآن وتسميعه،\nفأهل القرآن هم أهل الله وخاصته',
      badgeText: 'ورد القرآن الكريم',
      imagePath: AppAssets.onboarding1,
    ),
    OnboardingModel(
      title: 'متابعة الحضور',
      description:
          'احرصوا على التزام أبنائكم بدورات القرآن الكريم\nفخير الأعمال عند الله أدومها وإن قل',
      badgeText: 'الحضور والغياب',
      imagePath: AppAssets.onboarding2,
    ),
    OnboardingModel(
      title: 'تواصل دائم مع الإدارة',
      description:
          'غرس محبة القرآن في قلوب أبنائكم هي\nمسؤوليتكم، فكُلُّكم راعٍ وكلُّكُم مسؤولٌ عن رعيّته',
      badgeText: 'التواصل المستمر',
      imagePath: AppAssets.onboarding3,
    ),
  ];
}
