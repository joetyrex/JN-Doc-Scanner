import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/exceptions.dart';
import '../local_db/database_helper.dart';

/// Implementation of FolderRepository
class FolderRepositoryImpl implements FolderRepository {
  final Database? database;
  static const _uuid = Uuid();

  FolderRepositoryImpl({this.database});

  @override
  Future<List<DocumentFolder>> getAllFolders() async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableFolders,
        orderBy: '${DatabaseHelper.columnCreatedAt} DESC',
      );

      return List.generate(maps.length, (i) {
        return DocumentFolder.fromMap(maps[i]);
      });
    } catch (e) {
      throw StorageException('Failed to get folders: $e');
    }
  }

  @override
  Future<DocumentFolder?> getFolderById(String id) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableFolders,
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return DocumentFolder.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw StorageException('Failed to get folder: $e');
    }
  }

  @override
  Future<DocumentFolder> saveFolder(DocumentFolder folder) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final id = folder.id.isEmpty ? _uuid.v4() : folder.id;
      final now = DateTime.now();
      
      final newFolder = folder.copyWith(
        id: id,
        createdAt: folder.createdAt == DateTime.fromMillisecondsSinceEpoch(0) ? now : folder.createdAt,
      );

      await database!.insert(
        DatabaseHelper.tableFolders,
        newFolder.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return newFolder;
    } catch (e) {
      throw StorageException('Failed to save folder: $e');
    }
  }

  @override
  Future<void> deleteFolder(String id) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      await database!.delete(
        DatabaseHelper.tableFolders,
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw StorageException('Failed to delete folder: $e');
    }
  }

  @override
  Future<void> updateFolder(DocumentFolder folder) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      await database!.update(
        DatabaseHelper.tableFolders,
        folder.toMap(),
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [folder.id],
      );
    } catch (e) {
      throw StorageException('Failed to update folder: $e');
    }
  }

  @override
  Future<List<ScannedDocument>> getDocumentsInFolder(String folderId) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableDocuments,
        where: '${DatabaseHelper.columnFolderId} = ?',
        whereArgs: [folderId],
        orderBy: '${DatabaseHelper.columnCreatedAt} DESC',
      );

      return List.generate(maps.length, (i) {
        return ScannedDocument.fromMap(maps[i]);
      });
    } catch (e) {
      throw StorageException('Failed to get documents in folder: $e');
    }
  }
}
