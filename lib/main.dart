import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Google Calendar',
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
        ),
      ),
      home: const CalendarScreen(),
    );
  }
}

class CalendarEvent {
  final int day;
  final double topPercent;
  final double heightPercent;
  final String title;
  final String time;
  final Color color;
  final Color textColor;

  CalendarEvent({
    required this.day,
    required this.topPercent,
    required this.heightPercent,
    required this.title,
    required this.time,
    required this.color,
    required this.textColor,
  });
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedSidebarIndex = 0;

  final List<String> _weekDays = [
    "Lun",
    "Mar",
    "Mié",
    "Jue",
    "Vie",
    "Sáb",
    "Dom"
  ];

  final List<int> _dates = [5, 6, 7, 8, 9, 10, 11];

  int _todayIndex = 3;

  final List<CalendarEvent> _events = [
    CalendarEvent(
      day: 0,
      topPercent: 0.12,
      heightPercent: 0.12,
      title: "Reunión UX",
      time: "9:00",
      color: const Color(0xFFD1C4FF),
      textColor: const Color(0xFF3C3489),
    ),
    CalendarEvent(
      day: 3,
      topPercent: 0.60,
      heightPercent: 0.10,
      title: "Code Review",
      time: "14:00",
      color: const Color(0xFFB2EBF2),
      textColor: const Color(0xFF0F6E56),
    ),
  ];

  final List<IconData> _sidebarIcons = [
    Icons.calendar_view_week_rounded,
    Icons.grid_view_rounded,
    Icons.checklist_rounded,
    Icons.settings_rounded,
  ];

  String _searchText = "";

  final TextEditingController _searchController = TextEditingController();

  void _showAddEventDialog() {
    final titleController = TextEditingController();
    final timeController = TextEditingController();

    int selectedDay = 0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Nuevo Evento"),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: "Título",
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: timeController,
                      decoration: const InputDecoration(
                        labelText: "Hora (Ej: 14:30)",
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      value: selectedDay,
                      items: List.generate(
                        7,
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(_weekDays[i]),
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedDay = value!;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: "Día",
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty ||
                    timeController.text.isEmpty) {
                  return;
                }

                double top = _generateTopFromTime(timeController.text);

                setState(() {
                  _events.add(
                    CalendarEvent(
                      day: selectedDay,
                      topPercent: top,
                      heightPercent: 0.12,
                      title: titleController.text,
                      time: timeController.text,
                      color: _randomColor(),
                      textColor: Colors.black87,
                    ),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text("Agregar"),
            ),
          ],
        );
      },
    );
  }

  double _generateTopFromTime(String time) {
    try {
      final parts = time.split(":");

      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      double totalMinutes = ((hour * 60) + minute).toDouble();

      return totalMinutes / 1440;
    } catch (e) {
      return 0.3;
    }
  }

  Color _randomColor() {
    final colors = [
      const Color(0xFFD1C4FF),
      const Color(0xFFB2F2D7),
      const Color(0xFFFFD6D6),
      const Color(0xFFB2EBF2),
      const Color(0xFFFFECB3),
      const Color(0xFFC8E6C9),
    ];

    colors.shuffle();

    return colors.first;
  }

  @override
  Widget build(BuildContext context) {
    final filteredEvents = _events.where((event) {
      return event.title.toLowerCase().contains(
            _searchText.toLowerCase(),
          );
    }).toList();

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: _buildCalendar(filteredEvents),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEventDialog,
        backgroundColor: const Color(0xFF7C4DFF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 72,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFF7C4DFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(_sidebarIcons.length, (i) {
            final isActive = i == _selectedSidebarIndex;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSidebarIndex = i;
                });
              },
              child: Container(
                width: 42,
                height: 42,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFEDE7FF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _sidebarIcons[i],
                  color: isActive
                      ? const Color(0xFF7C4DFF)
                      : Colors.grey.shade600,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFECECEC)),
        ),
      ),
      child: Row(
        children: [
          const Text(
            "Google Calendar",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "Mayo 2026",
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(width: 12),
          _iconBtn(
            Icons.chevron_left_rounded,
            () {
              setState(() {
                _todayIndex =
                    (_todayIndex - 1 + 7) % 7;
              });
            },
          ),
          _iconBtn(
            Icons.chevron_right_rounded,
            () {
              setState(() {
                _todayIndex =
                    (_todayIndex + 1) % 7;
              });
            },
          ),
          const Spacer(),
          Container(
            width: 240,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchText = value;
                });
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Buscar eventos...",
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFF7C4DFF),
            child: Text(
              "C",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildCalendar(List<CalendarEvent> events) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFECECEC),
          ),
        ),
        child: Column(
          children: [
            _buildDayHeaders(),
            Expanded(
              child: _buildDayGrid(events),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayHeaders() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFECECEC)),
        ),
      ),
      child: Row(
        children: List.generate(7, (i) {
          final isToday = i == _todayIndex;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Text(
                    _weekDays[i].toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: isToday
                          ? const Color(0xFF7C4DFF)
                          : Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFF7C4DFF)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _dates[i].toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isToday
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDayGrid(List<CalendarEvent> events) {
    return Row(
      children: List.generate(7, (dayIndex) {
        return Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                right: dayIndex != 6
                    ? const BorderSide(
                        color: Color(0xFFF0F0F0),
                      )
                    : BorderSide.none,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Column(
                      children: List.generate(
                        8,
                        (_) => Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFF5F5F5),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    ...events
                        .where((e) => e.day == dayIndex)
                        .map(
                          (e) => Positioned(
                            top:
                                constraints.maxHeight *
                                    e.topPercent,
                            height:
                                constraints.maxHeight *
                                    e.heightPercent,
                            left: 4,
                            right: 4,
                            child: GestureDetector(
                              onDoubleTap: () {
                                setState(() {
                                  _events.remove(e);
                                });
                              },
                              child: _buildEventCard(e),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _buildEventCard(CalendarEvent event) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: event.color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: event.textColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            event.time,
            style: TextStyle(
              fontSize: 10,
              color: event.textColor.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}