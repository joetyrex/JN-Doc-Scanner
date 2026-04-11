import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/exceptions.dart';
import '../local_db/database_helper.dart';

/// Implementation of DocumentRepository
class DocumentRepositoryImpl implements DocumentRepository {
  final Database? database;
  static const _uuid = Uuid();

  DocumentRepositoryImpl({this.database});

  @override
  Future<List<ScannedDocument>> getAllDocuments() async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableDocuments,
        orderBy: '${DatabaseHelper.columnCreatedAt} DESC',
      );

      return List.generate(maps.length, (i) {
        return ScannedDocument.fromMap(maps[i]);
      });
    } catch (e) {
      throw StorageException('Failed to get documents: $e');
    }
  }

  @override
  Future<ScannedDocument?> getDocumentById(String id) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableDocuments,
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return ScannedDocument.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw StorageException('Failed to get document: $e');
    }
  }

  @override
  Future<ScannedDocument> saveDocument(ScannedDocument document) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final id = document.id.isEmpty ? _uuid.v4() : document.id;
      final now = DateTime.now();
      
      final newDocument = document.copyWith(
        id: id,
        createdAt: document.createdAt == DateTime.fromMillisecondsSinceEpoch(0) ? now : document.createdAt,
        updatedAt: now,
      );

      await database!.insert(
        DatabaseHelper.tableDocuments,
        newDocument.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return newDocument;
    } catch (e) {
      throw StorageException('Failed to save document: $e');
    }
  }

  @override
  Future<void> deleteDocument(String id) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      await database!.delete(
        DatabaseHelper.tableDocuments,
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw StorageException('Failed to delete document: $e');
    }
  }

  @override
  Future<void> updateDocument(ScannedDocument document) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final updatedDocument = document.copyWith(
        updatedAt: DateTime.now(),
      );

      await database!.update(
        DatabaseHelper.tableDocuments,
        updatedDocument.toMap(),
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [updatedDocument.id],
      );
    } catch (e) {
      throw StorageException('Failed to update document: $e');
    }
  }

  @override
  Future<List<ScannedDocument>> searchDocuments(String query) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableDocuments,
        where: '${DatabaseHelper.columnName} LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: '${DatabaseHelper.columnCreatedAt} DESC',
      );

      return List.generate(maps.length, (i) {
        return ScannedDocument.fromMap(maps[i]);
      });
    } catch (e) {
      throw StorageException('Failed to search documents: $e');
    }
  }

  @override
  Future<void> toggleFavorite(String id) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final doc = await getDocumentById(id);
      if (doc == null) {
        throw StorageException('Document not found');
      }

      await database!.update(
        DatabaseHelper.tableDocuments,
        {'isFavorite': doc.isFavorite ? 0 : 1},
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw StorageException('Failed to toggle favorite: $e');
    }
  }

  @override
  Future<List<ScannedDocument>> getFavoriteDocuments() async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      final maps = await database!.query(
        DatabaseHelper.tableDocuments,
        where: '${DatabaseHelper.columnIsFavorite} = 1',
        orderBy: '${DatabaseHelper.columnCreatedAt} DESC',
      );

      return List.generate(maps.length, (i) {
        return ScannedDocument.fromMap(maps[i]);
      });
    } catch (e) {
      throw StorageException('Failed to get favorite documents: $e');
    }
  }

  @override
  Future<void> moveDocumentToFolder(String documentId, String? folderId) async {
    try {
      if (database == null) {
        throw StorageException('Database not initialized');
      }

      await database!.update(
        DatabaseHelper.tableDocuments,
        {'folderId': folderId},
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [documentId],
      );
    } catch (e) {
      throw StorageException('Failed to move document: $e');
    }
  }
}
