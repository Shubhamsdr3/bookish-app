import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Utility {
  static void bookishPrint(String text) {
    debugPrint("Bookish:: $text");
  }

  static void showSnackBar(BuildContext context, String message) {
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(SnackBar(content: Text(message)));
  }

  static void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.white,
      textColor: Colors.black,
      fontSize: 16.r,
    );
  }

  static String getBookName(String? bookName) {
    if (bookName == null || bookName.isEmpty) return "";
    return bookName.split(':')[0];
  }

  static String? formatFeedUploadTime(String? createdAt, {DateTime? now}) {
    if (createdAt == null || createdAt.isEmpty || createdAt == 'null') {
      return null;
    }
    final millis = int.tryParse(createdAt);
    if (millis == null) return null;
    final postedAt = DateTime.fromMillisecondsSinceEpoch(millis);
    final elapsed = (now ?? DateTime.now()).difference(postedAt);
    if (elapsed.isNegative || elapsed.inMinutes < 1) return 'now';
    if (elapsed.inMinutes < 60) return '${elapsed.inMinutes}m';
    if (elapsed.inHours < 24) return '${elapsed.inHours}h';
    if (elapsed.inDays < 7) return '${elapsed.inDays}d';
    return '${elapsed.inDays ~/ 7}w';
  }

  static String getAuthors(List<String>? authors) {
    final buffer = StringBuffer();
    var len = authors?.length ?? 0;
    for (var i = 0; i < len; i++) {
      buffer.write(authors?[i] ?? "" + ", ");
    }
    return buffer.toString();
  }
}
