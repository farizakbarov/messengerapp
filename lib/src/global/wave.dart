// // ignore_for_file: avoid_print

// ignore_for_file: library_private_types_in_public_api, avoid_print

library;

import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

// ignore: must_be_immutable
class WavedAudioPlayer extends StatefulWidget {
  Source source;
  Color playedColor;
  Color unplayedColor;
  Color iconColor;
  Color iconBackgoundColor;
  double barWidth;
  double spacing;
  double waveHeight;
  double buttonSize;
  double waveWidth;
  bool showTiming;
  TextStyle? timingStyle;
  void Function(WavedAudioPlayerError)? onError;
  WavedAudioPlayer({
    super.key,
    required this.source,
    this.playedColor = Colors.blue,
    this.unplayedColor = Colors.grey,
    this.iconColor = Colors.blue,
    this.iconBackgoundColor = Colors.white,
    this.barWidth = 2,
    this.spacing = 4,
    this.waveWidth = 200,
    this.buttonSize = 40,
    this.showTiming = true,
    this.timingStyle,
    this.onError,
    this.waveHeight = 35,
  });

  @override
  _WavedAudioPlayerState createState() => _WavedAudioPlayerState();
}

class _WavedAudioPlayerState extends State<WavedAudioPlayer> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<double> waveformData = [];
  List<double> defaultWaveformData =
      List.generate(50, (index) => (index % 5 == 0) ? 0.9 : 0.3);

  Duration audioDuration = Duration.zero;
  Duration currentPosition = Duration.zero;
  bool isPlaying = false;
  bool isPausing = true;
  Uint8List? _audioBytes;

  @override
  void initState() {
    super.initState();
    print("audio:${widget.source}");
    _loadWaveform();
    _setupAudioPlayer();
  }

  Future<void> _loadWaveform() async {
    try {
      if (_audioBytes == null) {
        if (widget.source is AssetSource) {
          _audioBytes = await _loadAssetAudioWaveform(
              (widget.source as AssetSource).path);
        } else if (widget.source is UrlSource) {
          _audioBytes =
              await _loadRemoteAudioWaveform((widget.source as UrlSource).url);
        } else if (widget.source is DeviceFileSource) {
          _audioBytes = await _loadDeviceFileAudioWaveform(
              (widget.source as DeviceFileSource).path);
        } else if (widget.source is BytesSource) {
          _audioBytes = (widget.source as BytesSource).bytes;
        }
        waveformData = _extractWaveformData(_audioBytes!);
        setState(() {});
      }
      _audioPlayer.setSource(
          BytesSource(_audioBytes!, mimeType: widget.source.mimeType));
    } catch (e) {
      _callOnError(WavedAudioPlayerError("Error loading audio: $e"));
    }
  }

  Future<Uint8List?> _loadDeviceFileAudioWaveform(String filePath) async {
    try {
      final File file = File(filePath);
      final Uint8List audioBytes = await file.readAsBytes();
      return audioBytes;
    } catch (e) {
      _callOnError(WavedAudioPlayerError("Error loading file audio: $e"));
    }
    return null;
  }

  Future<Uint8List?> _loadAssetAudioWaveform(String path) async {
    try {
      final ByteData bytes = await rootBundle.load(path);
      return bytes.buffer.asUint8List();
    } catch (e) {
      _callOnError(WavedAudioPlayerError("Error loading asset audio: $e"));
    }
    return null;
  }

  Future<Uint8List?> _loadRemoteAudioWaveform(String url) async {
    try {
      final HttpClient httpClient = HttpClient();
      final HttpClientRequest request = await httpClient.getUrl(Uri.parse(url));
      final HttpClientResponse response = await request.close();

      if (response.statusCode == 200) {
        return await consolidateHttpClientResponseBytes(response);
      } else {
        _callOnError(WavedAudioPlayerError(
            "Failed to load audio: ${response.statusCode}"));
      }

      httpClient.close();
    } catch (e) {
      _callOnError(WavedAudioPlayerError("Error loading audio: $e"));
    }
    return null;
  }

  _callOnError(WavedAudioPlayerError error) {
    if (widget.onError == null) return;
    print('\x1B[31m ${error.message}\x1B[0m');
    widget.onError!(error);
  }

  void _setupAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (state == PlayerState.playing) {
        setState(() {
          isPlaying = true;
        });
      } else {
        setState(() {
          isPlaying = false;
        });
      }
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      isPausing = false;
      _audioPlayer.release();
    });

    _audioPlayer.onDurationChanged.listen((Duration duration) {
      setState(() {
        audioDuration = duration;
        isPausing = true;
      });
    });

    _audioPlayer.onPositionChanged.listen((Duration position) {
      setState(() {
        currentPosition = position;
        isPausing = true;
      });
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (hours > 0) {
      return "${twoDigits(hours)}:$minutes:$seconds"; // Format as HH:MM:SS
    } else {
      return "$minutes:$seconds"; // Format as MM:SS
    }
  }

  List<double> _extractWaveformData(Uint8List audioBytes) {
    List<double> waveData = [];
    int step = (audioBytes.length /
            (widget.waveWidth / (widget.barWidth + widget.spacing)))
        .floor();
    for (int i = 0; i < audioBytes.length; i += step) {
      waveData.add(audioBytes[i] / 255);
    }
    waveData.add(audioBytes[audioBytes.length - 1] / 255);
    return waveData;
  }

  void _onWaveformTap(double tapX, double width) {
    double tapPercent = tapX / width;
    Duration newPosition = audioDuration * tapPercent;
    _audioPlayer.seek(newPosition);
  }

  void _playAudio() async {
    if (_audioBytes == null) return;
    isPausing
        ? _audioPlayer.resume()
        : _audioPlayer
            .play(BytesSource(_audioBytes!, mimeType: widget.source.mimeType));
  }

  void _pauseAudio() async {
    _audioPlayer.pause();
    isPausing = true;
  }

  @override
  Widget build(BuildContext context) {
    return (waveformData.isNotEmpty)
        ? Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 5),
              GestureDetector(
                onTap: () {
                  isPlaying ? _pauseAudio() : _playAudio();
                  setState(() {
                    isPlaying = !isPlaying;
                  });
                },
                child: Container(
                  height: widget.buttonSize,
                  width: widget.buttonSize,
                  decoration: BoxDecoration(
                    color: widget.iconBackgoundColor,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: widget.iconColor,
                    size: 4 * widget.buttonSize / 5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTapDown: (TapDownDetails details) {
                  // Call _onWaveformTap when the user taps on the waveform
                  _onWaveformTap(details.localPosition.dx, widget.waveWidth);
                },
                child: CustomPaint(
                  size: Size(widget.waveWidth, widget.waveHeight),
                  painter: WaveformPainter(
                      waveformData,
                      currentPosition.inMilliseconds /
                          (audioDuration.inMilliseconds == 0
                              ? 1
                              : audioDuration.inMilliseconds),
                      playedColor: widget.playedColor,
                      unplayedColor: widget.unplayedColor,
                      barWidth: widget.barWidth), // Use your wave data
                ),
              ),
              if (widget.showTiming) const SizedBox(width: 7),
              if (widget.showTiming)
                Center(
                    child: Text(
                  _formatDuration(currentPosition),
                  style: widget.timingStyle,
                ))
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 5),
              Container(
                height: widget.buttonSize,
                width: widget.buttonSize,
                decoration: BoxDecoration(
                  color: widget.iconBackgoundColor,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: widget.iconColor,
                  size: 4 * widget.buttonSize / 5,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTapDown: (TapDownDetails details) {
                  // Call _onWaveformTap when the user taps on the waveform
                  _onWaveformTap(details.localPosition.dx, widget.waveWidth);
                },
                child: CustomPaint(
                  size: Size(Get.width / 2.7, widget.waveHeight),
                  painter: WaveformPainter(defaultWaveformData, 1,
                      playedColor: widget.unplayedColor,
                      unplayedColor: widget.unplayedColor,
                      barWidth: widget.barWidth), // Use your wave data
                ),
              ),
              SizedBox(width: 7),
              Center(
                  child: Text(
                _formatDuration(Duration(milliseconds: 500)),
                style: widget.timingStyle,
              ))
            ],
          );
  }
}

class WaveformPainter extends CustomPainter {
  final List<double> waveformData;
  final double progress;
  Color playedColor;
  Color unplayedColor;
  double barWidth;

  WaveformPainter(this.waveformData, this.progress,
      {this.playedColor = Colors.blue,
      this.unplayedColor = Colors.grey,
      this.barWidth = 2});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = unplayedColor
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    int playedLines = (waveformData.length * progress).round();

    double middleY = size.height;

    for (int i = 0; i < waveformData.length; i++) {
      double x = (size.width / waveformData.length) * i;
      double y = middleY - (waveformData[i] * middleY);
      canvas.drawLine(Offset(x, middleY - (y)), Offset(x, y),
          paint..color = i <= playedLines ? playedColor : unplayedColor);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Repaint whenever the data changes
  }
}

class WavedAudioPlayerError extends Error {
  final String message;

  WavedAudioPlayerError(this.message);

  @override
  String toString() => "WavedAudioPlayerError: $message";
}
