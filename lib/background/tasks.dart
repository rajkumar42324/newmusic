import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:workmanager/workmanager.dart';

import 'package:myapp/services/audio_player_service.dart';
import 'package:myapp/services/scheduler_service.dart';

@pragma(
    'vm:entry-point') // Mandatory if the App is obfuscated or optimized by flutter build --obfuscate, --split-debug-info.
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {    final playlistId = inputData?['playlistId'] as String?;
      if (playlistId == null) {
        debugPrint("Workmanager task received null playlistId.");
        return Future.value(true);
      }

      debugPrint("Executing Workmanager task for playlist: $playlistId");

      // Initialize audio_service in the background
      await AudioService.init(
        builder: () => AudioPlayerService(),
        config: const AudioServiceConfig(
          androidNotificationOngoing: true,
          androidNotificationChannelId: 'com.example.myapp.channel.audio',
          androidNotificationChannelName: 'Audio Playback',
          androidNotificationIcon: 'drawable/ic_stat_music_note',
          androidShowNotificationBadge: true,
          androidStopForegroundOnPause: true,        ),      );

      // Get the scheduled playlist from Hive (assuming SchedulerService handles retrieval)
      final schedulerService = SchedulerService(); // Re-initialize for background isolate
      final playlist = await schedulerService.getScheduledPlaylist(playlistId);

      if (playlist != null && playlist.isNotEmpty) {
        // Start playback via AudioService
        // You would typically pass the playlist to the AudioPlayerService here
      }

      // Re-schedule the task for the next occurrence if needed (depends on your scheduling logic)
      // This example assumes a one-off task, so re-scheduling is not needed here.
      // If you need recurring schedules, implement that logic in SchedulerService
      // and call Workmanager().registerOneOffTask again from here with the next schedule time.

    debugPrint("Workmanager task completed.");    return Future.value(true); // Indicate successful completion, even if playback failed
  });
}