import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StateLabScreen extends StatefulWidget {
  const StateLabScreen({super.key});

  @override
  State<StateLabScreen> createState() => _StateLabScreenState();
}

class _StateLabScreenState extends State<StateLabScreen> {
  final CounterProvider _providerCounter = CounterProvider();

  @override
  void dispose() {
    _providerCounter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('State lab'),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'One value, three ways',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Each counter updates when you tap its button. Compare where its state lives.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                const _SetStateCounterCard(),
                const SizedBox(height: 12),
                const _InheritedCounterCard(),
                const SizedBox(height: 12),
                ChangeNotifierProvider<CounterProvider>.value(
                  value: _providerCounter,
                  child: const _ProviderCounterCard(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SetStateCounterCard extends StatefulWidget {
  const _SetStateCounterCard();

  @override
  State<_SetStateCounterCard> createState() => _SetStateCounterCardState();
}

class _SetStateCounterCardState extends State<_SetStateCounterCard> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return _CounterPanel(
      title: 'setState',
      description: 'Local to this widget. Good for short-lived screen state.',
      count: _count,
      onIncrement: () => setState(() => _count++),
    );
  }
}

class _InheritedCounterCard extends StatefulWidget {
  const _InheritedCounterCard();

  @override
  State<_InheritedCounterCard> createState() => _InheritedCounterCardState();
}

class _InheritedCounterCardState extends State<_InheritedCounterCard> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return _CounterScope(
      count: _count,
      increment: () => setState(() => _count++),
      child: const _InheritedCounterContent(),
    );
  }
}

class _InheritedCounterContent extends StatelessWidget {
  const _InheritedCounterContent();

  @override
  Widget build(BuildContext context) {
    final scope = _CounterScope.of(context);
    return _CounterPanel(
      title: 'InheritedWidget',
      description: 'Shares a value through the widget tree.',
      count: scope.count,
      onIncrement: scope.increment,
    );
  }
}

class _CounterScope extends InheritedWidget {
  const _CounterScope({
    required this.count,
    required this.increment,
    required super.child,
  });

  final int count;
  final VoidCallback increment;

  static _CounterScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_CounterScope>();
    if (scope == null) throw StateError('CounterScope is missing');
    return scope;
  }

  @override
  bool updateShouldNotify(_CounterScope oldWidget) => count != oldWidget.count;
}

class CounterProvider extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

class _ProviderCounterCard extends StatelessWidget {
  const _ProviderCounterCard();

  @override
  Widget build(BuildContext context) {
    return Selector<CounterProvider, int>(
      selector: (context, counter) => counter.count,
      builder: (context, count, _) => _CounterPanel(
        title: 'Provider',
        description: 'Shares state with widgets that subscribe to it.',
        count: count,
        onIncrement: context.read<CounterProvider>().increment,
      ),
    );
  }
}

class _CounterPanel extends StatelessWidget {
  const _CounterPanel({
    required this.title,
    required this.description,
    required this.count,
    required this.onIncrement,
  });

  final String title;
  final String description;
  final int count;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(description, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$count', style: theme.textTheme.headlineLarge),
          IconButton.filledTonal(
            onPressed: onIncrement,
            tooltip: 'Increment $title counter',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
