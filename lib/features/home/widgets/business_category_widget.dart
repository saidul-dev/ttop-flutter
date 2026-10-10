import 'package:flutter/material.dart';

class BusinessCategoryWidget extends StatelessWidget {
  final String name;
  final IconData icon;
  final VoidCallback onTap;

  const BusinessCategoryWidget({
    Key? key,
    required this.name,
    required this.icon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        // side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.50)),
      ),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: Theme.of(context).primaryColor),
              const SizedBox(height: 8), // Adjust spacing
              Text(name,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black),
                maxLines: 3, overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
