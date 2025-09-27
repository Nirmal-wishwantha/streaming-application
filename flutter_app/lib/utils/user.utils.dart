// lib/utils/user.utils.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

var uuid = const Uuid();

Future<String> loadUserId() async {
  SharedPreferences preferences = await SharedPreferences.getInstance();
  
  String userId;
  if (!preferences.containsKey("userId")) {
    userId = uuid.v4();
    await preferences.setString("userId", userId);
  } else {
    userId = preferences.getString("userId") ?? uuid.v4();
  }
  return userId;
}