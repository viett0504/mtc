import 'package:flutter/material.dart';

class SearchNotFoundWidget extends StatelessWidget {
  final String message;

  const SearchNotFoundWidget({
    super.key,
    this.message = 'Không tìm thấy công việc liên quan',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Image.asset(
            "assets/images/Search.png",
            width: 120,
            height: 120,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 30),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
