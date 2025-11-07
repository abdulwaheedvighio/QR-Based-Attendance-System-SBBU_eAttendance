import 'dart:io';

class ApiConfig {
  static String get baseUrl {
    if (Platform.isAndroid) {
      // 👇 For Android Emulator
      //return "http://10.0.2.2:5000/api";
       return "http://192.168.100.212:5000/api"; // your PC’s local IP
      // return "http://192.168.100.162:5000/api";

    } else {
      // 👇 For Physical Device or iOS
      return "http://10.0.2.2:5000/api";
     // return "http://192.168.0.110:5000/api"; // your PC’s local IP
    }
  }
}
