// lib/webrtc/webrtc_meeting_helper.dart
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:convert';

class Connection {
  String? userId;
  String? name;
  RTCVideoRenderer renderer = RTCVideoRenderer();
  RTCPeerConnection? peerConnection;
  bool audioEnabled = true;
  bool videoEnabled = true;

  Connection({this.userId, this.name});
}

class WebRTCMeetingHelper {
  final String uri;
  final String? meetingId;
  final String? userId;
  final String? userName;
  
  IO.Socket? socket;
  MediaStream? stream;
  List<Connection> connections = [];
  
  Map<String, RTCPeerConnection> peerConnections = {};
  final Map<String, dynamic> iceServers = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'}
    ]
  };

  WebRTCMeetingHelper({
    required this.uri,
    this.meetingId,
    this.userId,
    this.userName,
  });

  void connect() {
    socket = IO.io('$uri?id=$meetingId', 
      IO.OptionBuilder()
        .setTransports(['websocket'])
        .build()
    );
    
    socket?.connect();
    
    socket?.on('connect', (data) {
      joinMeeting();
    });
    
    socket?.on('message', (data) {
      handleMessage(data);
    });
  }

  void joinMeeting() {
    final payload = {
      'type': 'join-meeting',
      'data': {
        'userId': userId,
        'name': userName,
      }
    };
    
    socket?.emit('message', jsonEncode(payload));
  }

  void handleMessage(dynamic message) {
    final data = jsonDecode(message);
    
    switch (data['type']) {
      case 'user-joined':
        handleUserJoined(data['data']);
        break;
      case 'connection-request':
        handleConnectionRequest(data['data']);
        break;
      case 'offer-sdp':
        handleOfferSDP(data['data']);
        break;
      case 'answer-sdp':
        handleAnswerSDP(data['data']);
        break;
      case 'icecandidate':
        handleIceCandidate(data['data']);
        break;
    }
  }

  void handleUserJoined(Map<String, dynamic> data) {
    // Create connection request
    final payload = {
      'type': 'connection-request',
      'data': {
        'userId': userId,
        'otherUserId': data['userId'],
        'name': userName,
      }
    };
    
    socket?.emit('message', jsonEncode(payload));
  }

  Future<void> handleConnectionRequest(Map<String, dynamic> data) async {
    final otherUserId = data['userId'];
    final peerConnection = await createPeerConnection(iceServers);
    
    peerConnections[otherUserId] = peerConnection;
    
    // Add local stream
    if (stream != null) {
      stream!.getTracks().forEach((track) {
        peerConnection.addTrack(track, stream!);
      });
    }
    
    // Create offer
    final offer = await peerConnection.createOffer();
    await peerConnection.setLocalDescription(offer);
    
    final payload = {
      'type': 'offer-sdp',
      'data': {
        'userId': userId,
        'otherUserId': otherUserId,
        'sdp': offer.toMap(),
      }
    };
    
    socket?.emit('message', jsonEncode(payload));
  }

  Future<void> handleOfferSDP(Map<String, dynamic> data) async {
    final otherUserId = data['userId'];
    final offer = RTCSessionDescription(data['sdp']['sdp'], data['sdp']['type']);
    
    final peerConnection = await createPeerConnection(iceServers);
    peerConnections[otherUserId] = peerConnection;
    
    if (stream != null) {
      stream!.getTracks().forEach((track) {
        peerConnection.addTrack(track, stream!);
      });
    }
    
    await peerConnection.setRemoteDescription(offer);
    
    final answer = await peerConnection.createAnswer();
    await peerConnection.setLocalDescription(answer);
    
    final payload = {
      'type': 'answer-sdp',
      'data': {
        'userId': userId,
        'otherUserId': otherUserId,
        'sdp': answer.toMap(),
      }
    };
    
    socket?.emit('message', jsonEncode(payload));
  }

  Future<void> handleAnswerSDP(Map<String, dynamic> data) async {
    final otherUserId = data['userId'];
    final answer = RTCSessionDescription(data['sdp']['sdp'], data['sdp']['type']);
    
    final peerConnection = peerConnections[otherUserId];
    if (peerConnection != null) {
      await peerConnection.setRemoteDescription(answer);
    }
  }

  Future<void> handleIceCandidate(Map<String, dynamic> data) async {
    final otherUserId = data['userId'];
    final candidate = RTCIceCandidate(
      data['candidate']['candidate'],
      data['candidate']['sdpMid'],
      data['candidate']['sdpMLineIndex'],
    );
    
    final peerConnection = peerConnections[otherUserId];
    if (peerConnection != null) {
      await peerConnection.addCandidate(candidate);
    }
  }

  void on(String event, context, Function callback) {
    // Event handling placeholder
  }

  void toggleAudio() {
    if (stream != null) {
      final audioTrack = stream!.getAudioTracks().first;
      audioTrack.enabled = !audioTrack.enabled;
    }
  }

  void toggleVideo() {
    if (stream != null) {
      final videoTrack = stream!.getVideoTracks().first;
      videoTrack.enabled = !videoTrack.enabled;
    }
  }

  bool isAudioEnabled() {
    if (stream != null && stream!.getAudioTracks().isNotEmpty) {
      return stream!.getAudioTracks().first.enabled;
    }
    return false;
  }

  bool isVideoEnabled() {
    if (stream != null && stream!.getVideoTracks().isNotEmpty) {
      return stream!.getVideoTracks().first.enabled;
    }
    return false;
  }

  void reConnect() {
    socket?.disconnect();
    socket?.connect();
  }

  void endMeeting() {
    final payload = {
      'type': 'end-meeting',
      'data': {'userId': userId}
    };
    socket?.emit('message', jsonEncode(payload));
    destroy();
  }

  void destroy() {
    connections.forEach((connection) {
      connection.renderer.dispose();
    });
    
    peerConnections.forEach((key, peerConnection) {
      peerConnection.close();
    });
    
    stream?.dispose();
    socket?.disconnect();
  }
}