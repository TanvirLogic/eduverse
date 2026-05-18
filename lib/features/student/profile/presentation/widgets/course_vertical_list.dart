import 'package:flutter/material.dart';

class CourseVerticalList extends StatelessWidget {
  const CourseVerticalList({super.key});

  @override
  Widget build(BuildContext context) {
    final courses = [
      {"title": "Figma UI/UX Design", "date": "12 Feb 2024"},
      {"title": "UX Research Mastery", "date": "28 Jan 2024"},
    ];

    return Column(
      children: courses
          .map(
            (course) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFF3F4F6)),
                ),
                leading: Container(
                  width: 50,
                  height: 50,
                  color: Colors.blueAccent,
                ),
                title: Text(course['title']!),
                subtitle: Text("Completed on ${course['date']!}"),
              ),
            ),
          )
          .toList(),
    );
  }
}
