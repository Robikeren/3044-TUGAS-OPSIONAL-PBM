import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/diary_entry.dart'; // ← pastikan ada
import '../services/diary_service.dart'; // ← pastikan ada
import '../widgets/diary_card.dart'; // ← pastikan ada
import '../widgets/mood_chip.dart'; // ← pastikan ada
import 'add_entry_screen.dart'; // ← pastikan ada
import 'detail_screen.dart'; // ← pastikan ada

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _diaryService = DiaryService();

  List<DiaryEntry> _entries = [];
  bool _isLoading = true;
  String? _selectedMood;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    try {
      List<DiaryEntry> entries;

      if (_selectedMood != null) {
        entries = await _diaryService.getEntriesByMood(_selectedMood!);
      } else if (_selectedDate != null) {
        entries = await _diaryService.getEntriesByDate(_selectedDate!);
      } else {
        entries = await _diaryService.getEntries();
      }

      setState(() => _entries = entries);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal load data: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFFFF6B6B)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedMood = null;
      });
      _loadEntries();
    }
  }

  void _clearFilter() {
    setState(() {
      _selectedMood = null;
      _selectedDate = null;
    });
    _loadEntries();
  }

  Future<void> _deleteEntry(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Momen?'),
        content: const Text('Entry ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _diaryService.deleteEntry(id);
      _loadEntries();
    }
  }

  // Grouping entries by date
  Map<String, List<DiaryEntry>> _groupByDate(List<DiaryEntry> entries) {
    final Map<String, List<DiaryEntry>> grouped = {};
    for (final entry in entries) {
      final key = DateFormat('EEEE, d MMMM yyyy').format(entry.createdAt);
      grouped.putIfAbsent(key, () => []).add(entry);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDate(_entries);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SnapDiary 📸',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black87,
              ),
            ),
            Text(
              '${_entries.length} momen tersimpan',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        actions: [
          // Filter by date
          IconButton(
            icon: Icon(
              Icons.calendar_today_rounded,
              color: _selectedDate != null
                  ? const Color(0xFFFF6B6B)
                  : Colors.black54,
            ),
            onPressed: _pickDate,
          ),
          // Clear filter
          if (_selectedMood != null || _selectedDate != null)
            IconButton(
              icon: const Icon(
                Icons.filter_alt_off_rounded,
                color: Colors.redAccent,
              ),
              onPressed: _clearFilter,
              tooltip: 'Hapus filter',
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Mood filter bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // All
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMood = null;
                        _selectedDate = null;
                      });
                      _loadEntries();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedMood == null && _selectedDate == null
                            ? const Color(0xFFFF6B6B)
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Semua',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _selectedMood == null && _selectedDate == null
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  ...moods.map((m) {
                    final label = m['label']!;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: MoodChip(
                        mood: label,
                        isSelected: _selectedMood == label,
                        onTap: () {
                          setState(() {
                            _selectedMood =
                                _selectedMood == label ? null : label;
                            _selectedDate = null;
                          });
                          _loadEntries();
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Active filter info
          if (_selectedDate != null)
            Container(
              width: double.infinity,
              color: const Color(0xFFFF6B6B).withOpacity(0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: Color(0xFFFF6B6B),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Tanggal: ${DateFormat('d MMMM yyyy').format(_selectedDate!)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFFF6B6B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadEntries,
                        color: const Color(0xFFFF6B6B),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: grouped.keys.length,
                          itemBuilder: (context, index) {
                            final dateKey = grouped.keys.elementAt(index);
                            final dayEntries = grouped[dateKey]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Date header
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 12,
                                    top: 4,
                                  ),
                                  child: Text(
                                    dateKey,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                // Grid
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.78,
                                  ),
                                  itemCount: dayEntries.length,
                                  itemBuilder: (context, i) {
                                    final entry = dayEntries[i];
                                    return DiaryCard(
                                      entry: entry,
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DetailScreen(entry: entry),
                                          ),
                                        );
                                      },
                                      onDelete: () => _deleteEntry(entry.id),
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),
                              ],
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),

      // FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEntryScreen()),
          );
          if (result == true) _loadEntries();
        },
        backgroundColor: const Color(0xFFFF6B6B),
        icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('📷', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Belum ada momen',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tombol + untuk mulai\ncatat momenmu!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
