import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';

/// Download bytes sa autentificiranog URL-a i otvori fajl preko OS-a.
class FileExport {
  static Future<void> download(BuildContext context, String url, String fileName) async {
    try {
      final r = await http.get(Uri.parse(url), headers: {
        if (Authorization.token != null) "Authorization": "Bearer ${Authorization.token}",
      });
      if (r.statusCode >= 299) throw Exception("HTTP ${r.statusCode}");

      final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      final file = File("${dir.path}${Platform.pathSeparator}$fileName");
      await file.writeAsBytes(r.bodyBytes);

      // Otvori fajl koristeći OS default aplikaciju
      if (Platform.isWindows) {
        await Process.start('cmd', ['/c', 'start', '', file.path], runInShell: true);
      } else if (Platform.isMacOS) {
        await Process.start('open', [file.path]);
      } else if (Platform.isLinux) {
        await Process.start('xdg-open', [file.path]);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Sačuvano: ${file.path}"),
          action: SnackBarAction(label: "OK", onPressed: () {}),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Greška pri preuzimanju: $e"),
          backgroundColor: AppColors.danger,
        ));
      }
    }
  }
}
