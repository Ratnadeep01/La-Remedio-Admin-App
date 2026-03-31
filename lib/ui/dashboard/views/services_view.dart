import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/service_models.dart';
import '../../../../providers/service_provider.dart';

class ServicesView extends StatefulWidget {
  const ServicesView({super.key});

  @override
  State<ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<ServicesView> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (mounted) {
        context.read<ServiceProvider>().loadOverview();
      }
    });
  }

  void _showAddServiceWizard() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ServiceWizardDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final isSmall = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            spacing: 16,
            children: [
              Text(
                'Services Catalog',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              ElevatedButton.icon(
                onPressed: provider.isLoading ? null : _showAddServiceWizard,
                icon: const Icon(Icons.add),
                label: const Text('Add Service'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (provider.isLoading && provider.services.isEmpty)
            const Center(child: CircularProgressIndicator()),
          if (!provider.isLoading && provider.services.isEmpty)
            const Text(
              'No services added yet. Select from defaults or create a custom one.',
            ),

          if (provider.services.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: provider.services.length,
                itemBuilder: (context, index) {
                  final s = provider.services[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ExpansionTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.asset(
                          _getServiceImage(s.name),
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.spa),
                        ),
                      ),
                      title: Text(
                        s.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: provider.isLoading
                            ? null
                            : () => provider.deleteService(s.id),
                      ),
                      children: [
                        if (s.categories.isNotEmpty)
                          ...s.categories.map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(left: 16.0),
                              child: ExpansionTile(
                                title: Text(
                                  c.title,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.secondary,
                                  ),
                                ),
                                children: c.subCategories
                                    .map((sc) => _SubCatTile(sc, provider))
                                    .toList(),
                              ),
                            ),
                          ),
                        if (s.directSubCategories.isNotEmpty)
                          ...s.directSubCategories.map(
                            (sc) => Padding(
                              padding: const EdgeInsets.only(left: 16.0),
                              child: _SubCatTile(sc, provider),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  String _getServiceImage(String name) {
    String n = name.toLowerCase();
    if (n.contains('hair')) return 'assets/images/saloon.png';
    if (n.contains('spa')) return 'assets/images/spa.png';
    if (n.contains('clinic')) return 'assets/images/clinics.png';
    if (n.contains('skin') || n.contains('derm'))
      return 'assets/images/dermitologist.png';
    return 'assets/images/saloon.png';
  }
}

class _SubCatTile extends StatelessWidget {
  final SubCategoryNode sc;
  final ServiceProvider provider;
  const _SubCatTile(this.sc, this.provider);

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(
        sc.title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        'Price: \$${sc.price} | For: ${sc.gender.toUpperCase()}\n${sc.description ?? ''}',
      ),
      children: [
        if (sc.customisables.isEmpty)
          ListTile(
            title: const Text(
              'No Add-ons',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: TextButton.icon(
              icon: const Icon(Icons.add, size: 14),
              label: const Text(
                'Enable Customization',
                style: TextStyle(fontSize: 11),
              ),
              onPressed: provider.isLoading
                  ? null
                  : () => provider.createCustomisable(sc.id, 'Add-ons'),
            ),
          ),
        ...sc.customisables.map(
          (g) => Padding(
            padding: const EdgeInsets.only(left: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      g.shortTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      onPressed: provider.isLoading
                          ? null
                          : () => _showAddItemDialog(context, g.id),
                    ),
                  ],
                ),
                ...g.items.map(
                  (item) => ListTile(
                    dense: true,
                    title: Text(item.itemName),
                    trailing: Text('+\$${item.startingPrice}'),
                    onLongPress: provider.isLoading
                        ? null
                        : () => provider.deleteCustomisableItem(item.id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAddItemDialog(BuildContext context, String groupId) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    bool isSavingLocal = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSavingLocal) const LinearProgressIndicator(),
              const SizedBox(height: 8),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Extra Price'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSavingLocal ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSavingLocal
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final price = double.tryParse(priceCtrl.text) ?? 0.0;
                      if (name.isEmpty) return;

                      setDialogState(() => isSavingLocal = true);
                      try {
                        await provider.createCustomisableItem(
                          groupId,
                          name,
                          price,
                        );
                        if (context.mounted) Navigator.of(context).pop();
                      } catch (e) {
                        setDialogState(() => isSavingLocal = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      }
                    },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceWizardDialog extends StatefulWidget {
  const _ServiceWizardDialog();
  @override
  State<_ServiceWizardDialog> createState() => _ServiceWizardState();
}

class _ServiceWizardState extends State<_ServiceWizardDialog> {
  int _step = 1;
  String? _selectedDefaultId;
  final _customNameController = TextEditingController();
  bool _isCustom = false;
  bool _hasCategories = false;
  final _catNameController = TextEditingController();
  final _subCatFormKey = GlobalKey<FormState>();
  final _subTitleController = TextEditingController();
  final _subDescController = TextEditingController();
  final _subPriceController = TextEditingController();
  String _subGender = 'both';
  bool _isSaving = false;

  void _next() {
    if (_step == 1) {
      if (!_isCustom && _selectedDefaultId == null) return;
      if (_isCustom && _customNameController.text.trim().isEmpty) return;
    }
    if (_step == 2) {
      if (_hasCategories && _catNameController.text.trim().isEmpty) return;
    }
    setState(() => _step++);
  }

  void _submit() async {
    if (!_subCatFormKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<ServiceProvider>();

    try {
      final name = _isCustom
          ? _customNameController.text.trim()
          : provider.defaultServices.firstWhere(
              (e) => e['id'] == _selectedDefaultId,
            )['name'];

      final data = {
        'defaultServiceId': _isCustom ? null : _selectedDefaultId,
        'name': name,
        'isCustom': _isCustom,
        'hasCategories': _hasCategories,
        'categoryTitle': _hasCategories ? _catNameController.text.trim() : null,
        'subTitle': _subTitleController.text.trim(),
        'subDescription': _subDescController.text.trim(),
        'subPrice': double.parse(_subPriceController.text.trim()),
        'subGender': _subGender,
      };

      await provider.createBulkService(data);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSaving) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(48.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Saving Service...'),
            ],
          ),
        ),
      );
    }

    final provider = context.read<ServiceProvider>();
    final defaults = provider.defaultServices;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isSmall ? screenWidth * 0.95 : 500,
          maxHeight: 600,
        ),
        child: Padding(
          padding: EdgeInsets.all(isSmall ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add New Service - Step $_step of 3',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_step == 1) ...[
                        SwitchListTile(
                          title: const Text('Custom Service'),
                          value: _isCustom,
                          onChanged: (v) => setState(() => _isCustom = v),
                        ),
                        const SizedBox(height: 16),
                        if (_isCustom)
                          TextField(
                            controller: _customNameController,
                            decoration: const InputDecoration(
                              labelText: 'Custom Service Name',
                            ),
                          )
                        else
                          DropdownButtonFormField<String>(
                            initialValue: _selectedDefaultId,
                            decoration: const InputDecoration(
                              labelText: 'Select Default Service',
                            ),
                            items: defaults
                                .map(
                                  (d) => DropdownMenuItem<String>(
                                    value: d['id'],
                                    child: Text(d['name']),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedDefaultId = v),
                          ),
                      ],
                      if (_step == 2) ...[
                        const Text(
                          'Does this service have broad categories? (e.g. "Hair Care" -> "Haircuts")',
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: const Text('Uses Categories'),
                          value: _hasCategories,
                          onChanged: (v) => setState(() => _hasCategories = v),
                        ),
                        if (_hasCategories)
                          TextField(
                            controller: _catNameController,
                            decoration: const InputDecoration(
                              labelText: 'Category Title (e.g. Haircuts)',
                            ),
                          ),
                      ],
                      if (_step == 3) ...[
                        const Text(
                          'Create the actual actionable sub-category service:',
                        ),
                        const SizedBox(height: 16),
                        Form(
                          key: _subCatFormKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _subTitleController,
                                decoration: const InputDecoration(
                                  labelText: 'Title (e.g. Buzz Cut)',
                                ),
                                validator: (v) =>
                                    v!.isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _subDescController,
                                decoration: const InputDecoration(
                                  labelText: 'Description',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _subPriceController,
                                decoration: const InputDecoration(
                                  labelText: 'Price',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                    double.tryParse(v ?? '') == null
                                    ? 'Invalid price'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _subGender,
                                decoration: const InputDecoration(
                                  labelText: 'Gender',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'both',
                                    child: Text('Both'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'male',
                                    child: Text('Male'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'female',
                                    child: Text('Female'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _subGender = v!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                  const Spacer(),
                  if (_step > 1)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  const SizedBox(width: 8),
                  if (_step < 3)
                    ElevatedButton(onPressed: _next, child: const Text('Next')),
                  if (_step == 3)
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Create Hierarchy'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
