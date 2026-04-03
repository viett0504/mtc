import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/work_management/user_task_model.dart';
import 'package:flutter/material.dart';

class AssignedUsersCard extends StatefulWidget {
  final List<UserTaskModel> users;

  const AssignedUsersCard({super.key, required this.users});

  @override
  State<AssignedUsersCard> createState() => _AssignedUsersCardState();
}

class _AssignedUsersCardState extends State<AssignedUsersCard> {
  bool showAll = false;

  @override
  Widget build(BuildContext context) {
    final List<UserTaskModel> displayedUsers = showAll
        ? widget.users
        : widget.users.take(2).toList(); // chỉ hiện 2 người nếu chưa mở rộng

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Người được phân công',
              style: TextStyles.bodyText.copyWith(color: Colors.black)),
          const SizedBox(height: 8),
          ...displayedUsers.map(
            (user) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user.name} - ${user.jobTitle ?? '---'}',
                    style: TextStyles.bodyText.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Text(user.login ?? '---',
                      style: TextStyles.bodyText.copyWith(
                          color: Colors.black, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          if (widget.users.length > 2)
            GestureDetector(
              onTap: () => setState(() => showAll = !showAll),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: Text(
                  showAll ? 'Ẩn bớt ▲' : 'Xem thêm ▼',
                  style: const TextStyle(
                    color: Color(0xFFA13636),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
