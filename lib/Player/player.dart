// ignore_for_file: non_constant_identifier_names, must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:better_player/better_player.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:teve/Utils/teve_theme.dart';

class Player extends StatefulWidget {
  Player({
    super.key,
    required this.video_url,
    this.channelUrls,
    this.initialIndex,
  });
  String video_url;
  List<String>? channelUrls;
  int? initialIndex;

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  late List<String> _urls;
  late int _currentIndex;

  final _playerConfig = BetterPlayerConfiguration(
    autoPlay: true,
    expandToFill: true,
    fit: BoxFit.fill,
    autoDetectFullscreenDeviceOrientation: false,
    deviceOrientationsOnFullScreen: const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ],
    deviceOrientationsAfterFullScreen: const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ],
    controlsConfiguration: BetterPlayerControlsConfiguration(
      showControls: false,
      loadingWidget: Center(
        child: LoadingAnimationWidget.fourRotatingDots(
            color: TeveTheme.logoLightColor, size: 30),
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    _urls = widget.channelUrls ?? [widget.video_url];
    _currentIndex = widget.initialIndex ?? 0;
  }

  String get _currentUrl => _urls[_currentIndex];

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            if (_currentIndex > 0) setState(() => _currentIndex--);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            if (_currentIndex < _urls.length - 1) {
              setState(() => _currentIndex++);
            }
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: WillPopScope(
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SizedBox.expand(
            child: BetterPlayer.network(
              _currentUrl,
              key: ValueKey(_currentUrl),
              betterPlayerConfiguration: _playerConfig,
            ),
          ),
        ),
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
      ),
    );
  }
}
