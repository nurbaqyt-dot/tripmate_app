import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trip_utils/trip_utils.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/cover_preset.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/trip.dart';

class NewTripScreen extends StatefulWidget {
  const NewTripScreen({super.key});

  @override
  State<NewTripScreen> createState() => _NewTripScreenState();
}

class _NewTripScreenState extends State<NewTripScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _cityFocus = FocusNode();
  final FocusNode _budgetFocus = FocusNode();
  final FocusNode _noteFocus = FocusNode();
  late DateTime _startDate;
  late DateTime _endDate;
  String _country = 'Italy';
  String _coverId = 'amalfi';

  static const List<String> _countries = [
    'Canada',
    'France',
    'Greece',
    'Iceland',
    'Italy',
    'Japan',
    'Morocco',
    'Switzerland',
    'United States',
  ];

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _startDate = DateTime(today.year, today.month, today.day + 14);
    _endDate = DateTime(today.year, today.month, today.day + 19);
    _syncDateLabels();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _budgetController.dispose();
    _noteController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _nameFocus.dispose();
    _cityFocus.dispose();
    _budgetFocus.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _syncDateLabels() {
    _startDateController.text = TripDateUtils.formatDate(_startDate);
    _endDateController.text = TripDateUtils.formatDate(_endDate);
  }

  Future<void> _pickDate({required bool isStartDate}) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: isStartDate
          ? DateTime(
              DateTime.now().year,
              DateTime.now().month,
              DateTime.now().day,
            )
          : _startDate,
      lastDate: DateTime(2100),
    );
    if (!mounted || selectedDate == null) return;

    setState(() {
      if (isStartDate) {
        _startDate = selectedDate;
        if (_endDate.isBefore(_startDate)) {
          _endDate = DateTime(
            _startDate.year,
            _startDate.month,
            _startDate.day + 1,
          );
        }
      } else {
        _endDate = selectedDate;
      }
      _syncDateLabels();
    });
  }

  Future<void> _chooseCover() async {
    // Блок 5.5: используем результат из именованного маршрута.
    final selection = await Navigator.of(context)
        .pushNamed<CoverPreset>(AppRoutes.chooseCover, arguments: _coverId);
    if (!mounted || selection == null) return;
    setState(() => _coverId = selection.id);
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? _validateBudget(String? value) {
    final amount = double.tryParse((value ?? '').trim());
    if (amount == null) return 'Enter a budget';
    if (amount <= 0) return 'Budget must be greater than zero';
    return null;
  }

  String? _validateStartDate(String? _) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (_startDate.isBefore(todayOnly)) return 'Choose today or a later date';
    return null;
  }

  String? _validateEndDate(String? _) {
    if (!_endDate.isAfter(_startDate)) {
      return 'The return date must be after the departure date';
    }
    return null;
  }

  void _saveTrip() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final trip = Trip(
      id: _uuid.v4(),
      title: _nameController.text.trim(),
      country: _country,
      city: _cityController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budgetController.text.trim()),
      coverId: _coverId,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    // Блок 6.2: возвращаем созданную модель; хранение добавится в блоке 10.
    Navigator.pop<Trip>(context, trip);
  }

  @override
  Widget build(BuildContext context) {
    final preset = CoverPreset.fromId(_coverId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New trip'),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Text(
                    'Start with the essentials',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a destination, dates and a budget. You can change them later.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    nextFocusNode: _cityFocus,
                    label: 'Trip name',
                    validator: _requiredText,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.luggage_outlined,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _country,
                    decoration: _dropdownDecoration(context, 'Country'),
                    items: _countries
                        .map(
                          (country) => DropdownMenuItem<String>(
                            value: country,
                            child: Text(country),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _country = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _cityController,
                    focusNode: _cityFocus,
                    nextFocusNode: _budgetFocus,
                    label: 'City or region',
                    validator: _requiredText,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _startDateController,
                          label: 'Departure',
                          validator: _validateStartDate,
                          readOnly: true,
                          onTap: () => _pickDate(isStartDate: true),
                          prefixIcon: Icons.calendar_today_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _endDateController,
                          label: 'Return',
                          validator: _validateEndDate,
                          readOnly: true,
                          onTap: () => _pickDate(isStartDate: false),
                          prefixIcon: Icons.event_available_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _budgetController,
                    focusNode: _budgetFocus,
                    nextFocusNode: _noteFocus,
                    label: 'Budget in USD',
                    validator: _validateBudget,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    prefixIcon: Icons.account_balance_wallet_outlined,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _noteController,
                    focusNode: _noteFocus,
                    label: 'Note (optional)',
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.notes_rounded,
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _chooseCover,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: preset.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.photo_outlined,
                              color: preset.accent,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cover style',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium,
                                ),
                                Text(
                                  preset.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: 'Create trip',
                    icon: Icons.add_rounded,
                    onPressed: _saveTrip,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(BuildContext context, String label) {
    final borderRadius = BorderRadius.circular(16);
    final border = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    );

    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.public_rounded),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
      ),
    );
  }
}
