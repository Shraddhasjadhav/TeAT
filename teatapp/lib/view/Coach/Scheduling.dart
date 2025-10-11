import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SessionSchedulingScreen extends StatefulWidget {
  const SessionSchedulingScreen({super.key});

  @override
  State<SessionSchedulingScreen> createState() =>
      _SessionSchedulingScreenState();
}

class _SessionSchedulingScreenState extends State<SessionSchedulingScreen> {
  DateTime _focusedDate = DateTime.now();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = _focusedDate;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(children: [_buildHeader(), _buildSessionList()]),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 50, right: 20, left: 20, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromRGBO(38, 1, 243, 1),
            Color.fromRGBO(23, 1, 223, 1),
            Color.fromRGBO(136, 2, 224, 1),
            Color.fromRGBO(231, 3, 220, 0.702),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(Icons.arrow_back),
              const Text(
                'Session Scheduling',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              _buildIconButton(Icons.add),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(
                Icons.chevron_left,
                onPressed: _goToPreviousWeek,
              ),
              Text(
                DateFormat('MMMM yyyy').format(_focusedDate),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              _buildIconButton(Icons.chevron_right, onPressed: _goToNextWeek),
            ],
          ),
          const SizedBox(height: 20),
          _buildWeekCalendar(),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar() {
    List<Widget> dayWidgets = [];
    DateTime startOfWeek = _focusedDate.subtract(
      Duration(days: _focusedDate.weekday % 7),
    );

    for (int i = 0; i < 7; i++) {
      DateTime currentDate = startOfWeek.add(Duration(days: i));
      bool isSelected =
          _selectedDate != null &&
          currentDate.day == _selectedDate!.day &&
          currentDate.month == _selectedDate!.month &&
          currentDate.year == _selectedDate!.year;

      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = currentDate;
            });
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('E').format(currentDate).substring(0, 3),
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.deepPurple : Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('d').format(currentDate),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.deepPurple : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: dayWidgets,
    );
  }

  Widget _buildSessionList() {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 7,
        itemBuilder: (context, index) {
          DateTime startOfWeek = _focusedDate.subtract(
            Duration(days: _focusedDate.weekday % 7),
          );
          DateTime cardDate = startOfWeek.add(Duration(days: index));
          return _buildSessionCard(DateFormat('EEEE, MMM d').format(cardDate));
        },
      ),
    );
  }

  Widget _buildSessionCard(String title) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, color: Colors.grey[600]),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 40, color: Colors.grey[400]),
                  const SizedBox(height: 10),
                  Text(
                    'No sessions scheduled',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, {VoidCallback? onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  void _goToPreviousWeek() {
    setState(() {
      _focusedDate = _focusedDate.subtract(const Duration(days: 7));
    });
  }

  void _goToNextWeek() {
    setState(() {
      _focusedDate = _focusedDate.add(const Duration(days: 7));
    });
  }
}
