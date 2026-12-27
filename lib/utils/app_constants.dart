// import 'package:agingwonder/model/language_model.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// clearFocus() {
//   FocusManager.instance.primaryFocus?.unfocus();
// }
//
// List<String> jsonList = [];
// List<String> saveImageListPath = <String>[];
//
// const int maxFailedLoadAttempts = 3;
// const String textFamily = "Madani";

// showToast(msg) {
//   Fluttertoast.showToast(
//     msg: msg,
//     textColor: Colors.white,
//     backgroundColor: Color(0xFF0A0A0A),
//   );
// }

showLog(String msg) {
  debugPrint("LOG >> $msg");
}

Future<void> launchURL(url) async {
  Uri.parse(url);
  if (!await launchUrl(Uri.parse(url))) {
    throw Exception('Could not launch $url');
  }
}

Future<bool> checkConnectivity() async {
  try {
    dynamic connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult is List<ConnectivityResult>) {
      if (connectivityResult.contains(ConnectivityResult.none) || connectivityResult.isEmpty) {
        return false;
      }
      return connectivityResult.contains(ConnectivityResult.wifi) ||
          connectivityResult.contains(ConnectivityResult.mobile) ||
          connectivityResult.contains(ConnectivityResult.ethernet);
    } else if (connectivityResult is ConnectivityResult) {
      return connectivityResult != ConnectivityResult.none;
    }
    return false;
  } catch (e) {
    return false;
  }
}
