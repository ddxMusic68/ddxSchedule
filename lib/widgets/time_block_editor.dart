import 'package:flutter/material.dart';
import '../models/time_block_model.dart';
import '../utils/ids.dart';
import '../utils/time_format.dart';
import 'time_picker_field.dart';

class TimeBlockEditor extends StatefulWidget {
  const TimeBlockEditor({
    super.key,
    this.initial,
    required this.existing,
    required this.onSaved,
    this.onCancel,
    this.saveLabel = 'Save',
    this.cancelLabel = 'Cancel',
    this.sleepStartMinutes,
    this.sleepEndMinutes,
  });

  final TimeBlock? initial;
  final List<TimeBlock> existing;
  final ValueChanged<TimeBlock> onSaved;
  final VoidCallback? onCancel;
  final String saveLabel;
  final String cancelLabel;
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  @override
  State<TimeBlockEditor> createState() => _TimeBlockEditorState();
}

class _TimeBlockEditorState extends State<TimeBlockEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late int _startMinutes;
  late int _endMinutes;
  bool _invalid = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.initial?.description ?? '');
    _startMinutes = widget.initial?.startMinutes ?? 9 * 60;
    _endMinutes = widget.initial?.endMinutes ?? 17 * 60;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart ? _startMinutes : _endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startMinutes = picked.hour * 60 + picked.minute;
      } else {
        _endMinutes = picked.hour * 60 + picked.minute;
      }
      _invalid = false;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_endMinutes <= _startMinutes) {
      setState(() {
        _invalid = true;
        _errorMsg = null;
      });
      return;
    }
    final block = TimeBlock(
      id: widget.initial?.id ?? newId('block'),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      startMinutes: _startMinutes,
      endMinutes: _endMinutes,
    );
    final overlaps = widget.existing
        .any((b) => b.id != block.id && b.overlapsWith(block));
    if (overlaps) {
      setState(() {
        _invalid = true;
        _errorMsg = null;
      });
      return;
    }
    if (widget.sleepStartMinutes != null && widget.sleepEndMinutes != null) {
      final awakeStart = widget.sleepEndMinutes!;
      final awakeEnd = widget.sleepStartMinutes!;
      if (block.startMinutes < awakeStart || block.endMinutes > awakeEnd) {
        setState(() {
          _invalid = false;
          _errorMsg =
              'Block must be within the awake window '
              '(${formatTime(awakeStart)} – ${formatTime(awakeEnd)}).';
        });
        return;
      }
    }
    widget.onSaved(block);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? 'Enter a name' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            minLines: 3,
            maxLines: 6,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TimePickerField(
                  label: 'Start',
                  minutes: _startMinutes,
                  onTap: () => _pickTime(isStart: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TimePickerField(
                  label: 'End',
                  minutes: _endMinutes,
                  onTap: () => _pickTime(isStart: false),
                ),
              ),
            ],
          ),
          if (_invalid || _errorMsg != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMsg ??
                  'End time must be after start time and the block must not '
                  'overlap other blocks in this day type.',
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.onCancel != null)
                TextButton(
                  onPressed: widget.onCancel,
                  child: Text(widget.cancelLabel),
                ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _submit, child: Text(widget.saveLabel)),
            ],
          ),
        ],
      ),
    );
  }
}

class TimeBlockEditDialog extends StatelessWidget {
  const TimeBlockEditDialog({
    super.key,
    required this.initial,
    required this.existing,
    this.title = 'Edit Time Block',
    this.sleepStartMinutes,
    this.sleepEndMinutes,
  });

  final TimeBlock initial;
  final List<TimeBlock> existing;
  final String title;
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: TimeBlockEditor(
        initial: initial,
        existing: existing,
        onSaved: (block) => Navigator.pop(context, block),
        onCancel: () => Navigator.pop(context),
        sleepStartMinutes: sleepStartMinutes,
        sleepEndMinutes: sleepEndMinutes,
      ),
    );
  }
}
