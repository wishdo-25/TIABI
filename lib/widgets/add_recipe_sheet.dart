import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/tiabi_theme.dart';
import '../services/api_service.dart';

class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key});

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  int _step = 0;

  String? _selectedCategory;
  File? _selectedImage;

  bool _isSubmitting = false;

  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _ingredientsCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _budgetCtrl.dispose();
    _ingredientsCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // INPUT STYLE
  // --------------------------------------------------

  InputDecoration _roundedInput(String hint, {int maxLines = 1}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: maxLines > 1 ? 12 : 10,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(maxLines > 1 ? 14 : 20),
          borderSide: const BorderSide(color: TiabiColors.borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(maxLines > 1 ? 14 : 20),
          borderSide: const BorderSide(
            color: TiabiColors.forestGreen,
            width: 1.4,
          ),
        ),
      );

  // --------------------------------------------------
  // STEP INDICATORS
  // --------------------------------------------------

  Widget _stepDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (i) {
        final active = i == _step;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? TiabiColors.forestGreen : TiabiColors.borderGrey,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  // --------------------------------------------------
  // PICK RECIPE PHOTO
  // --------------------------------------------------

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();

      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null && mounted) {
        // Check the image MIME type
        final mimeType = pickedFile.mimeType;

        if (mimeType != 'image/jpeg' &&
            mimeType != 'image/png' &&
            mimeType != 'image/webp') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a JPG, PNG, or WEBP image.'),
            ),
          );
          return;
        }

        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not select image: $e')));
    }
  }

  // --------------------------------------------------
  // VALIDATE FIRST STEP
  // --------------------------------------------------

  void _goToNextStep() {
    if (_nameCtrl.text.trim().isEmpty ||
        _selectedCategory == null ||
        _durationCtrl.text.trim().isEmpty ||
        _budgetCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all recipe details')),
      );
      return;
    }

    final duration = int.tryParse(_durationCtrl.text.trim());
    final budget = double.tryParse(_budgetCtrl.text.trim());

    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid duration in minutes'),
        ),
      );
      return;
    }

    if (budget == null || budget < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget')),
      );
      return;
    }

    setState(() {
      _step = 1;
    });
  }

  // --------------------------------------------------
  // SUBMIT RECIPE TO BACKEND
  // --------------------------------------------------

  Future<void> _submitRecipe() async {
    if (_ingredientsCtrl.text.trim().isEmpty ||
        _stepsCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter ingredients and preparation steps'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ApiService.createRecipe(
        recipename: _nameCtrl.text.trim(),
        category: _selectedCategory!.toLowerCase(),
        duration: int.parse(_durationCtrl.text.trim()),
        budget: double.parse(_budgetCtrl.text.trim()),
        ingredients: _ingredientsCtrl.text.trim(),
        steps: _stepsCtrl.text.trim(),
        photo: _selectedImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recipe created successfully!')),
      );

      // Return true so the previous screen can refresh its recipes.
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // PHOTO UPLOAD WIDGET
  // --------------------------------------------------

  Widget _photoPicker() {
    return Center(
      child: InkWell(
        onTap: _isSubmitting ? null : _pickImage,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 138,
          height: 112,
          decoration: BoxDecoration(
            color: TiabiColors.softMint,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF9BB8A4)),
          ),
          child: _selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    _selectedImage!,
                    width: 138,
                    height: 112,
                    fit: BoxFit.cover,
                  ),
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 32,
                      color: TiabiColors.forestGreen,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Upload Photo',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: TiabiColors.forestGreen,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // STEP 1: RECIPE INFORMATION
  // --------------------------------------------------

  Widget _firstStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _photoPicker(),

        const SizedBox(height: 12),

        const Text(
          'Recipe name',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 6),

        TextField(
          controller: _nameCtrl,
          decoration: _roundedInput('Enter recipe name'),
          textCapitalization: TextCapitalization.sentences,
        ),

        const SizedBox(height: 10),

        const Text(
          'Category',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 6),

        DropdownButtonFormField<String>(
          value: _selectedCategory,
          hint: const Text(
            'Category',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),
          decoration: _roundedInput('Category'),
          items: const ['Breakfast', 'Lunch', 'Dinner', 'Dessert'].map((c) {
            return DropdownMenuItem(value: c, child: Text(c));
          }).toList(),
          onChanged: (v) {
            setState(() {
              _selectedCategory = v;
            });
          },
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Duration (minutes)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 6),

                  TextField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _roundedInput('e.g. 30'),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Budget (DA)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 6),

                  TextField(
                    controller: _budgetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _roundedInput('e.g. 500'),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        _stepDots(),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 40,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _goToNextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: TiabiColors.forestGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'Next',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // STEP 2: INGREDIENTS AND PREPARATION
  // --------------------------------------------------

  Widget _secondStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ingredients',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 6),

        TextField(
          controller: _ingredientsCtrl,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: _roundedInput(
            'Example:\n2 eggs\n200g flour\n1 cup milk\nSalt to taste',
            maxLines: 4,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'How to prepare',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 6),

        TextField(
          controller: _stepsCtrl,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: _roundedInput(
            'Write the preparation steps...',
            maxLines: 4,
          ),
        ),

        const SizedBox(height: 14),

        _stepDots(),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: OutlinedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          setState(() {
                            _step = 0;
                          });
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TiabiColors.forestGreen,
                    side: const BorderSide(color: TiabiColors.forestGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Back',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRecipe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TiabiColors.forestGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Post',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + inset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Color(0xFF1F2937)),
              ),
            ),

            if (_step == 0) _firstStep() else _secondStep(),
          ],
        ),
      ),
    );
  }
}
