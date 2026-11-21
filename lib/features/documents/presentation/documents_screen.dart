import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/state/app_providers.dart';
import '../../trips/domain/packing_item.dart';
import '../../trips/domain/trip.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({required this.trip, super.key});

  final Trip trip;

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  static const String _localPage = 'assets/documents/traveler_checklist.html';
  static const Uuid _uuid = Uuid();

  late final bool _canEmbedWebView;
  late final TextEditingController _addressController;
  late final TextEditingController _fallbackItemController;
  WebViewController? _webViewController;
  String? _webError;
  double _progress = 0;
  bool _isLoading = true;
  bool _canGoBack = false;
  bool _canGoForward = false;
  bool _isLocalChecklist = true;
  PackingCategory _fallbackCategory = PackingCategory.documents;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: _localPage);
    _fallbackItemController = TextEditingController();
    _canEmbedWebView =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (_canEmbedWebView) unawaited(_initializeWebView());
  }

  @override
  void dispose() {
    _addressController.dispose();
    _fallbackItemController.dispose();
    super.dispose();
  }

  Future<void> _initializeWebView() async {
    final controller = WebViewController();
    try {
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.addJavaScriptChannel(
        'TripMate',
        onMessageReceived: _handleJavaScriptMessage,
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() {
              _progress = progress / 100;
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (url) {
            if (!mounted) return;
            setState(() {
              _isLocalChecklist = url.contains('traveler_checklist.html');
              _addressController.text = url;
              _webError = null;
              _isLoading = true;
              _progress = 0;
            });
          },
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() {
              _isLocalChecklist = url.contains('traveler_checklist.html');
              _addressController.text = url;
              _isLoading = false;
              _progress = 1;
            });
            unawaited(_refreshBrowserControls());
          },
          onWebResourceError: (error) {
            if (!mounted || error.isForMainFrame != true) return;
            setState(() {
              _webError = 'This page could not be loaded. Check the address or your connection.';
              _isLoading = false;
            });
          },
          onNavigationRequest: (request) {
            final scheme = Uri.tryParse(request.url)?.scheme;
            return const {'http', 'https', 'file', 'data'}.contains(scheme)
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
        ),
      );
      if (!mounted) return;
      setState(() => _webViewController = controller);
      await controller.loadFlutterAsset(_localPage);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _webError = 'Could not start the embedded browser: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshBrowserControls() async {
    final controller = _webViewController;
    if (controller == null) return;
    final canGoBack = await controller.canGoBack();
    final canGoForward = await controller.canGoForward();
    if (!mounted) return;
    setState(() {
      _canGoBack = canGoBack;
      _canGoForward = canGoForward;
    });
  }

  Future<void> _goBack() async {
    final controller = _webViewController;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
      return;
    }
    if (!mounted) return;
    Navigator.maybePop(context);
  }

  Future<void> _goForward() async {
    final controller = _webViewController;
    if (controller == null || !await controller.canGoForward()) return;
    await controller.goForward();
  }

  Future<void> _reloadPage() async {
    final controller = _webViewController;
    if (controller == null) return;
    setState(() {
      _webError = null;
      _isLoading = true;
      _progress = 0;
    });
    await controller.reload();
  }

  Future<void> _openLocalChecklist() async {
    final controller = _webViewController;
    if (controller == null) return;
    setState(() {
      _isLocalChecklist = true;
      _webError = null;
      _isLoading = true;
      _progress = 0;
    });
    await controller.loadFlutterAsset(_localPage);
  }

  Future<void> _hidePageBanners() async {
    final controller = _webViewController;
    if (controller == null) return;
    await controller.runJavaScript('''
      (() => {
        const selectors = [
          '[id*="cookie" i]', '[class*="cookie" i]',
          '[id*="consent" i]', '[class*="consent" i]'
        ];
        document.querySelectorAll(selectors.join(',')).forEach((element) => {
          element.style.display = 'none';
        });
      })();
    ''');
    if (!mounted) return;
    _showMessage('Cookie and consent banners were hidden on this page.');
  }

  Future<void> _loadAddress() async {
    final controller = _webViewController;
    if (controller == null) return;
    FocusScope.of(context).unfocus();
    var address = _addressController.text.trim();
    if (address.isEmpty) return;
    if (!address.contains('://')) address = 'https://$address';
    final uri = Uri.tryParse(address);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showMessage('Enter a valid http or https address.');
      return;
    }
    _addressController.text = uri.toString();
    setState(() {
      _webError = null;
      _isLoading = true;
      _progress = 0;
    });
    await controller.loadRequest(uri);
  }

  Future<void> _loadQuickLink(String address) async {
    _addressController.text = address;
    await _loadAddress();
  }

  void _handleJavaScriptMessage(JavaScriptMessage message) {
    if (!mounted || !_isLocalChecklist) return;
    try {
      final decoded = jsonDecode(message.message);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected an item object.');
      }
      final title = decoded['title'];
      final categoryName = decoded['category'];
      if (title is! String ||
          title.trim().isEmpty ||
          title.trim().length > 80) {
        throw const FormatException('Enter an item name up to 80 characters.');
      }
      final category = PackingCategory.values.firstWhere(
        (item) => item.name == categoryName,
        orElse: () => PackingCategory.other,
      );
      unawaited(_addPackingItem(title.trim(), category));
    } on Object catch (_) {
      _showMessage('TripMate could not read that checklist item.');
    }
  }

  Future<void> _addPackingItem(String title, PackingCategory category) async {
    if (!mounted) return;
    final tripsProvider = ref.read(tripsStateProvider);
    final trip =
        tripsProvider.trips
            .where((item) => item.id == widget.trip.id)
            .firstOrNull ??
        widget.trip;
    final nextPosition = trip.packingItems.fold<int>(
      0,
      (next, item) => item.position >= next ? item.position + 1 : next,
    );
    final item = PackingItem(
      id: _uuid.v4(),
      title: title,
      category: category,
      isDone: false,
      position: nextPosition,
    );
    await tripsProvider.updateTrip(
      trip.copyWith(packingItems: [...trip.packingItems, item]),
    );
    if (mounted) _showMessage('Added “$title” to the packing list.');
  }

  void _addFallbackItem() {
    final title = _fallbackItemController.text.trim();
    if (title.isEmpty) {
      _showMessage('Enter an item name first.');
      return;
    }
    if (title.length > 80) {
      _showMessage('Keep the item name under 80 characters.');
      return;
    }
    unawaited(_addPackingItem(title, _fallbackCategory));
    _fallbackItemController.clear();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        leading: IconButton(
          tooltip: 'Back to trip',
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Hide cookie banners',
            onPressed: _hidePageBanners,
            icon: const Icon(Icons.visibility_off_outlined),
          ),
          IconButton(
            tooltip: 'Refresh page',
            onPressed: _canEmbedWebView ? _reloadPage : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.trip.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  if (_canEmbedWebView) _buildBrowserToolbar(context),
                  if (_canEmbedWebView) ...[
                    const SizedBox(height: 10),
                    _buildQuickLinks(context),
                  ],
                  if (_isLoading && _canEmbedWebView) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: _progress == 0 ? null : _progress,
                    ),
                  ],
                  if (_webError != null && _canEmbedWebView) ...[
                    const SizedBox(height: 10),
                    _buildErrorBanner(context, _webError!),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _canEmbedWebView
                  ? _buildWebView(context)
                  : _buildUnsupportedPreview(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowserToolbar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        IconButton(
          tooltip: 'Browser back',
          onPressed: _canGoBack ? _goBack : null,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        IconButton(
          tooltip: 'Browser forward',
          onPressed: _canGoForward ? _goForward : null,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        Expanded(
          child: TextField(
            controller: _addressController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _loadAddress(),
            decoration: InputDecoration(
              hintText: 'Enter a web address',
              prefixIcon: const Icon(Icons.language_rounded),
              suffixIcon: IconButton(
                tooltip: 'Go to address',
                onPressed: _loadAddress,
                icon: const Icon(Icons.arrow_circle_right_outlined),
              ),
              isDense: true,
              filled: true,
              fillColor: colors.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _QuickLink(
          label: 'Visa',
          icon: Icons.confirmation_number_outlined,
          onPressed: () => _loadQuickLink('https://www.iatatravelcentre.com/'),
        ),
        _QuickLink(
          label: 'Tickets',
          icon: Icons.flight_takeoff_rounded,
          onPressed: () =>
              _loadQuickLink('https://www.google.com/travel/flights'),
        ),
        _QuickLink(
          label: 'Maps',
          icon: Icons.map_outlined,
          onPressed: () => _loadQuickLink('https://maps.google.com/'),
        ),
        _QuickLink(
          label: 'Checklist',
          icon: Icons.checklist_rounded,
          onPressed: _openLocalChecklist,
        ),
      ],
    );
  }

  Widget _buildWebView(BuildContext context) {
    final controller = _webViewController;
    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WebViewWidget(controller: controller);
  }

  Widget _buildUnsupportedPreview(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.public_rounded,
                color: theme.colorScheme.primary,
                size: 30,
              ),
              const SizedBox(height: 12),
              Text('Travel documents', style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'The embedded browser is available in Android, iOS, and macOS app builds. This platform preview can still add items to your packing list.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _fallbackItemController,
                maxLength: 80,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addFallbackItem(),
                decoration: const InputDecoration(
                  labelText: 'Packing list item',
                  hintText: 'For example, travel adapter',
                ),
              ),
              DropdownButtonFormField<PackingCategory>(
                initialValue: _fallbackCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: PackingCategory.values
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(_categoryLabel(category)),
                      ),
                    )
                    .toList(),
                onChanged: (category) {
                  if (category != null) {
                    setState(() => _fallbackCategory = category);
                  }
                },
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _addFallbackItem,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add to packing list'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}

String _categoryLabel(PackingCategory category) => switch (category) {
  PackingCategory.clothing => 'Clothing',
  PackingCategory.documents => 'Documents',
  PackingCategory.electronics => 'Electronics',
  PackingCategory.toiletries => 'Toiletries',
  PackingCategory.other => 'Other',
};
