//lib/pages/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_app/model/meeting_details.dart';
import 'package:flutter_app/pages/join_meeting.dart';
import 'package:snippet_coder_utils/FormHelper.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_app/api/meeting_api.dart'; // Added for startMeeting and joinMeeting

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? meetingId; // Added missing meetingId variable

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meeting App"),
        backgroundColor: Colors.redAccent,
      ),
      body: Form(
        key: _formKey,
        child: formUI(),
      ),
    );
  }

  Widget formUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to the Meeting App',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 25,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            FormHelper.inputFieldWidget(
              context,
              "meeting_id",
              "Enter Meeting ID",
              (val) {
                if (val.isEmpty) {
                  return "meeting ID can't be empty";
                }
                return null;
              },
              (onSaved) {
                meetingId = onSaved;
              },
              borderRadius: 10,
              borderFocusColor: Colors.redAccent,
              borderColor: Colors.grey,
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: FormHelper.submitButton(
                    "Join meeting",
                    () {
                      if (validateAndSave()) {
                        validateMeeting(meetingId!);
                      }
                    },
                  ),
                ),
                Flexible( // Added comma before this widget
                  child: FormHelper.submitButton(
                    "Start meeting",
                    () async {
                      var response = await startMeeting();
                      final body = json.decode(response!.body);
                      
                      final meetId = body['data']; // Fixed to use String
                      validateMeeting(meetId);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void validateMeeting(String meetingId) async {
    try {
      http.Response response = await joinMeeting(meetingId);
      var data = json.decode(response.body);
      final meetingDetails = MeetingDetails.fromJson(data["data"]);
      goToJoiningScreen(meetingDetails); // Used meetingDetails to fix unused variable
    } catch (error) {
      FormHelper.showSimpleAlertDialog(
        context,
        "Meeting App",
        "Invalid meeting ID",
        "OK",
        () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  void goToJoiningScreen(MeetingDetails meetingDetails) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => JoinScreen(
          meetingDetails: meetingDetails,
        ),
      ),
    );
  }

  void GlobalScreen(MeetingDetails meetingDetails) { // Fixed missing return type
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => JoinScreen(
          meetingDetails: meetingDetails,
        ),
      ),
    );
  }

  bool validateAndSave() {
    final form = _formKey.currentState; // Fixed static access
    if (form!.validate()) {
      form.save();
      return true;
    }
    return false;
  }
}