import 'package:flutter/material.dart';

/// Multi-select chips from a ready list, with an "add your own" chip.
class OptionChipPicker extends StatelessWidget {
  const OptionChipPicker({
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onAddCustom,
    this.swatchOf,
    super.key,
  });

  final String title;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onAddCustom;
  final Color? Function(String option)? swatchOf;

  Future<void> _promptCustom(BuildContext context) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _TextPromptDialog(title: 'إضافة $title'),
    );
    if (value != null && value.trim().isNotEmpty) onAddCustom(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    // Custom values the owner added are shown after the presets.
    final all = [...options, ...selected.where((s) => !options.contains(s))];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in all)
              FilterChip(
                label: Text(option),
                selected: selected.contains(option),
                avatar: _swatch(option),
                onSelected: (_) => onToggle(option),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: const Text('إضافة'),
              onPressed: () => _promptCustom(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget? _swatch(String option) {
    final color = swatchOf?.call(option);
    if (color == null) return null;
    return CircleAvatar(
      radius: 8,
      backgroundColor: color,
      child: color == Colors.white
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black26),
              ),
              child: const SizedBox.expand(),
            )
          : null,
    );
  }
}

class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({required this.title});

  final String title;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}
