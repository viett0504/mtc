import 'dart:async';
import 'dart:math';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/ai_chat/widgets/waveform_visualizer.dart';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

class VoiceRecorderWidget extends StatefulWidget {
  final Function(String) onRecordComplete;

  const VoiceRecorderWidget({super.key, required this.onRecordComplete});

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? audioPath;
  int _recordDuration = 0;
  Timer? _timer;
  final List<double> _amplitudes = [];

  Future<void> _stopRecording() async {
    //await _audioRecorder.stop();
    _timer?.cancel();
    _audioRecorder.stop();
    widget.onRecordComplete('');
  }
  
  @override
  void initState() {
    super.initState();
    // _audioRecorder.start(
    //   const RecordConfig(
    //     encoder: AudioEncoder.aacLc,
    //     bitRate: 128000,
    //   ),
    //   path: '',
    // );
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if(!context.mounted) return;
      final amplitude = Random().nextDouble(); // Giả lập dữ liệu sóng
      setState(() {
        _amplitudes.add(amplitude);
        if (_amplitudes.length > 50) _amplitudes.removeAt(0);
      });

      if (timer.tick % 10 == 0) {
        setState(() {
          _recordDuration++;
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border)
      ),
      child: Row(
        children: [
          IconButton(onPressed: () {
            _stopRecording();
          }, icon: const Icon(Icons.close_rounded)),
          Expanded(
            child: WaveformVisualizer(amplitudes: _amplitudes),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(_recordDuration),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          IconButton(onPressed: () {
            _stopRecording();
          }, icon: const Icon(Icons.check_circle_rounded, color: AppColors.primary,)),
        ],
      ),
    );
  }
}