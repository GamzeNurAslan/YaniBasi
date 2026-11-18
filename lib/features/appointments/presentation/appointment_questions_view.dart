import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/appointment_question.dart';

const _maxQuestionLength = 500;
const _maxAnswerNoteLength = 2000;

String? _validateQuestion(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Soru boş olamaz.';
  if (text.length > _maxQuestionLength) {
    return 'Soru en fazla $_maxQuestionLength karakter olabilir.';
  }
  return null;
}

String? _validateAnswerNote(String? value) {
  if ((value ?? '').trim().length > _maxAnswerNoteLength) {
    return 'Not en fazla $_maxAnswerNoteLength karakter olabilir.';
  }
  return null;
}

/// Randevu sorularının saf görünümü; veri çekme ve yönlendirme içermez.
/// Sorular `questions` sırasıyla çizilir.
class AppointmentQuestionsView extends StatefulWidget {
  const AppointmentQuestionsView({
    super.key,
    required this.questions,
    required this.onAdd,
    required this.onEditText,
    required this.onToggleAsked,
    required this.onReorder,
    required this.onDelete,
    required this.onEditAnswerNote,
    this.readOnly = false,
    this.emphasizeAnswerNote = false,
  });

  final List<AppointmentQuestion> questions;
  final bool readOnly;

  /// Randevu tamamlandığında doktorun cevabı alanı notsuz da görünür.
  final bool emphasizeAnswerNote;
  final Future<void> Function(String text) onAdd;
  final Future<void> Function(String id, String text) onEditText;
  final Future<void> Function(String id, bool isAsked) onToggleAsked;
  final Future<void> Function(List<String> orderedIds) onReorder;
  final Future<void> Function(String id) onDelete;

  /// Boş metin notu temizlemek demektir.
  final Future<void> Function(String id, String note) onEditAnswerNote;

  @override
  State<AppointmentQuestionsView> createState() =>
      _AppointmentQuestionsViewState();
}

class _AppointmentQuestionsViewState extends State<AppointmentQuestionsView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final text = _controller.text.trim();
    _controller.clear();
    await widget.onAdd(text);
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    final ids = [for (final item in widget.questions) item.id];
    ids.insert(newIndex, ids.removeAt(oldIndex));
    await widget.onReorder(ids);
  }

  Future<void> _edit(AppointmentQuestion item) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _EditQuestionDialog(initial: item.question),
    );
    if (text != null) await widget.onEditText(item.id, text);
  }

  Future<void> _editAnswerNote(AppointmentQuestion item) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _EditAnswerNoteDialog(initial: item.answerNote ?? ''),
    );
    if (text != null) await widget.onEditAnswerNote(item.id, text);
  }

  Widget _answerNote(AppointmentQuestion item) {
    final note = item.answerNote;
    final hasNote = note != null && note.isNotEmpty;
    final show = hasNote || (widget.emphasizeAnswerNote && !widget.readOnly);
    if (!show) {
      return widget.readOnly
          ? const SizedBox.shrink()
          : Align(
              alignment: Alignment.centerLeft,
              child: Tooltip(
                message: 'Cevap notu ekle',
                child: TextButton.icon(
                  onPressed: () => _editAnswerNote(item),
                  icon: const Icon(Icons.edit_note_outlined),
                  label: const Text('Cevap notu ekle'),
                ),
              ),
            );
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Doktorun cevabı / notun',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (!widget.readOnly)
                IconButton(
                  tooltip: hasNote ? 'Cevap notunu düzenle' : 'Cevap notu ekle',
                  icon: const Icon(Icons.edit_note_outlined),
                  onPressed: () => _editAnswerNote(item),
                ),
            ],
          ),
          if (hasNote) Text(note) else const Text('Henüz not yok.'),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(AppointmentQuestion item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Bu soruyu silmek istiyor musun?'),
        content: const Text('Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await widget.onDelete(item.id);
  }

  Widget _tile(AppointmentQuestion item, int index) {
    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.question),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: item.isAsked,
                  onChanged: widget.readOnly
                      ? null
                      : (value) =>
                            widget.onToggleAsked(item.id, value ?? false),
                ),
                const Expanded(child: Text('Soruldu')),
                if (!widget.readOnly) ...[
                  IconButton(
                    tooltip: 'Soruyu düzenle',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _edit(item),
                  ),
                  IconButton(
                    tooltip: 'Soruyu sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(item),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.drag_handle),
                    ),
                  ),
                ],
              ],
            ),
            _answerNote(item),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.questions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.readOnly)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Yeni soru',
                    controller: _controller,
                    validator: _validateQuestion,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 12),
                  AppButton(label: 'Ekle', onPressed: _submit),
                ],
              ),
            ),
          ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
                  message: 'Doktoruna sormak istediklerini buraya not al.',
                  icon: Icons.help_outline,
                )
              : widget.readOnly
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  children: [
                    for (var i = 0; i < items.length; i++) _tile(items[i], i),
                  ],
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  buildDefaultDragHandles: false,
                  itemCount: items.length,
                  onReorderItem: _reorder,
                  itemBuilder: (context, index) => _tile(items[index], index),
                ),
        ),
      ],
    );
  }
}

class _EditQuestionDialog extends StatefulWidget {
  const _EditQuestionDialog({required this.initial});

  final String initial;

  @override
  State<_EditQuestionDialog> createState() => _EditQuestionDialogState();
}

class _EditQuestionDialogState extends State<_EditQuestionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Soruyu düzenle'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('edit_question_field'),
          controller: _controller,
          validator: _validateQuestion,
          maxLines: 4,
          minLines: 1,
          decoration: const InputDecoration(labelText: 'Soru'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}

class _EditAnswerNoteDialog extends StatefulWidget {
  const _EditAnswerNoteDialog({required this.initial});

  final String initial;

  @override
  State<_EditAnswerNoteDialog> createState() => _EditAnswerNoteDialogState();
}

class _EditAnswerNoteDialogState extends State<_EditAnswerNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cevap notu'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('edit_answer_note_field'),
          controller: _controller,
          validator: _validateAnswerNote,
          maxLines: 6,
          minLines: 3,
          decoration: const InputDecoration(
            labelText: 'Doktorun cevabı / notun',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
