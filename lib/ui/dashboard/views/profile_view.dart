import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/business_provider.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _aboutController = TextEditingController();
  String _selectedType = 'salon';
  String? _selectedSubCategory;

  final List<String> _businessTypes = ['salon', 'spa', 'clinic'];
  final Map<String, List<String>> _subCategoryOptions = {
    'salon': ['Unisex', 'Mens', 'Ladies'],
    'spa': ['Unisex', 'Mens', 'Ladies'],
    'clinic': ['Dermatologist', 'Hair Specialist', 'Dentist'],
  };
  final List<String> _availableAmenities = [
    'AC', 'Car Parking', 'Credit Card', 'Free WiFi', 'Waiting Lounge'
  ];
  
  List<String> _selectedAmenities = [];
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final provider = context.read<BusinessProvider>();
      // Load if null
      if (provider.business == null) {
        provider.loadBusiness().then((_) {
          _populateFields(provider);
        });
      } else {
        _populateFields(provider);
      }
      _isInit = true;
    }
  }

  void _populateFields(BusinessProvider provider) {
    if (provider.business != null) {
      setState(() {
        _nameController.text = provider.business!.name;
        _aboutController.text = provider.business!.about ?? '';
        _selectedType = provider.business!.type;
        _selectedSubCategory = provider.business!.subCategory;
        _selectedAmenities = provider.business!.amenities.map((e) => e.name).toList();
      });
    } else {
      // Clear fields for new profile
      setState(() {
        _nameController.clear();
        _aboutController.clear();
        _selectedType = 'salon';
        _selectedSubCategory = null;
        _selectedAmenities = [];
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BusinessProvider>();
    try {
      await provider.saveBusiness(_nameController.text.trim(), _selectedType, _aboutController.text.trim(), _selectedSubCategory);
      await provider.updateAmenities(_selectedAmenities);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BusinessProvider>();
    
    if (provider.isLoading && provider.business == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 600 ? 16 : 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Business Profile', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 32),
            
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Business Name', hintText: 'My Awesome Salon'),
              validator: (val) => val == null || val.isEmpty ? 'Requires a name' : null,
            ),
            const SizedBox(height: 24),
            
            // Type dropdown
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: 'Business Type'),
              items: _businessTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.toUpperCase()),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedType = val;
                    // Reset subcategory when type changes
                    _selectedSubCategory = null;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            
            // Sub Category dropdown
            DropdownButtonFormField<String>(
              value: _selectedSubCategory,
              decoration: const InputDecoration(labelText: 'Sub Category'),
              items: (_subCategoryOptions[_selectedType] ?? []).map((sub) {
                return DropdownMenuItem(
                  value: sub,
                  child: Text(sub),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedSubCategory = val);
              },
            ),
            const SizedBox(height: 24),
            
            // About
            TextFormField(
              controller: _aboutController,
              decoration: const InputDecoration(labelText: 'About (Optional)', hintText: 'Short description...'),
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            
            // Amenities
            Text('Amenities', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableAmenities.map((amenity) {
                final isSelected = _selectedAmenities.contains(amenity);
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  selectedColor: Theme.of(context).colorScheme.primary.withAlpha(50),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _selectedAmenities.add(amenity);
                      } else {
                        _selectedAmenities.remove(amenity);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 48),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: provider.isLoading ? null : _saveProfile,
                child: provider.isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text('Save Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
