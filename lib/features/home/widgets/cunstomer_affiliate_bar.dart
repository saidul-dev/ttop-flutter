import 'package:flutter/material.dart';

class CunstomerAffiliateBar extends StatelessWidget {
  final VoidCallback onCustomerTap;
  final VoidCallback onAffiliateTap;

  const CunstomerAffiliateBar({
    Key? key,
    required this.onCustomerTap,
    required this.onAffiliateTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Customer button
          Expanded(
            child: InkWell(
              onTap: onCustomerTap,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white, // White background for Customer
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  "কাস্টমার", // Customer in Bangla
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          // Affiliate button
          Expanded(
            child: InkWell(
              onTap: onAffiliateTap,
              child: Container(
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock, // Lock icon for Affiliate
                      size: 18,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8),

                    Text(
                      "অ্যাফিলিয়েট", // Affiliate in Bangla
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
