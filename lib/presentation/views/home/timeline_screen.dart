import 'package:flutter/material.dart';


class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  TimelineScreenState createState() => TimelineScreenState();
}

class TimelineScreenState extends State<TimelineScreen> with TickerProviderStateMixin {
  late AnimationController _filterController;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _filterController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _filterController.forward();
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8F9FA), Color(0xFFFFFFFF)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header with filters
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Journey',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D3748),
                      fontFamily: 'DM Sans',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All your voice entries in chronological order',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontFamily: 'DM Sans',
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildFilterChips(),
                ],
              ),
            ),

            // Timeline list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 10,
                itemBuilder: (context, index) {
                  return _buildTimelineEntry(index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Happy', 'Sad', 'Anxious', 'Peaceful', 'Excited'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 12),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                filter,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF7CA498),
                ),
              ),
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF7CA498),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF7CA498) : Colors.grey[300]!,
                ),
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTimelineEntry(int index) {
    final entries = [
      {'mood': '😊', 'title': 'Amazing day at the beach', 'date': 'Today, 3:45 PM', 'duration': '2:34', 'color': const Color(0xFF66BB6A), 'content': 'Had such a wonderful time with friends...'},
      {'mood': '😔', 'title': 'Struggling with work stress', 'date': 'Yesterday, 8:20 PM', 'duration': '4:12', 'color': const Color(0xFF42A5F5), 'content': 'Feeling overwhelmed with deadlines...'},
      {'mood': '😌', 'title': 'Peaceful morning meditation', 'date': '2 days ago, 7:00 AM', 'duration': '1:45', 'color': const Color(0xFFAB47BC), 'content': 'Started my day with mindfulness...'},
      {'mood': '😰', 'title': 'Anxiety about presentation', 'date': '3 days ago, 11:30 AM', 'duration': '3:22', 'color': const Color(0xFFFF7043), 'content': 'Really nervous about tomorrow...'},
      {'mood': '🥳', 'title': 'Celebration with family', 'date': '4 days ago, 6:15 PM', 'duration': '2:58', 'color': const Color(0xFFFFA726), 'content': 'Such a joyful evening celebrating...'},
    ];

    final entry = entries[index % entries.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: entry['color'] as Color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              if (index < 9)
                Container(
                  width: 2,
                  height: 60,
                  color: Colors.grey[200],
                  margin: const EdgeInsets.symmetric(vertical: 8),
                ),
            ],
          ),

          const SizedBox(width: 16),

          // Entry card
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: (entry['color'] as Color).withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (entry['color'] as Color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            entry['mood'] as String,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry['title'] as String,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                                fontFamily: 'DM Sans',
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry['date'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                                fontFamily: 'DM Sans',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (entry['color'] as Color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_arrow,
                              size: 12,
                              color: entry['color'] as Color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              entry['duration'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: entry['color'] as Color,
                                fontFamily: 'DM Sans',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    entry['content'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontFamily: 'DM Sans',
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildActionButton(Icons.play_arrow, 'Play', entry['color'] as Color),
                      const SizedBox(width: 12),
                      _buildActionButton(Icons.share_outlined, 'Share', Colors.grey[400]!),
                      const Spacer(),
                      Icon(Icons.more_horiz, color: Colors.grey[400], size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
                fontFamily: 'DM Sans',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
