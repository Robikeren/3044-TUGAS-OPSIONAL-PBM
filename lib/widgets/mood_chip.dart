import 'package:flutter/material.dart';

const moods = [
  {'emoji': '😊', 'label': 'Happy'},
  {'emoji': '😢', 'label': 'Sad'},
  {'emoji': '😍', 'label': 'Loved'},
  {'emoji': '😤', 'label': 'Angry'},
  {'emoji': '😴', 'label': 'Tired'},
  {'emoji': '🤩', 'label': 'Excited'},
];

class MoodChip extends StatelessWidget {
  final String mood;
  final bool isSelected;
  final VoidCallback onTap;

  const MoodChip({
    super.key,
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moodData = moods.firstWhere(
      (m) => m['label'] == mood,
      orElse: () => {'emoji': '😊', 'label': mood},
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6B6B) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF6B6B) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(moodData['emoji']!, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(
              moodData['label']!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
