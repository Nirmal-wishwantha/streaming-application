// lib/widgets/remote_connection.dart
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class RemoteConnection extends StatefulWidget {
  final RTCVideoRenderer renderer;
  final dynamic connection; // Changed to dynamic to handle custom connection object

  const RemoteConnection({
    Key? key,
    required this.renderer,
    required this.connection,
  }) : super(key: key);

  @override
  State<RemoteConnection> createState() => _RemoteConnectionState();
}

class _RemoteConnectionState extends State<RemoteConnection> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          child: RTCVideoView(
            widget.renderer,
            mirror: false,
            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
          ),
        ),
        Container(
          color: (widget.connection.videoEnabled ?? true) 
              ? Colors.transparent 
              : Colors.blueGrey[900],
          child: Center(
            child: Text(
              (widget.connection.videoEnabled ?? true) 
                  ? '' 
                  : widget.connection.name ?? 'Unknown',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.all(5),
            color: Colors.black54,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.connection.name ?? 'Unknown',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  (widget.connection.audioEnabled ?? true) 
                      ? Icons.mic 
                      : Icons.mic_off,
                  color: Colors.white,
                  size: 15,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}