import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BackupService {
  static const String _backupFileName = 'redo_list_backup.json';
  static const String _databaseName = 'redo_list.db';

  // Export database to a JSON file in the downloads folder
  static Future<bool> exportData(BuildContext context) async {
    try {
      // Request storage permission
      if (!await _requestStoragePermission(context)) {
        return false;
      }

      // Get the database path
      final dbPath = await getDatabasesPath();
      final dbFile = File(join(dbPath, _databaseName));
      
      if (!await dbFile.exists()) {
        _showSnackBar(context, 'No database file found');
        return false;
      }

      // Read the database file as bytes
      final bytes = await dbFile.readAsBytes();
      
      // Get the downloads directory
      final directory = await _getDownloadsDirectory();
      if (directory == null) {
        _showSnackBar(context, 'Could not access downloads directory');
        return false;
      }

      // Create a backup file
      final backupFile = File(path.join(directory.path, _backupFileName));
      await backupFile.writeAsBytes(bytes);
      
      _showSnackBar(context, 'Backup created successfully at ${backupFile.path}');
      return true;
    } catch (e) {
      _showSnackBar(context, 'Failed to create backup: $e');
      return false;
    }
  }

  // Import database from a JSON file
  static Future<bool> importData(BuildContext context) async {
    try {
      // Request storage permission
      if (!await _requestStoragePermission(context)) {
        return false;
      }

      // Get the downloads directory
      final directory = await _getDownloadsDirectory();
      if (directory == null) {
        _showSnackBar(context, 'Could not access downloads directory');
        return false;
      }

      // Look for the backup file
      final backupFile = File(path.join(directory.path, _backupFileName));
      if (!await backupFile.exists()) {
        _showSnackBar(context, 'No backup file found');
        return false;
      }

      // Read the backup file
      final bytes = await backupFile.readAsBytes();
      
      // Get the database path
      final dbPath = await getDatabasesPath();
      final dbFile = File(join(dbPath, _databaseName));
      
      // Write the backup to the database file
      await dbFile.writeAsBytes(bytes);
      
      _showSnackBar(context, 'Data restored successfully');
      return true;
    } catch (e) {
      _showSnackBar(context, 'Failed to restore data: $e');
      return false;
    }
  }

  // Request storage permission
  static Future<bool> _requestStoragePermission(BuildContext context) async {
    try {
      if (await Permission.storage.request().isGranted) {
        return true;
      }
      
      if (await Permission.storage.isPermanentlyDenied) {
        _showSnackBar(
          context, 
          'Storage permission is required. Please enable it in app settings.',
          action: SnackBarAction(
            label: 'Open Settings',
            onPressed: () => openAppSettings(),
          ),
        );
        return false;
      }
      
      return false;
    } catch (e) {
      _showSnackBar(context, 'Error requesting permission: $e');
      return false;
    }
  }

  // Get the downloads directory
  static Future<Directory?> _getDownloadsDirectory() async {
    try {
      if (Platform.isAndroid) {
        return await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        return await getApplicationDocumentsDirectory();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Share the backup file
  static Future<void> shareBackupFile(BuildContext context) async {
    try {
      // Get the database path
      final dbPath = await getDatabasesPath();
      final dbFile = File(join(dbPath, _databaseName));
      
      if (!await dbFile.exists()) {
        _showSnackBar(context, 'No database file found');
        return;
      }

      // Create a temporary file to share
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$_backupFileName');
      await tempFile.writeAsBytes(await dbFile.readAsBytes());
      
      // Share the file
      await Share.shareXFiles([XFile(tempFile.path)], text: 'Redo List Backup');
    } catch (e) {
      _showSnackBar(context, 'Failed to share backup: $e');
    }
  }

  // Show a snackbar with a message
  static void _showSnackBar(BuildContext context, String message, {SnackBarAction? action}) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
