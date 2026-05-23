import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../global/core/constants/images/images.dart';
import '../../../../../global/core/constants/text/text_color.dart';

/// Metrics bar showing video count, course count, and location.
class MentorMetricsBar extends StatelessWidget {
  final int videoCount;
  final int courseCount;
  final String? location;

  const MentorMetricsBar({
    super.key,
    required this.videoCount,
    required this.courseCount,
    this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          Images.video_icon,
          width: 16,
          height: 16,
          colorFilter: const ColorFilter.mode(
            Color(0xFF2563EB),
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$videoCount Video',
          style: const TextStyle(
            fontSize: 12,
            color: TextColor.primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 14),
        SvgPicture.asset(
          Images.book_icon,
          width: 16,
          height: 16,
          colorFilter: const ColorFilter.mode(
            Color(0xFF2563EB),
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$courseCount Course',
          style: const TextStyle(
            fontSize: 12,
            color: TextColor.primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (location != null && location!.isNotEmpty) ...[
          const SizedBox(width: 14),
          SvgPicture.asset(
            Images.location,
            width: 16,
            height: 16,
            colorFilter: const ColorFilter.mode(
              Color(0xFF2563EB),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            location!,
            style: const TextStyle(
              fontSize: 12,
              color: TextColor.primaryTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }
}
