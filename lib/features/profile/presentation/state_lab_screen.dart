import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:provider/provider.dart';

import '../../../core/state/app_providers.dart';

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
                  'One idea, five state tools',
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
                const SizedBox(height: 12),
                BlocProvider<_CounterCubit>(
                  create: (_) => _CounterCubit(),
                  child: const _BlocCounterCard(),
                ),
                const SizedBox(height: 24),
                Text(
                  'Riverpod · block 18',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const _RiverpodLab(),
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

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void increment() => emit(state + 1);
}

class _BlocCounterCard extends StatelessWidget {
  const _BlocCounterCard();

  @override
  Widget build(BuildContext context) => BlocBuilder<_CounterCubit, int>(
    builder: (context, count) => _CounterPanel(
      title: 'BLoC / Cubit',
      description: 'A stream sends new state values to subscribed widgets.',
      count: count,
      onIncrement: context.read<_CounterCubit>().increment,
    ),
  );
}

class _RiverpodLab extends riverpod.ConsumerWidget {
  const _RiverpodLab();

  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    ref.listen<int>(riverpodCounterProvider, (previous, next) {
      if (context.mounted && previous != null && next > previous) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Riverpod counter: $next')));
      }
    });

    final simpleCount = ref.watch(riverpodCounterProvider);
    final notifierCount = ref.watch(riverpodNotifierCounterProvider);
    final tripsCount = ref.watch(
      tripsStateProvider.select((provider) => provider.trips.length),
    );
    final firstTrip = ref.watch(
      tripsStateProvider.select((provider) => provider.trips.firstOrNull),
    );
    final progress = firstTrip == null
        ? 0.0
        : ref.watch(tripPackingProgressProvider(firstTrip.id));
    final asyncValue = ref.watch(riverpodFutureProvider);
    final streamValue = ref.watch(riverpodStreamProvider);

    return Column(
      children: [
        _CounterPanel(
          title: 'StateProvider + listen()',
          description: 'The listener reports changes without rebuilding the whole screen.',
          count: simpleCount,
          onIncrement: () => ref.read(riverpodCounterProvider.notifier).state++,
        ),
        const SizedBox(height: 10),
        _CounterPanel(
          title: 'StateNotifierProvider',
          description:
              'A notifier owns the update method and exposes immutable state.',
          count: notifierCount,
          onIncrement: ref
              .read(riverpodNotifierCounterProvider.notifier)
              .increment,
        ),
        const SizedBox(height: 10),
        _RiverpodInfoCard(
          title: 'select() + family + autoDispose',
          body:
              '$tripsCount trips · first trip packing is ${(progress * 100).round()}%',
        ),
        const SizedBox(height: 10),
        _RiverpodInfoCard(
          title: 'FutureProvider',
          body: asyncValue.when(
            data: (value) => value,
            loading: () => 'Loading…',
            error: (error, _) => 'Failed: $error',
          ),
        ),
        const SizedBox(height: 10),
        _RiverpodInfoCard(
          title: 'StreamProvider',
          body: streamValue.when(
            data: (value) => 'Latest stream tick: $value',
            loading: () => 'Waiting for the first event…',
            error: (error, _) => 'Failed: $error',
          ),
        ),
      ],
    );
  }
}

class _RiverpodInfoCard extends StatelessWidget {
  const _RiverpodInfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Theme.of(context).dividerColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(body, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
