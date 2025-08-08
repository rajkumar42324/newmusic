// Define Hive box names
const String allSongsBox = 'all_songs';
const String playlistSchedulesBox = 'playlist_schedules';

// If you have custom classes to store in Hive, you would define their
// Hive Adapters here and register them in main.dart.
// Example (assuming a Playlist class exists):
// part 'hive_boxes.g.dart';
//
// @HiveType(typeId: 0)
// class Playlist extends HiveObject {
//   @HiveField(0)
//   String? id;
//
//   @HiveField(1)
//   String? name;
//
//   @HiveField(2)
//   List<String>? songPaths; // List of song file paths
//
//   // Add other fields as needed
// }