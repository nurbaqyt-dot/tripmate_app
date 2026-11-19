import 'package:flutter/material.dart';

import '../../../core/models/cover_preset.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/cover_preset_tile.dart';

class CoverPickerScreen extends StatefulWidget {
  const CoverPickerScreen({required this.initialCoverId, super.key});

  final String initialCoverId;

  @override
  State<CoverPickerScreen> createState() => _CoverPickerScreenState();
}

class _CoverPickerScreenState extends State<CoverPickerScreen> {
  late String _selectedCoverId;

  CoverPreset get _selectedPreset => CoverPreset.fromId(_selectedCoverId);

  @override
  void initState() {
    super.initState();
    _selectedCoverId = widget.initialCoverId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose cover'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      itemCount: CoverPreset.values.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 180,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemBuilder: (context, index) {
                        final preset = CoverPreset.values[index];
                        return CoverPresetTile(
                          preset: preset,
                          isSelected: preset.id == _selectedCoverId,
                          onTap: () =>
                              setState(() => _selectedCoverId = preset.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Use ${_selectedPreset.name}',
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.pop(context, _selectedPreset),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
