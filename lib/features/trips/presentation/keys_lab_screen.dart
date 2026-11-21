import 'package:flutter/material.dart';

class KeysLabScreen extends StatefulWidget {
  const KeysLabScreen({super.key});

  @override
  State<KeysLabScreen> createState() => _KeysLabScreenState();
}

class _KeysLabScreenState extends State<KeysLabScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _scrollController = ScrollController();
  final _items = <_KeyDemoItem>[
    _KeyDemoItem('dates', 'Dates'),
    _KeyDemoItem('documents', 'Documents'),
    _KeyDemoItem('charger', 'Charger'),
  ];
  Key _resetCardKey = UniqueKey();

  @override
  void dispose() {
    _nameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keys lab'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              key: const PageStorageKey<String>('keys-lab-scroll'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Keep identity stable',
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Widget configuration creates Elements; Elements own RenderObjects and state. Keys tell Flutter which element belongs to which changing child.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 22),
                _LabCard(
                  title: 'ValueKey · reorderable rows',
                  description: 'Each row keeps its checkbox state when the list order changes.',
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _items.length,
                    onReorderItem: _reorder,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return ListTile(
                        key: ValueKey<String>(item.id),
                        leading: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(Icons.drag_handle_rounded),
                        ),
                        title: Text(item.title),
                        trailing: Checkbox(
                          value: item.checked,
                          onChanged: (value) =>
                              setState(() => item.checked = value ?? false),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _LabCard(
                  title: 'UniqueKey · reset local state',
                  description: 'A new key asks Flutter to discard the old element and build fresh state.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TapCounter(key: _resetCardKey),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _resetCardKey = UniqueKey()),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Reset counter with a new key'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _LabCard(
                  title: 'ObjectKey · object identity',
                  description: 'The key follows this model instance if sibling widgets are inserted around it.',
                  child: Column(
                    children: _items
                        .map(
                          (item) => ListTile(
                            key: ObjectKey(item),
                            leading: const Icon(Icons.inventory_2_outlined),
                            title: Text(item.title),
                            subtitle: Text(
                              item.checked ? 'Packed' : 'Not packed',
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                _LabCard(
                  title: 'GlobalKey · access a form state',
                  description:
                      'Validate the form from an action outside its fields.',
                  child: Form(
                    key: _formKey,
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Trip name',
                            ),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? 'Enter a trip name'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            final valid =
                                _formKey.currentState?.validate() ?? false;
                            if (valid) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Form is valid')),
                              );
                            }
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _LabCard(
                  title: 'PageStorageKey · restore scroll identity',
                  description: 'The ListView above has a stable key, so its offset can be restored when this page is revisited.',
                  child: const Text(
                    'Scroll through the lab, leave the page, then return.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyDemoItem {
  _KeyDemoItem(this.id, this.title);

  final String id;
  final String title;
  bool checked = false;
}

class _TapCounter extends StatefulWidget {
  const _TapCounter({super.key});

  @override
  State<_TapCounter> createState() => _TapCounterState();
}

class _TapCounterState extends State<_TapCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text('Count: $_count'),
      IconButton(
        tooltip: 'Increment counter',
        onPressed: () => setState(() => _count++),
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
    ],
  );
}

class _LabCard extends StatelessWidget {
  const _LabCard({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
