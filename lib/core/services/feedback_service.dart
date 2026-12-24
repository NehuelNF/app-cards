import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/settings_provider.dart';

/// Servicio centralizado de feedback háptico y sonoro.
/// Respeta Ajustes y silencia sonidos automáticamente en Modo lectura tranquila.
class FeedbackService {
  FeedbackService(this._ref);

  final Ref _ref;
  AudioPlayer? _player;

  AudioPlayer _getPlayer() {
    return _player ??= AudioPlayer();
  }

  bool get _canPlaySound {
    final settings = _ref.read(settingsProvider);
    return settings.soundEnabled && !settings.calmReadingMode;
  }

  bool get _canUseHaptics {
    return _ref.read(settingsProvider).hapticsEnabled;
  }

  Future<void> playSwipe() async {
    if (_canUseHaptics) {
      await _safeHaptic(HapticFeedback.lightImpact);
    }
    if (_canPlaySound) {
      await _safePlayAsset('sounds/swipe.wav', volume: 0.45);
    }
  }

  Future<void> playFavorite({required bool added}) async {
    if (_canUseHaptics) {
      await _safeHaptic(
        added ? HapticFeedback.mediumImpact : HapticFeedback.selectionClick,
      );
    }
    if (_canPlaySound && added) {
      await _safePlayAsset('sounds/favorite.wav', volume: 0.55);
    }
  }

  Future<void> playUndo() async {
    if (_canUseHaptics) {
      await _safeHaptic(HapticFeedback.selectionClick);
    }
    if (_canPlaySound) {
      await _safePlayAsset('sounds/swipe.wav', volume: 0.35);
    }
  }

  Future<void> playCelebration() async {
    if (_canUseHaptics) {
      await _safeHaptic(HapticFeedback.mediumImpact);
    }
    if (_canPlaySound) {
      await _safePlayAsset('sounds/celebration.wav', volume: 0.55);
    }
  }

  Future<void> _safeHaptic(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Algunos navegadores desktop no soportan vibración; ignorar silenciosamente.
    }
  }

  Future<void> _safePlayAsset(String assetPath, {double volume = 0.5}) async {
    try {
      final player = _getPlayer();
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // Evita errores en entornos de test o bloqueo temporal de autoplay web.
    }
  }

  void dispose() {
    _player?.dispose();
  }
}

final feedbackServiceProvider = Provider<FeedbackService>((ref) {
  final service = FeedbackService(ref);
  ref.onDispose(service.dispose);
  return service;
});
