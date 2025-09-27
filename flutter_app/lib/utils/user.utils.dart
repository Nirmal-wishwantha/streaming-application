import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

var uuid = const Uuid();

Future<String> loadUserId() async {
  SharedPreferences preferences = await SharedPreferences.getInstance();

  var userId;

  if (!preferences.containsKey("userId")) {
    userId = const Uuid().v4();
    await preferences.setString("userId", userId);
  } else {
    userId = uuid.v4();
    preferences.setString("userId", userId);
  }
  return userId;
}
