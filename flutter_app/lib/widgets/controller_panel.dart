import 'package:flutter/material.dart';
import 'package:snippet_coder_utils/FormHelper.dart';

class ControllerPanel extends StatefulWidget {
  final bool? videoEnabled;
  final bool? audioEnabled;
  final bool? isConnectionFailed;
  final VoidCallback? onVideoToggle;
  final VoidCallback? onAudioToggle;
  final VoidCallback? onReConnect;
  final VoidCallback? onMeetingEnd;

  const ControllerPanel({
    super.key,
    this.videoEnabled,
    this.audioEnabled,
    this.isConnectionFailed,
    this.onVideoToggle,
    this.onAudioToggle,
    this.onReConnect,
    this.onMeetingEnd,
  });

  @override
  State<ControllerPanel> createState() => _ControllerPanelState();
}

class _ControllerPanelState extends State<ControllerPanel> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(255, 96, 125, 139), // Fixed: blueGrey(900) as Color
      height: 60.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _buildControllers(), // Fixed: method name and call
      ),
    );
  }

  List<Widget> _buildControllers() {
    final isConnectionFailed = widget.isConnectionFailed ?? false; // Fixed: null safety and method name

    if (!isConnectionFailed) {
      return <Widget>[
        IconButton(
          onPressed: widget.onVideoToggle, // Fixed: widget. prefix
          icon: Icon(
            widget.videoEnabled ?? false ? Icons.videocam : Icons.videocam_off, // Fixed: conditional syntax and null safety
            color: Colors.white,
            size: 32.0, // Fixed: iconSize → size
          ),
        ),
        IconButton(
          onPressed: widget.onAudioToggle, // Fixed: widget. prefix
          icon: Icon(
            widget.audioEnabled ?? false ? Icons.mic : Icons.mic_off, // Fixed: conditional syntax and null safety
            color: Colors.white,
            size: 32.0, // Fixed: iconSize → size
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
              size: 32.0, // Fixed: iconSize → size
            ),
            onPressed: widget.onMeetingEnd, // Fixed: widget. prefix
          ),
        ),
      ];
    } else {
      return <Widget>[
        FormHelper.submitButton(
          "Reconnect",
          () => widget.onReConnect?.call(), // Fixed: safe call with ?
          btnColor: Colors.red,
          borderRadius: 10,
          width: 200,
          height: 40,
        ),
      ];
    }
  }
}