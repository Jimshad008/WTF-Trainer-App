import 'package:flutter/material.dart';

class RoleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String role;
  final String name;
  final List<Widget>? actions;

  const RoleAppBar({
    Key? key,
    required this.title,
    required this.role,
    required this.name,
    this.actions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18)),
          Text(
            '$role • $name',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white70),
          ),
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
