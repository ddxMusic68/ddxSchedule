import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<Directory> getAppDataDirectory() async {
  final String path;
  if (Platform.isWindows || Platform.isLinux) {
    final exeDir = File(Platform.resolvedExecutable).parent;
    path = '${exeDir.path}${Platform.pathSeparator}storage';
  } else {
    final documents = await getApplicationDocumentsDirectory();
    path = '${documents.path}${Platform.pathSeparator}storage';
  }
  final directory = Directory(path);
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }
  return directory;
}
