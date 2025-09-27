// lib/pages/meeting_page.dart (Updated Fixed Version)
import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/controller_panel.dart';
import 'package:flutter_app/widgets/remote_connection.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter_app/pages/home_screen.dart';
import 'package:flutter_app/model/meeting_details.dart';
import 'package:flutter_app/webrtc/webrtc_meeting_helper.dart';
import 'package:flutter_app/utils/user.utils.dart';

class MeetingPage extends StatefulWidget {
  final String? meetingId;
  final String? name;
  final MeetingDetails meetingDetail;

  const MeetingPage({
    super.key,
    this.meetingId,
    this.name,
    required this.meetingDetail,
  });

  @override
  State<MeetingPage> createState() => _MeetingPageState();
}

class _MeetingPageState extends State<MeetingPage> {
  final _localRenderer = RTCVideoRenderer();
  final Map<String, dynamic> mediaConstraints = {
    'audio': true,
    'video': true
  };

  bool isConnectionFailed = false;
  WebRTCMeetingHelper? meetingHelper;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: _buildMeetingRoom(),
      bottomNavigationBar: ControllerPanel(
        onAudioToggle: onAudioToggle,
        onVideoToggle: onVideoToggle,
        videoEnabled: isVideoEnabled(),
        audioEnabled: isAudioEnabled(),
        isConnectionFailed: isConnectionFailed,
        onMeetingReConnect: onReConnect,
        onMeetingEnd: onMeetingEnd,
      ),
    );
  }

  void startMeeting() async {
    final String userId = await loadUserId();
    meetingHelper = WebRTCMeetingHelper(
      uri: "http://192.168.1.6:4000",
      meetingId: widget.meetingId,
      userId: userId,
      userName: widget.name,
    );

    try {
      MediaStream localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
      _localRenderer.srcObject = localStream;
      meetingHelper!.stream = localStream;

      meetingHelper!.on("open", context, (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      });

      meetingHelper!.on("connection", context, (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      });

      meetingHelper!.on("user_left", context, (ev, context) {
        setState(() {
          // Handle user left
        });
      });

      meetingHelper!.on("video_toggle", context, (ev, context) {
        setState(() {});
      });

      meetingHelper!.on("audio_toggle", context, (ev, context) {
        setState(() {});
      });

      meetingHelper!.on("meeting-ended", context, (ev, context) {
        onMeetingEnd();
      });

      meetingHelper!.on("connection-setting-change", context, (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      });

      meetingHelper!.on("stream-change", context, (ev, context) {
        setState(() {});
      });

      meetingHelper!.connect();
      setState(() {});
    } catch (error) {
      print('Error starting meeting: $error');
      setState(() {
        isConnectionFailed = true;
      });
    }
  }

  initRenderer() async {
    await _localRenderer.initialize();
  }

  @override
  void initState() {
    super.initState();
    initRenderer();
    startMeeting();
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    if (meetingHelper != null) {
      meetingHelper!.destroy();
      meetingHelper = null;
    }
    super.dispose();
  }

  void onMeetingEnd() {
    if (meetingHelper != null) {
      meetingHelper!.endMeeting();
      meetingHelper = null;
      goToHomePage();
    }
  }

  Widget _buildMeetingRoom() {
    return Stack(
      children: [
        meetingHelper != null && meetingHelper!.connections.isNotEmpty ?
        GridView.count(
          crossAxisCount: meetingHelper!.connections.length < 3 ? 1 : 2,
          children: List.generate(meetingHelper!.connections.length, (index) {
            return Padding(
              padding: const EdgeInsets.all(1),
              child: RemoteConnection(
                renderer: meetingHelper!.connections[index].renderer,
                connection: meetingHelper!.connections[index],
              ),
            );
          }),
        )
        : const Center(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "Waiting for others to join...", 
              style: TextStyle(
                color: Colors.grey, 
                fontSize: 24,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Positioned(
          bottom: 100, 
          right: 10,
          child: SizedBox(
            width: 150,
            height: 200,
            child: RTCVideoView(_localRenderer),
          ),
        )
      ],
    );
  }

  void onAudioToggle() {
    if (meetingHelper != null) {
      setState(() {
        meetingHelper!.toggleAudio();
      });
    }
  }

  void onVideoToggle() {
    if (meetingHelper != null) {
      setState(() {
        meetingHelper!.toggleVideo();
      });
    }
  }

  void onReConnect() {
    if (meetingHelper != null) {
      meetingHelper!.reConnect();
    }
  }

  bool isAudioEnabled() {
    return meetingHelper != null ? meetingHelper!.isAudioEnabled() : true;
  }

  bool isVideoEnabled() {
    return meetingHelper != null ? meetingHelper!.isVideoEnabled() : true;
  }

  void goToHomePage() {
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => const HomeScreen())
    );
  }
}