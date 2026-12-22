import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

class DoctorDeviceCard extends StatelessWidget {
  const DoctorDeviceCard({
    super.key,
    this.doctorName = 'Dr. Theresa Webb',
    this.experience = '7 years experienced',
    this.rating = '5.0',
    this.reviewsCount = '(2,562)',
    this.specialty = 'Cardiologist / Telemetry',
    this.role = 'Specialist',
    this.onTap,
    this.onCallPressed,
  });

  final String doctorName;
  final String experience;
  final String rating;
  final String reviewsCount;
  final String specialty;
  final String role;
  final VoidCallback? onTap;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardBackground = isDark
        ? const Color(0xFF131F2B)
        : Colors.white;
    final Color pillBackground = isDark
        ? const Color(0xFF1E2D3D)
        : const Color(0xFFF3F4F6);
    final Color primaryTextColor = isDark
        ? const Color(0xFFF9FAFB)
        : const Color(0xFF111827);
    final Color secondaryTextColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF6B7280);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFF1F5F9),
            width: 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 124,
              child: Row(
                children: <Widget>[
                  // Left: Doctor Image
                  SizedBox(
                    width: 108,
                    height: 124,
                    child: Image.asset(
                      'assets/image/doctor_webb_crop.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/image/doctor_theresa.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: pillBackground,
                          child: Icon(
                            Icons.person,
                            color: secondaryTextColor,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                doctorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.typography.heroCardTitle
                                    .copyWith(
                                      fontSize: 16,
                                      color: primaryTextColor,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                experience,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.typography.heroCardSubtitle
                                    .copyWith(
                                      fontSize: 12.5,
                                      color: secondaryTextColor,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: <Widget>[
                                  for (int i = 0; i < 5; i++)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 1.5),
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: 13,
                                        color: Color(0xFFF59E0B),
                                      ),
                                    ),
                                  const SizedBox(width: 3),
                                  Text(
                                    rating,
                                    style: context.typography.rating.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: primaryTextColor,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    reviewsCount,
                                    style: context.typography.meta.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: pillBackground,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const Icon(
                                        Icons.health_and_safety_outlined,
                                        size: 16,
                                        color: Color(0xFF0F766E),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              specialty,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.typography.badge
                                                  .copyWith(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.15,
                                                    color: primaryTextColor,
                                                  ),
                                            ),
                                            Text(
                                              role,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.typography.meta
                                                  .copyWith(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w400,
                                                    height: 1.15,
                                                    color: secondaryTextColor,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Call Button
                              InkResponse(
                                onTap: onCallPressed,
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: pillBackground,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.call,
                                    size: 14,
                                    color: primaryTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
