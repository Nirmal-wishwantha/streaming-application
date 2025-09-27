// lib/widgets/controller_panel.dart
import 'package:flutter/material.dart';

class ControllerPanel extends StatefulWidget {
  final bool? videoEnabled;
  final bool? audioEnabled;
  final bool? isConnectionFailed;
  final VoidCallback? onVideoToggle;
  final VoidCallback? onAudioToggle;
  final VoidCallback? onMeetingReConnect;
  final VoidCallback? onMeetingEnd;

  const ControllerPanel({
    super.key,
    this.videoEnabled,
    this.audioEnabled,
    this.isConnectionFailed,
    this.onVideoToggle,
    this.onAudioToggle,
    this.onMeetingReConnect,
    this.onMeetingEnd,
  });

  @override
  State<ControllerPanel> createState() => _ControllerPanelState();
}

class _ControllerPanelState extends State<ControllerPanel> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey[900],
      height: 60.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _buildControllers(),
      ),
    );
  }

  List<Widget> _buildControllers() {
    final isConnectionFailed = widget.isConnectionFailed ?? false;

    if (!isConnectionFailed) {
      return <Widget>[
        IconButton(
          onPressed: widget.onVideoToggle,
          icon: Icon(
            (widget.videoEnabled ?? false) ? Icons.videocam : Icons.videocam_off,
            color: Colors.white,
            size: 32.0,
          ),
        ),
        IconButton(
          onPressed: widget.onAudioToggle,
          icon: Icon(
            (widget.audioEnabled ?? false) ? Icons.mic : Icons.mic_off,
            color: Colors.white,
            size: 32.0,
          ),
        ),
        const SizedBox(width: 16.0),
        Container(
          width: 78,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.red,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.call_end,
              color: Colors.white,
              size: 32.0,
            ),
            onPressed: widget.onMeetingEnd,
          ),
        ),
      ];
    } else {
      return <Widget>[
        ElevatedButton(
          onPressed: widget.onMeetingReConnect,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            "Reconnect",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ];
    }
  }
}