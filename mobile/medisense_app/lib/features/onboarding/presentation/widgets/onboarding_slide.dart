class OnboardingSlide {
  const OnboardingSlide({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String title;
  final String subtitle;
}

const List<OnboardingSlide> onboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    image: 'assets/image/onboarding1.png',
    title: 'Kesehatan Anda,\nPrioritas Utama Kami',
    subtitle:
        'Pantau tanda vital, ritme jantung, dan saturasi oksigen real-time '
        'langsung dari biosensor IoT cerdas.',
  ),
  OnboardingSlide(
    image: 'assets/image/onboarding2.png',
    title: 'Semua Data Vital,\nDalam Satu Layar',
    subtitle:
        'Lihat denyut jantung, SpO2, suhu tubuh, dan ritme ECG dari perangkat '
        'Anda kapan saja.',
  ),
  OnboardingSlide(
    image: 'assets/image/onboarding3.png',
    title: 'Peringatan Dini,\nTenang Sepanjang Hari',
    subtitle:
        'Terima notifikasi saat nilai vital melewati batas yang Anda atur '
        'sendiri.',
  ),
];
