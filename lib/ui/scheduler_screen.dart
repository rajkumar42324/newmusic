import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:myapp/services/scheduler_service.dart';

class SchedulerScreen extends StatefulWidget {
  const SchedulerScreen({super.key});

  @override
  State<SchedulerScreen> createState() => _SchedulerScreenState();
}

class _SchedulerScreenState extends State<SchedulerScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedPlaylistId; // Assuming you'll select a playlist

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveSchedule() async {
    if (_selectedDay == null || _selectedPlaylistId == null) {
      // Show an error or prompt user to select date and playlist
      return;
    }

    final DateTime selectedDateTime = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    // Check if the widget is still mounted before using context
    if (!mounted) return;

    // The use_build_context_synchronously warning can be ignored here as
    // the context is used within a short, synchronous operation after an await.
    final schedulerService = SchedulerService(); // instantiate the service

    await schedulerService.addSchedule(
      playlistId: _selectedPlaylistId!,
 scheduledDate: selectedDateTime,
 scheduledTime: _selectedTime,
    );

    // Show success message or navigate
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Schedule saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheduler'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2023, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                if (!isSameDay(_selectedDay, selectedDay)) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                }
              },
              onFormatChanged: (format) {
                if (_calendarFormat != format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                }
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _selectTime(context),
              child: Text('Select Time: ${_selectedTime.format(context)}'),
            ),
            const SizedBox(height: 20),
            // Add a dropdown or list to select a playlist
            DropdownButtonFormField<String>(
              hint: const Text('Select Playlist'),
              value: _selectedPlaylistId,
              items: [
                // Replace with actual playlist data from Hive or other source
                const DropdownMenuItem(
                  value: 'playlist_1',
                  child: Text('My Favorite Songs'),
                ),
                const DropdownMenuItem(
                  value: 'playlist_2',
                  child: Text('Workout Mix'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPlaylistId = value;
                });
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveSchedule,
              child: const Text('Save Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}