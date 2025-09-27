import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/controller_panel.dart';
import 'package:flutter_app/widgets/remote_connection.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter_app/pages/home_screen.dart';
import 'package:flutter_app/api/meeting_api.dart';
import 'package:flutter_app/model/meeting_details.dart';
import 'package:flutter_app/';

// Assume MeetingDetail is defined in another file, e.g., import 'package:viedeo_application/models/meeting_detail.dart';

class MeetingPage extends StatefulWidget {
  final String? meetingId;
  final String? name;
  final MeetingDetail meetingDetail;

  const MeetingPage({
    super.key, // Fixed: Use super.key instead of key? key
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
  WebRTCMeetingHelper? meetingHelper; // Added nullable type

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
        onMeetingReConnect: onReConnect, // Fixed method name
        onMeetingEnd: onMeetingEnd,
      ),
    );
  }

  void startMeeting() async { // Added async
    final String userId = await loadUserId(); // Fixed method name
    meetingHelper = WebRTCMeetingHelper(
      uri: "http://192.168.43.1:4000", // Fixed URI
      meetingId: widget.meetingId,
      userId: userId,
      userName: widget.name,
    );

    MediaStream _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);

    _localRenderer.srcObject = _localStream; // Fixed assignment
    meetingHelper!.stream = _localStream; // Fixed property name

    meetingHelper!.on(
      "open",
      context,
      (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      }
    );

    meetingHelper!.on(
      "connection",
      context,
      (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      }
    );

    meetingHelper!.on(
      "user_left",
      context,
      (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      }
    );

    meetingHelper!.on(
      "video_toggle",
      context,
      (ev, context) {
        setState(() {
          
        });
      }
    );

    meetingHelper!.on(
      "audio_toggle",
      context,
      (ev, context) {
        setState(() {});
      }
    );

    meetingHelper!.on(
      "meeting-ended",
      context,
      (ev, context) {
        onMeetingEnd();
      },
    );

    meetingHelper!.on(
      "Connection-setting-change",
      context,
      (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      },
    );

    meetingHelper!.on(
      "stream-change",
      context,
      (ev, context) {
        setState(() {
          isConnectionFailed = false;
        });
      },
    );

    setState(() {
      
    });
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
  void deactivate() {
    super.deactivate();
    _localRenderer.dispose();
    if (meetingHelper != null) {
      meetingHelper!.destroy();
      meetingHelper = null;
    }
  }

  void onMeetingEnd() {
    if (meetingHelper != null) {
      meetingHelper!.endMeeting();
      meetingHelper = null;
      goToHomePage();
    }
  }

  Widget _buildMeetingRoom() { // Added return type
    return Stack(
      children: [
        meetingHelper != null && meetingHelper!.connections.isNotEmpty ?
        GridView.count(
          crossAxisCount: meetingHelper!.connections.length < 3 ? 1 : 2, // Fixed property name
          children: List.generate(meetingHelper!.connections.length, (index) { // Fixed method name
            return Padding(
              padding: const EdgeInsets.all(1), // Fixed syntax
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
          bottom: 10, 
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

  void onReConnect() { // Fixed method name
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

  void goToHomePage() { // Fixed extra brace
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => HomeScreen()) // Fixed class name
    );
  }

  // Placeholder method - you'll need to implement this
  Future<String> loadUserId() async {
    // Your implementation here
    return "user_id";
  }
}