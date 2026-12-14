import 'package:flutter/foundation.dart';

/// Transport keys on the studio deck.
enum Transport { pause, play, rewind, fastForward, stop, record }

/// Every control's value, shared so the display can read them all.
class ConsoleState extends ChangeNotifier {
  // Studio deck
  double gain = 0.62;
  double tone = 0.4;
  bool phantom = false;
  bool monitor = true;
  String mode = 'stereo';
  bool padA = true;
  bool padB = false;
  Set<Transport> transport = {Transport.play};

  // Hi-fi deck
  String input = 'tape';
  double volume = 0.55;
  double filter = 0;
  bool loudness = true;
  bool mute = false;
  bool scan = false;
  bool slide = false;
  bool lever = true;
  bool rec = false;
  bool rocker = true;
  double speed = 1;

  /// Applies [change] and rebuilds listeners.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }
}
