import 'package:flutter_neumorphic/flutter_neumorphic.dart';

enum SoundPreset {
  none,
  jazz,
  rock,
  classic,
}

class PlayerScreen extends StatelessWidget {
  // Placeholder for audio playback state - would typically come from AudioHandler
  final bool isPlaying;
  final double volume;
  final VoidCallback onPlayPause;
  final Function(double) onVolumeChanged;
  final Function(SoundPreset) onPresetSelected;

  const PlayerScreen({
    super.key,
    required this.isPlaying,
    required this.volume,
    required this.onPlayPause,
    required this.onVolumeChanged,
    required this.onPresetSelected,
  });

  // Equalizer logic will be handled in AudioPlayerService

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                color: Colors.black, // Background for visualizer
                child: Center(
                  child: isPlaying // Placeholder for a visualizer widget
                      ? Container() : Container(), // Hide visualizer when not playing
                ),
              ),
            ),
            const SizedBox(height: 20),
            Neumorphic(
              style: NeumorphicStyle(
                shape: NeumorphicShape.concave,
                boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                depth: 8,
                lightSource: LightSource.topLeft,
                color: NeumorphicTheme.baseColor(context),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      NeumorphicButton(
                        onPressed: () {
                          // Placeholder for previous track logic
                        },
                        style: NeumorphicStyle(
                          shape: NeumorphicShape.flat,
                          boxShape: NeumorphicBoxShape.circle(),
                          depth: 4,
                          lightSource: LightSource.topLeft,
                          color: NeumorphicTheme.baseColor(context),
                        ),
                        padding: const EdgeInsets.all(12.0),
                        child: Icon(Icons.skip_previous, color: NeumorphicTheme.defaultTextColor(context)),
                      ),
                      NeumorphicButton(
                        onPressed: () => onPlayPause(),
                        style: NeumorphicStyle(
                          shape: NeumorphicShape.flat,
                          boxShape: NeumorphicBoxShape.circle(),
                          depth: 4,
                          lightSource: LightSource.topLeft,
                          color: NeumorphicTheme.baseColor(context),
                        ),
                        padding: const EdgeInsets.all(24.0),
                        child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: NeumorphicTheme.defaultTextColor(context), size: 40),
                      ),
                      NeumorphicButton(
                        onPressed: () {
                          // Placeholder for next track logic
                        },
                        style: NeumorphicStyle(
                          shape: NeumorphicShape.flat,
                          boxShape: NeumorphicBoxShape.circle(),
                          depth: 4,
                          lightSource: LightSource.topLeft,
                          color: NeumorphicTheme.baseColor(context),
                        ),
                        padding: const EdgeInsets.all(12.0),
                        child: Icon(Icons.skip_next, color: NeumorphicTheme.defaultTextColor(context)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      Text('Volume', style: TextStyle(color: NeumorphicTheme.defaultTextColor(context))),
                      NeumorphicSlider(
                        value: volume,
                        onChanged: onVolumeChanged,
                        min: 0.0,
                        max: 1.0,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      Text('Sound Preset', style: TextStyle(color: NeumorphicTheme.defaultTextColor(context))),
                      Neumorphic(
                        style: NeumorphicStyle(
                          shape: NeumorphicShape.flat,
                          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(8)),
                          depth: -2,
                          lightSource: LightSource.topLeft,
                          color: NeumorphicTheme.baseColor(context),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: DropdownButton<SoundPreset>(
                            isExpanded: true,
                            underline: SizedBox(),
                            value: SoundPreset.none, // You'll need to manage the selected value
                            items: SoundPreset.values.map((preset) { // This will need to be updated to reflect the enum name changes
                              return DropdownMenuItem<SoundPreset>(
                                value: preset,
                                child: Text(preset.toString().split('.').last, style: TextStyle(color: NeumorphicTheme.defaultTextColor(context))),
                              );
                            }).toList(),
                            onChanged: (preset) {
                              if (preset != null) {
                                onPresetSelected(preset);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}