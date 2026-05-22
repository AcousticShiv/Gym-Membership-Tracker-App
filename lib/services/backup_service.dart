import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import '../core/constants.dart';
import '../domain/entities/member.dart';

class BackupService {
  static const int _backupVersion = 1;

  String createBackupContent(List<Member> members) {
    final payload = {
      'app': AppConstants.appName,
      'version': _backupVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'members': members.map((member) => member.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<String?> saveBackup(List<Member> members) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'gym_member_backup_$timestamp.json';
    final content = createBackupContent(members);

    return FilePicker.saveFile(
      dialogTitle: 'Save Gym Member Backup',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: Uint8List.fromList(utf8.encode(content)),
    );
  }

  Future<List<Member>?> pickAndReadBackup() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;
    final content = await _readPickedFile(file);
    return readBackup(content);
  }

  List<Member> readBackup(String content) {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file is not valid JSON.');
    }

    final membersJson = decoded['members'];
    if (membersJson is! List) {
      throw const FormatException('Backup file does not contain members.');
    }

    return membersJson.map((item) {
      if (item is! Map) {
        throw const FormatException('Backup contains an invalid member.');
      }
      return Member.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<String> _readPickedFile(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes != null) return _decodeBytes(bytes);

    final path = file.path;
    if (path == null) {
      throw const FormatException('Could not read selected backup file.');
    }

    return File(path).readAsString();
  }

  String _decodeBytes(Uint8List bytes) {
    return utf8.decode(bytes);
  }
}
