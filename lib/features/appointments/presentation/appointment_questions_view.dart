import 'package:flutter/material.dart';

import '../../../app/theme.dart';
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

  /// Kompakt satır (YT.F2, PNG 18): onay kutusu + "Soruldu", soru metni,
  /// düzenle / sil / sürükle; altında cevap notu. Davranış değişmedi.
  Widget _tile(AppointmentQuestion item, int index) {
    final theme = Theme.of(context);
    return Container(
      key: ValueKey(item.id),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: index > 0
            ? const Border(top: BorderSide(color: AppColors.stone))
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 56,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: item.isAsked,
                      onChanged: widget.readOnly
                          ? null
                          : (value) =>
                                widget.onToggleAsked(item.id, value ?? false),
                    ),
                    Text(
                      'Soruldu',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  item.question,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: item.isAsked ? AppColors.muted : null,
                  ),
                ),
              ),
              if (!widget.readOnly)
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.drag_handle, color: AppColors.muted),
                  ),
                ),
            ],
          ),
          // Alt satır: cevap notu + düzenle / sil (metin geniş kalsın).
          Padding(
            padding: const EdgeInsets.only(left: 56),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _answerNote(item)),
                if (!widget.readOnly) ...[
                  IconButton(
                    tooltip: 'Soruyu düzenle',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _edit(item),
                  ),
                  IconButton(
                    tooltip: 'Soruyu sil',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => _confirmDelete(item),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.questions;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.readOnly)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            // PNG 18: kesikli kenarlıklı "boş yer" ekleme alanı.
            child: CustomPaint(
              painter: const _DashedBorderPainter(),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Yeni soru',
                        hint: 'Yeni bir soru yaz',
                        prefixIcon: Icons.add,
                        controller: _controller,
                        validator: _validateQuestion,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton(
                          label: 'Ekle',
                          size: AppButtonSize.small,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (items.isEmpty)
          const EmptyState(
            message: 'Doktoruna sormak istediklerini buraya not al.',
            icon: Icons.help_outline,
          )
        else ...[
          // Liste sayfayla birlikte kayar (iç kaydırma yok).
          AppCard(
            padding: EdgeInsets.zero,
            child: widget.readOnly
                ? Column(
                    children: [
                      for (var i = 0; i < items.length; i++) _tile(items[i], i),
                    ],
                  )
                : ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    buildDefaultDragHandles: false,
                    itemCount: items.length,
                    onReorderItem: _reorder,
                    itemBuilder: (context, index) => _tile(items[index], index),
                  ),
          ),
          if (!widget.readOnly) ...[
            const SizedBox(height: 8),
            Text(
              'Soruldu olarak işaretlediğinde cevabını kısa bir notla '
              'kaydedebilirsin.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ],
    );
  }
}

/// Kesikli kenarlık (köşe 14, `pebble`); paket yok.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.pebble
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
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
