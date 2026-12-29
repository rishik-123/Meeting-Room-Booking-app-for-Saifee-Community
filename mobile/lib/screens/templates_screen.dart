import 'package:flutter/material.dart';
import '../models/booking_models.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_dialog.dart';

class TemplatesScreen extends StatefulWidget {
  final AppState state;
  const TemplatesScreen({super.key, required this.state});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  static const _colorOptions = [
    ('Gold', '#E3B043'),
    ('Rose', '#C0567B'),
    ('Amber', '#D97724'),
    ('Emerald', '#2E7D5B'),
    ('Royal Blue', '#3B6FD8'),
    ('Violet', '#7C4DFF'),
    ('Teal', '#0F766E'),
    ('Crimson', '#B91C1C'),
  ];
  static const _categories = [
    'General',
    'Celebrations & Halls',
    'Community & Madrasah',
    'Work & Education',
    'Custom',
  ];

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return AppColors.brand;
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openBuilder({BookingTemplate? cloneFrom}) async {
    final nameCtrl = TextEditingController(
      text: cloneFrom != null ? '${cloneFrom.name} (Copy)' : '',
    );
    final descCtrl = TextEditingController(text: cloneFrom?.description ?? '');
    var category = cloneFrom?.category ?? 'Celebrations & Halls';
    if (!_categories.contains(category)) category = 'Custom';
    var color = cloneFrom?.color ?? '#C0567B';
    if (!_colorOptions.any((c) => c.$2.toUpperCase() == color.toUpperCase())) {
      color = '#E3B043';
    }

    final fields = (cloneFrom?.fields ?? []).toList();
    final fLabelCtrl = TextEditingController();
    final fOptsCtrl = TextEditingController();
    var fType = 'text';
    var fReq = false;
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.line),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create Personalized Template',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Template Name',
                      hintText: 'e.g. Engagement Ceremony / Seminar',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: _categories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setDlgState(() => category = v ?? 'Custom'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Builder(builder: (_) {
                    final selectedName = _colorOptions
                        .where((c) => c.$2.toUpperCase() == color.toUpperCase())
                        .map((c) => c.$1)
                        .firstOrNull ?? 'Custom';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accent Color ($selectedName)',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: _colorOptions.map((c) {
                            final isSelected = c.$2.toUpperCase() == color.toUpperCase();
                            final swatch = _parseHex(c.$2);
                            return Tooltip(
                              message: c.$1,
                              child: InkWell(
                                onTap: () => setDlgState(() => color = c.$2),
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: swatch,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? AppColors.ink : Colors.white54,
                                      width: isSelected ? 3 : 1.5,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                                      : null,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const Divider(height: 22),
                  Text(
                    'Custom Form Fields (${fields.length})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  ...fields.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final f = entry.value;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${f.label} (${f.type}${f.requiredField ? ', required' : ''})'),
                      subtitle: f.options.isNotEmpty ? Text(f.options.join(', ')) : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18, color: AppColors.badFg),
                        onPressed: () => setDlgState(() => fields.removeAt(idx)),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  TextField(
                    controller: fLabelCtrl,
                    decoration: const InputDecoration(labelText: 'New field label'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: fType,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: const [
                            DropdownMenuItem(value: 'text', child: Text('Text')),
                            DropdownMenuItem(value: 'number', child: Text('Number')),
                            DropdownMenuItem(value: 'select', child: Text('Dropdown')),
                            DropdownMenuItem(value: 'checkbox', child: Text('Checkbox')),
                          ],
                          onChanged: (v) => setDlgState(() => fType = v ?? 'text'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Checkbox(
                        value: fReq,
                        onChanged: (v) => setDlgState(() => fReq = v ?? false),
                      ),
                      const Text('Required', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  if (fType == 'select') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: fOptsCtrl,
                      decoration: const InputDecoration(labelText: 'Options (comma separated)'),
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {
                      final lbl = fLabelCtrl.text.trim();
                      if (lbl.isEmpty) return _toast('Enter a field label.');
                      final opts = fType == 'select'
                          ? fOptsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
                          : <String>[];
                      if (fType == 'select' && opts.isEmpty) {
                        return _toast('Enter comma-separated options.');
                      }
                      final id = '${lbl.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}_${fields.length}';
                      setDlgState(() {
                        fields.add(TemplateField(
                          id: id,
                          label: lbl,
                          type: fType,
                          requiredField: fReq,
                          options: opts,
                        ));
                        fLabelCtrl.clear();
                        fOptsCtrl.clear();
                        fReq = false;
                      });
                    },
                    child: const Text('+ Add field'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: saving
                            ? null
                            : () async {
                                final n = nameCtrl.text.trim();
                                if (n.isEmpty) return _toast('Enter a template name.');
                                setDlgState(() => saving = true);
                                try {
                                  final slug = n
                                      .toLowerCase()
                                      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                                      .replaceAll(RegExp(r'^-|-$'), '');
                                  final id = '${slug.isNotEmpty ? slug : 'tpl'}-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
                                  await widget.state.api.saveTemplate({
                                    'id': id,
                                    'name': n,
                                    'category': category,
                                    'color': color,
                                    'description': descCtrl.text.trim(),
                                    'fields': fields.map((f) => f.toJson()).toList(),
                                  });
                                  await widget.state.refreshState(silent: true);
                                  final created = widget.state.templates.where((t) => t.id == id);
                                  if (created.isNotEmpty) {
                                    widget.state.selectTemplate(created.first);
                                  }
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  _toast('Template saved');
                                } on ApiException catch (e) {
                                  _toast(e.message);
                                } finally {
                                  if (ctx.mounted) setDlgState(() => saving = false);
                                }
                              },
                        child: Text(saving ? 'Saving…' : 'Save template'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<BookingTemplate>>{};
    for (final t in widget.state.templates) {
      grouped.putIfAbsent(t.category.isNotEmpty ? t.category : 'General', () => []).add(t);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Event & Booking Templates',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.state.activeTemplate != null) ...[
                  OutlinedButton(
                    onPressed: () => widget.state.selectTemplate(null),
                    child: const Text('Reset theme'),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton(
                  onPressed: () => _openBuilder(),
                  child: const Text('+ Create custom template'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap any template to apply its theme and title to the app, or tap Book to start a reservation.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 14),
        const Text('Start a new template', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          width: 200,
          height: 148,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openBuilder(),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.brand, width: 1.6),
              ),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, size: 38, color: AppColors.brand),
                    SizedBox(height: 8),
                    Text(
                      'Create own template',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Custom fields & theme color',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...grouped.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.key, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.92,
                ),
                itemCount: entry.value.length,
                itemBuilder: (ctx, i) {
                  final t = entry.value[i];
                  final accent = _parseHex(t.color);
                  final isActive = widget.state.activeTemplateId == t.id;
                  final canDel = t.id != 'blank' && (widget.state.isAdmin || t.by == widget.state.myIts);
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => widget.state.selectTemplate(t),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      shape: isActive
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: accent, width: 2),
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 54,
                            color: AppColors.paper,
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(height: 4, width: 85, color: AppColors.line),
                                const SizedBox(height: 4),
                                Container(height: 4, width: 55, color: AppColors.line),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    t.description.isNotEmpty
                                        ? t.description
                                        : '${t.fields.length} custom fields',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    widget.state.selectTemplate(t);
                                    showBookingDialog(
                                      context,
                                      widget.state,
                                      date: widget.state.selectedDate,
                                      templateId: t.id,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    minimumSize: Size.zero,
                                  ),
                                  child: const Text('Book', style: TextStyle(fontSize: 11)),
                                ),
                                const SizedBox(width: 4),
                                OutlinedButton(
                                  onPressed: () => _openBuilder(cloneFrom: t),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    minimumSize: Size.zero,
                                  ),
                                  child: const Text('Customize', style: TextStyle(fontSize: 11)),
                                ),
                                if (canDel) ...[
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.badFg),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () async {
                                      await widget.state.api.deleteTemplate(t.id);
                                      await widget.state.refreshState(silent: true);
                                      _toast('Template deleted');
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        }),
      ],
    );
  }
}
