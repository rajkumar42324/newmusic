import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

class AudioPlayerService extends BaseAudioHandler {
  final _player = AudioPlayer();
  bool _isBackground = false;

  AudioPlayerService() {
    // Listen to the player's playback state
    _player.playerStateStream.map(_transformEvent).pipe(playbackState);

    // Listen to app lifecycle changes to stop/resume processing
    WidgetsBinding.instance.addObserver(_LifecycleObserver(this));
  }

  // Transforms just_audio's PlayerState into audio_service's AudioPlaybackState
  PlaybackState _transformEvent(PlayerState playerState) {
    return PlaybackState(
      controls: [
        if (playerState.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      processingState: {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[playerState.processingState]!,
      playing: playerState.playing,
      updatePositionMs: _player.position.inMilliseconds,
      bufferedPositionMs: _player.bufferedPosition.inMilliseconds,
      speed: _player.speed,
      updateTime: DateTime.now(),
    );
  }

  // Set the audio source
  Future<void> setAudioSource(Uri uri) async {
    try {
      await _player.setAudioSource(AudioSource.uri(uri));
      mediaItem.add(MediaItem(
        id: uri.toString(),
        title: uri.pathSegments.last, // Simple title
      ));
    } catch (e) {
    }
  }

  // Set equalizer bands
  Future<void> setEqualizerBands(List<EqualizerBand> bands) async {
    await _player.setEqualizer(Equalizer(bands: bands));
  }

  @override
  Future<void> play() async {
    if (!_isBackground) {
      // Only play if the app is not in the background
      await _player.play();
    }
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop(); // Notify audio_service that playback has stopped
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  // Lifecycle observer to handle background/foreground transitions
  void _handleLifecycleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _isBackground = false;
        // Resume audio processing here if needed (e.g., visualization)
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
        _isBackground = true;
        // Stop audio processing here (e.g., visualization)
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Future<void> dispose() async {
    await _player.dispose();
    WidgetsBinding.instance.removeObserver(_LifecycleObserver(this));
    await super.dispose();
  }
}

// Helper class to observe app lifecycle changes
class _LifecycleObserver extends WidgetsBindingObserver {
  final AudioPlayerService _service;

  _LifecycleObserver(this._service);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _service._handleLifecycleStateChange(state);
  }
}