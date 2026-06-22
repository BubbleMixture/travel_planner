import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/travel_document.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_detail_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentsTab extends StatelessWidget {
  final Trip trip;

  const DocumentsTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Consumer<TripDetailProvider>(
      builder: (context, provider, _) {
        final grouped = _groupDocuments(provider.documents);

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                if (grouped.isEmpty)
                  const _EmptyDocuments()
                else
                  ...grouped.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DocumentGroup(
                        type: entry.key,
                        documents: entry.value,
                      ),
                    );
                  }),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: EpicColors.neonPurple.withAlpha(80),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: () => _showAddDocumentSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('文档'),
                  backgroundColor: EpicColors.neonPurple,
                  foregroundColor: EpicColors.textPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Map<DocumentType, List<TravelDocument>> _groupDocuments(
    List<TravelDocument> documents,
  ) {
    final result = <DocumentType, List<TravelDocument>>{};
    for (final document in documents) {
      result.putIfAbsent(document.documentType, () => []).add(document);
    }
    return result;
  }
}

class _DocumentGroup extends StatelessWidget {
  final DocumentType type;
  final List<TravelDocument> documents;

  const _DocumentGroup({required this.type, required this.documents});

  @override
  Widget build(BuildContext context) {
    final typeColor = _typeColor(type);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EpicColors.surfaceCard, EpicColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: EpicColors.border.withAlpha(100),
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Icon(type.icon, size: 20, color: typeColor),
                const SizedBox(width: 8),
                Text(
                  type.label,
                  style: const TextStyle(
                    color: EpicColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${documents.length} 个',
                  style: const TextStyle(
                    color: EpicColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...documents.map(
              (document) => _DocumentTile(document: document, typeColor: typeColor),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(DocumentType type) {
    switch (type) {
      case DocumentType.ticket:
        return EpicColors.neonBlue;
      case DocumentType.hotel:
        return EpicColors.neonPurple;
      case DocumentType.visa:
        return const Color(0xFF00E676);
      case DocumentType.insurance:
        return const Color(0xFFFF9100);
      case DocumentType.guide:
        return EpicColors.neonCyan;
      case DocumentType.idCopy:
        return EpicColors.neonPink;
      case DocumentType.other:
        return EpicColors.textMuted;
    }
  }
}

class _DocumentTile extends StatelessWidget {
  final TravelDocument document;
  final Color typeColor;

  const _DocumentTile({required this.document, required this.typeColor});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TripDetailProvider>();
    final subtitle = [
      DateFormat('MM/dd HH:mm').format(document.createdAt),
      if (document.filePath != null) '本地文件',
      if (document.urlString != null) '链接',
      if (document.notes != null) document.notes!,
    ].join(' \u00b7 ');

    return Dismissible(
      key: ValueKey(document.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: EpicColors.neonPink.withAlpha(30),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline, color: EpicColors.neonPink),
      ),
      onDismissed: (_) => provider.deleteDocument(document.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: EpicColors.surfaceElevated.withAlpha(120),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: EpicColors.border.withAlpha(80),
            width: 0.5,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: typeColor.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(document.documentType.icon, size: 18, color: typeColor),
          ),
          title: Text(
            document.title,
            style: const TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: EpicColors.textMuted, fontSize: 12),
          ),
          trailing:
              document.urlString == null
                  ? null
                  : IconButton(
                    tooltip: '打开链接',
                    icon: const Icon(Icons.open_in_new, size: 18),
                    color: EpicColors.neonBlue,
                    onPressed: () => _openUrl(document.urlString!),
                  ),
        ),
      ),
    );
  }

  Future<void> _openUrl(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _EmptyDocuments extends StatelessWidget {
  const _EmptyDocuments();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          const Icon(Icons.folder_open, size: 52, color: EpicColors.textMuted),
          const SizedBox(height: 10),
          const Text(
            '还没有出行文档',
            style: TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '可以收纳机票、酒店确认、签证、保险单和攻略链接。',
            textAlign: TextAlign.center,
            style: TextStyle(color: EpicColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

void _showAddDocumentSheet(BuildContext context) {
  final provider = context.read<TripDetailProvider>();
  final titleCtrl = TextEditingController();
  final linkCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  var documentType = DocumentType.ticket;
  String? filePath;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: EpicColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '添加文档',
                    style: TextStyle(
                      color: EpicColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '标题',
                      filled: true,
                      fillColor: EpicColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(
                          color: EpicColors.neonPurple,
                          width: 2,
                        ),
                      ),
                      labelStyle: TextStyle(color: EpicColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DocumentType>(
                    value: documentType,
                    dropdownColor: EpicColors.surfaceElevated,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '类型',
                      filled: true,
                      fillColor: EpicColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(
                          color: EpicColors.neonPurple,
                          width: 2,
                        ),
                      ),
                      labelStyle: TextStyle(color: EpicColors.textSecondary),
                    ),
                    items:
                        DocumentType.values.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Row(
                              children: [
                                Icon(type.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(type.label),
                              ],
                            ),
                          );
                        }).toList(),
                    onChanged: (value) => setState(() => documentType = value!),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final image = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                      );
                      if (image != null) setState(() => filePath = image.path);
                    },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(
                      filePath == null ? '选择图片/截图' : '已选择本地文件',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EpicColors.neonPurple,
                      side: const BorderSide(color: EpicColors.neonPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: linkCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '链接',
                      filled: true,
                      fillColor: EpicColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(
                          color: EpicColors.neonPurple,
                          width: 2,
                        ),
                      ),
                      labelStyle: TextStyle(color: EpicColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '备注',
                      filled: true,
                      fillColor: EpicColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: EpicColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(
                          color: EpicColors.neonPurple,
                          width: 2,
                        ),
                      ),
                      labelStyle: TextStyle(color: EpicColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('保存文档'),
                    style: FilledButton.styleFrom(
                      backgroundColor: EpicColors.neonPurple,
                      foregroundColor: EpicColors.textPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      provider.addDocument(
                        title: title,
                        docType: documentType,
                        filePath: filePath,
                        urlString: linkCtrl.text,
                        notes: notesCtrl.text,
                      );
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
