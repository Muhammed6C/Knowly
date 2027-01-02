import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/matiere_detail_state.dart';

class AddNotionResult {
  const AddNotionResult({required this.title, required this.dossierName});

  final String title;
  final String dossierName;
}

class AddNotionSheet extends StatefulWidget {
  const AddNotionSheet({super.key, required this.categories});

  final List<String> categories;

  @override
  State<AddNotionSheet> createState() => _AddNotionSheetState();
}

class _AddNotionSheetState extends State<AddNotionSheet> {
  final _titleController = TextEditingController();
  final _customCategoryController = TextEditingController();
  late String _selectedCategory;
  bool _useCustomCategory = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.isNotEmpty
        ? widget.categories.first
        : 'Général';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  String get _effectiveCategory {
    if (_useCustomCategory) {
      final custom = _customCategoryController.text.trim();
      return custom.isEmpty ? 'Général' : custom;
    }
    return _selectedCategory;
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Entre un titre pour la notion');
      return;
    }
    Navigator.of(context)
        .pop(AddNotionResult(title: title, dossierName: _effectiveCategory));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final category = _effectiveCategory;
    final previewAsset = DossierIllustration.assetFor(category);
    final previewBg = DossierIllustration.bgColorFor(category);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: KnowlyColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: KnowlyColors.softBlue,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: previewBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(previewAsset, fit: BoxFit.contain),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nouvelle notion',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: KnowlyColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Illustration choisie selon la catégorie',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: KnowlyColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: true,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                labelText: 'Titre de la notion',
                hintText: 'Ex. Diagonalisation orthogonale',
                errorText: _errorText,
                filled: true,
                fillColor: KnowlyColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Catégorie (dossier)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KnowlyColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in widget.categories)
                  ChoiceChip(
                    label: Text(cat),
                    selected: !_useCustomCategory && _selectedCategory == cat,
                    selectedColor: KnowlyColors.textPrimary,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: !_useCustomCategory && _selectedCategory == cat
                          ? Colors.white
                          : KnowlyColors.textPrimary,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _useCustomCategory = false;
                        _selectedCategory = cat;
                      });
                    },
                  ),
                ChoiceChip(
                  label: const Text('Autre…'),
                  selected: _useCustomCategory,
                  selectedColor: KnowlyColors.coral,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _useCustomCategory
                        ? Colors.white
                        : KnowlyColors.textPrimary,
                  ),
                  onSelected: (_) {
                    setState(() => _useCustomCategory = true);
                  },
                ),
              ],
            ),
            if (_useCustomCategory) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _customCategoryController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Nom de la nouvelle catégorie',
                  hintText: 'Ex. Probabilités',
                  filled: true,
                  fillColor: KnowlyColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: KnowlyColors.coral,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'Ajouter la notion',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
