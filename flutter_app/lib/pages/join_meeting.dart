// lib/pages/join_meeting.dart
import 'package:flutter/material.dart';
import 'package:flutter_app/model/meeting_details.dart';
import 'package:flutter_app/pages/meeting_page.dart';

class JoinScreen extends StatefulWidget {
  final MeetingDetails? meetingDetails;

  const JoinScreen({Key? key, this.meetingDetails}) : super(key: key);

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? userName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Join Meeting"),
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
            const SizedBox(height: 20),
            TextFormField(
              decoration: InputDecoration(
                labelText: "Enter your name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
              ),
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return "Name can't be empty";
                }
                return null;
              },
              onSaved: (val) {
                userName = val;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (validateAndSave()) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MeetingPage(
                        meetingId: widget.meetingDetails!.id,
                        name: userName,
                        meetingDetail: widget.meetingDetails!,
                      ),
                    ),
                  );
                }
              },
              child: const Text("Join Meeting"),
            ),
          ],
        ),
      ),
    );
  }

  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form!.validate()) {
      form.save();
      return true;
    }
    return false;
  }
}