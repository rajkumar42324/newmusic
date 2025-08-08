import 'package:hive/hive.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:flutter/material.dart'; // For TimeOfDay is fine here
import 'package:timezone/timezone.dart';
import 'package:myapp/hive_boxes.dart';

class SchedulerService {
  late Box _scheduleBox;

  Future<void> init() async {
    _scheduleBox = await Hive.openBox(HiveBoxes.playlistSchedules);
  }

  Future<void> schedulePlaylist({
    required String playlistId,
    required DateTime scheduledDate,
    required TimeOfDay scheduledTime,
  }) async {
    final now = DateTime.now().toUtc();
    final scheduledDateTimeUtc = await _convertToUtc(scheduledDate, scheduledTime);

    // Calculate initial delay
    final initialDelay = scheduledDateTimeUtc.difference(now);

    if (initialDelay.isNegative) {
      // If the scheduled time is in the past, schedule for the next day
      final nextDayScheduledDateTimeUtc = await _convertToUtc(scheduledDate.add(Duration(days: 1)), scheduledTime);
      final nextDayInitialDelay = nextDayScheduledDateTimeUtc.difference(now);
      await _registerWorkmanagerTask(playlistId, nextDayInitialDelay);
       _scheduleBox.put('schedule_$playlistId', {
        'date': scheduledDate.add(Duration(days: 1)).toIso8601String(),
        'time': '${scheduledTime.hour}:${scheduledTime.minute}',
        'utcTimestamp': nextDayScheduledDateTimeUtc.toIso8601String(),
      });
    } else {
      await _registerWorkmanagerTask(playlistId, initialDelay);
      _scheduleBox.put('schedule_$playlistId', {
        'date': scheduledDate.toIso8601String(),
        'time': '${scheduledTime.hour}:${scheduledTime.minute}',
        'utcTimestamp': scheduledDateTimeUtc.toIso8601String(),
      });
    }
  } // Added closing curly brace

  Future<DateTime> _convertToUtc(DateTime date, TimeOfDay time) async {
    final String timezone = await FlutterNativeTimezone.getLocalTimezone();
    final location = tz.getLocation(timezone);
    final scheduledDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    return location!.localToUtc(scheduledDateTime);
  }

  Future<void> addSchedule({
    required String playlistId,
    required DateTime scheduledDate,
    required TimeOfDay scheduledTime,
  }) async {
    await schedulePlaylist(playlistId: playlistId, scheduledDate: scheduledDate, scheduledTime: scheduledTime);
  }

  Future<void> _registerWorkmanagerTask(String playlistId, Duration initialDelay) async {
    await Workmanager().registerOneOffTask(
      'playlist_playback_${playlistId}_${DateTime.now().millisecondsSinceEpoch}',
      'startPlaylistPlayback',
      initialDelay: initialDelay,
      constraints: Constraints(
        networkType: NetworkType.not_required, // Corrected enum value
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      inputData: <String, dynamic>{
        'playlistId': playlistId,
      },
    );
  }

  Future<void> cancelSchedule(String playlistId) async {
    // Note: Workmanager doesn't provide a direct way to cancel based on a custom ID
    // You might need to store the task ID when registering and cancel it later if needed.
    // For this example, we will just remove the schedule from Hive.
    await _scheduleBox.delete('schedule_$playlistId');
  }

  Map<String, dynamic>? getSchedule(String playlistId) {
    return _scheduleBox.get('schedule_$playlistId');
  }

  // Placeholder method for getting scheduled playlist details.
  // Returns a list of song file paths for the scheduled playlist.
  Future<List<String>?> getScheduledPlaylist(String playlistId) async {
    return null; // Replace with actual logic
  }
}