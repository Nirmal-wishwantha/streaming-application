//lib/pages/join_meeting.dart

import 'package:flutter/material.dart';
import 'package:flutter_app/model/meeting_details.dart';
import 'package:snippet_coder_utils/FormHelper.dart';

class JoinScreen extends StatefulWidget {
  // final String? meetingId;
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
        title: const Text("Joining App"),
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
            const SizedBox(
              height: 20,
            ),
            TextFormField(
              decoration: InputDecoration(
                labelText: "Enter your name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.redAccent),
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
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: ElevatedButton(
                    onPressed: () {
                      if (validateAndSave()) {
                        //meeting:
                      }
                    },
                    child: FormHelper.submitButton(
                      "join"
                      (){
                        if(validateAndSave()){
                          Navigator.pushReplacement(
                            context, MatirialPageRoute(builder:{
                              return MeetingPage(
                                meetingId: widget.meetingDetail!.id,
                                name:userName,
                                meetingdetails:widget.meetingDetail!,
                              )
                            }
                            )
                        }
                      }
                    ),
                  ),
                )
              ],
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