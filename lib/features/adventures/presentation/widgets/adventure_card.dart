import 'package:flutter/material.dart';

// Adventure Card Widget
class AdventureCard extends StatelessWidget {
  final String title;
  final String description;
  final String validityPeriod;
  final int flagsCollected;
  final int totalFlags;
  final String status; // 'not_started', 'in_progress', 'completed'
  final VoidCallback? onTap;

// Adventure Card Constructor
  const AdventureCard({
    super.key,
    required this.title,
    required this.description,
    required this.validityPeriod,
    required this.flagsCollected,
    required this.totalFlags,
    required this.status,
    this.onTap,
  });
// Adventure Card UI
  @override
  Widget build(BuildContext context) {
    //this is for the gesture detector
    return GestureDetector(
      onTap: onTap,
      //this is for the container of the adventure card
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _getcontainercolor(), // Beige/cream background
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        //this is for the column of the adventure card
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Status Badge
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getStatusText(),
                      style: TextStyle(
                        fontSize: 14,
                        color: _getStatusColor(), // THIS LINE aVINISH
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[800],
                height: 1,
              ),
            ),
            const SizedBox(height: 12),
            // Bottom Row: Validity and Flags
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Validity Period
                Text(
                  'Valid: $validityPeriod',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Flags Captured
                Text(
                  '$flagsCollected / $totalFlags flags captured',
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
//this is for the color of the dot in front of the status
  Color _getStatusColor() {
    switch (status) {
      case 'not_started':
        return Colors.grey[500]!;
      case 'in_progress':
        return Colors.blue; // Yellow
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

    Color _getcontainercolor() {
    switch (status) {
      case 'not_started':
        return  const Color(0xffFEF4DC);
      case 'in_progress':
        return const Color(0xffFEF4DC); // Yellow
      case 'completed':
        return const Color(0xffFEF4DC);
      default:
        return Colors.grey;
    }
  }
//this is for the text of the status
  String _getStatusText() {
    switch (status) {
      case 'not_started':
        return 'Not Started';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      default:
        return '';
    }
  }
}
