import 'package:flutter/material.dart';

enum DocumentType {
  ticket(key: 'ticket', label: '机票/车票', icon: Icons.flight),
  hotel(key: 'hotel', label: '酒店确认', icon: Icons.bed),
  visa(key: 'visa', label: '签证材料', icon: Icons.description),
  guide(key: 'guide', label: '攻略素材', icon: Icons.book),
  insurance(key: 'insurance', label: '保险单', icon: Icons.shield),
  idCopy(key: 'id_copy', label: '证件备份', icon: Icons.badge),
  other(key: 'other', label: '其他', icon: Icons.insert_drive_file);

  final String key;
  final String label;
  final IconData icon;

  const DocumentType({
    required this.key,
    required this.label,
    required this.icon,
  });

  static DocumentType fromString(String value) {
    return DocumentType.values.firstWhere(
      (type) => type.key == value || type.label == value,
      orElse: () => DocumentType.other,
    );
  }
}

class TravelDocument {
  final String id;
  final String tripId;
  final String title;
  final DocumentType documentType;
  final String? filePath;
  final String? urlString;
  final String? notes;
  final DateTime createdAt;

  TravelDocument({
    required this.id,
    required this.tripId,
    required this.title,
    required this.documentType,
    this.filePath,
    this.urlString,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory TravelDocument.fromMap(Map<String, dynamic> map) {
    return TravelDocument(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      title: map['title'] as String,
      documentType: DocumentType.fromString(map['doc_type'] as String),
      filePath: map['file_path'] as String?,
      urlString: map['url_string'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'title': title,
      'doc_type': documentType.key,
      'file_path': filePath,
      'url_string': urlString,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
