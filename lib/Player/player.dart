// ignore_for_file: non_constant_identifier_names, must_be_immutable

import 'dart:async';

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
    this.channelNames,
    this.initialIndex,
  });
  String video_url;
  List<String>? channelUrls;
  List<String>? channelNames;
  int? initialIndex;

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  late List<String> _urls;
  late List<String> _names;
  late int _currentIndex;
  bool _showBanner = false;
  Timer? _bannerTimer;
  late BetterPlayerController _controller;

  static const _userAgent =
      'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';

  static const _bufferingConfig = BetterPlayerBufferingConfiguration(
    // ExoPlayer defaults are 50s min/max — far too high for live TV.
    // These values keep latency low while handling normal network jitter.
    minBufferMs: 5000,
    maxBufferMs: 15000,
    bufferForPlaybackMs: 1500,
    bufferForPlaybackAfterRebufferMs: 3000,
  );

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

  BetterPlayerDataSource _dataSource(String url) => BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        url,
        liveStream: true,
        headers: const {'User-Agent': _userAgent},
        bufferingConfiguration: _bufferingConfig,
      );

  @override
  void initState() {
    super.initState();
    _urls = widget.channelUrls ?? [widget.video_url];
    _names = widget.channelNames ?? [];
    _currentIndex = widget.initialIndex ?? 0;
    _controller = BetterPlayerController(
      _playerConfig,
      betterPlayerDataSource: _dataSource(_currentUrl),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _triggerBanner());
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _currentUrl => _urls[_currentIndex];
  String get _currentName =>
      _names.length > _currentIndex ? _names[_currentIndex] : '';

  void _triggerBanner() {
    _bannerTimer?.cancel();
    if (!mounted) return;
    setState(() => _showBanner = true);
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showBanner = false);
    });
  }

  void _switchChannel(int newIndex) {
    setState(() => _currentIndex = newIndex);
    _controller.setupDataSource(_dataSource(_currentUrl));
    _triggerBanner();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            if (_currentIndex > 0) _switchChannel(_currentIndex - 1);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            if (_currentIndex < _urls.length - 1) {
              _switchChannel(_currentIndex + 1);
            }
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: WillPopScope(
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              SizedBox.expand(
                child: BetterPlayer(controller: _controller),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedOpacity(
                  opacity: _showBanner ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: TeveTheme.logoLightColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${_currentIndex + 1} / ${_urls.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _currentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(
                                  blurRadius: 8,
                                  color: Colors.black,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
