import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/outlet_models.dart';
import '../../../../providers/business_provider.dart';
import '../../../../providers/outlet_provider.dart';

class OutletsView extends StatefulWidget {
  const OutletsView({super.key});

  @override
  State<OutletsView> createState() => _OutletsViewState();
}

class _OutletsViewState extends State<OutletsView> {
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      context.read<OutletProvider>().loadOutlets();
      _isInit = true;
    }
  }

  void _showOutletDialog([Outlet? existing]) {
    final businessId = context.read<BusinessProvider>().business?.id;
    if (businessId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please save your Profile first')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) =>
          _OutletFormDialog(outlet: existing, businessId: businessId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OutletProvider>();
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
                'Outlets',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              ElevatedButton.icon(
                onPressed: () => _showOutletDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Outlet'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (provider.isLoading) const CircularProgressIndicator(),
          if (!provider.isLoading && provider.outlets.isEmpty)
            const Text('No outlets found. Add one to get started.'),
          if (!provider.isLoading && provider.outlets.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: provider.outlets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final out = provider.outlets[index];
                  return Card(
                    child: ListTile(
                      contentPadding: EdgeInsets.all(isSmall ? 12 : 16),
                      title: Text(
                        out.name ?? out.addressLine1 ?? 'Unnamed Outlet',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${out.contactNumber}\n${out.city ?? ''}, ${out.state ?? ''}',
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showOutletDialog(out),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await provider.deleteOutlet(out.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _OutletFormDialog extends StatefulWidget {
  final Outlet? outlet;
  final String businessId;

  const _OutletFormDialog({this.outlet, required this.businessId});

  @override
  State<_OutletFormDialog> createState() => _OutletFormDialogState();
}

class _OutletFormDialogState extends State<_OutletFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  double? _lat;
  double? _lng;
  bool _isLoadingGeo = false;

  @override
  void initState() {
    super.initState();
    if (widget.outlet != null) {
      final o = widget.outlet!;
      _nameController.text = o.name ?? '';
      _contactController.text = o.contactNumber;
      _address1Controller.text = o.addressLine1 ?? '';
      _address2Controller.text = o.addressLine2 ?? '';
      _cityController.text = o.city ?? '';
      _stateController.text = o.state ?? '';
      _pincodeController.text = o.pincode ?? '';
      _lat = o.latitude;
      _lng = o.longitude;
    }
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _isLoadingGeo = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied)
          throw 'Location permissions denied';
      }

      if (permission == LocationPermission.deniedForever)
        throw 'Location permissions permanently denied';

      Position p = await Geolocator.getCurrentPosition();
      setState(() {
        _lat = p.latitude;
        _lng = p.longitude;
      });

      // Reverse geocoding using Nominatim
      final res = await Dio().get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'lat': p.latitude,
          'lon': p.longitude,
          'format': 'json',
          'addressdetails': 1,
        },
      );

      if (res.data != null && res.data['address'] != null) {
        final addr = res.data['address'];
        setState(() {
          _address1Controller.text =
              addr['road'] ?? addr['suburb'] ?? addr['neighbourhood'] ?? '';
          _cityController.text =
              addr['city'] ??
              addr['town'] ??
              addr['village'] ??
              addr['county'] ??
              '';
          _stateController.text = addr['state'] ?? '';
          _pincodeController.text = addr['postcode'] ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoadingGeo = false);
    }
  }

  Future<List<Map<String, dynamic>>> _searchAddress(String query) async {
    if (query.length < 3) return [];
    try {
      // Mock/OSM Nominatim API due to lacking Google API key
      final res = await Dio().get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': 1,
          'limit': 5,
        },
      );
      List<dynamic> data = res.data;
      return data.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      return [];
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'contactNumber': _contactController.text.trim(),
      'addressLine1': _address1Controller.text.trim(),
      'addressLine2': _address2Controller.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'latitude': _lat,
      'longitude': _lng,
    };

    try {
      if (widget.outlet == null) {
        await context.read<OutletProvider>().createOutlet(data);
      } else {
        await context.read<OutletProvider>().updateOutlet(
          widget.outlet!.id,
          data,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isSmall ? screenWidth * 0.95 : 600,
        ),
        child: Container(
          padding: EdgeInsets.all(isSmall ? 16 : 32),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.outlet == null ? 'Add Outlet' : 'Edit Outlet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),

                  // Name & Contact
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Outlet Name (e.g. Downtown Branch)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _contactController,
                    decoration: const InputDecoration(
                      labelText: 'Contact Number (*)',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),

                  // Auto fetch / Search
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isLoadingGeo ? null : _fetchCurrentLocation,
                        icon: _isLoadingGeo
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.gps_fixed),
                        label: const Text('Auto-Fetch GPS'),
                      ),
                      SizedBox(
                        width: 300,
                        child: TypeAheadField<Map<String, dynamic>>(
                          builder: (context, controller, focusNode) {
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: const InputDecoration(
                                labelText: 'Search Address (Debounced API)',
                                prefixIcon: Icon(Icons.search),
                              ),
                            );
                          },
                          itemBuilder: (context, suggestion) {
                            return ListTile(
                              title: Text(suggestion['display_name'] ?? ''),
                              subtitle: Text(
                                'Lat: ${suggestion['lat']}, Lng: ${suggestion['lon']}',
                              ),
                            );
                          },
                          onSelected: (suggestion) {
                            setState(() {
                              _lat = double.tryParse(
                                suggestion['lat'].toString(),
                              );
                              _lng = double.tryParse(
                                suggestion['lon'].toString(),
                              );

                              final addr = suggestion['address'];
                              if (addr != null) {
                                _address1Controller.text =
                                    addr['road'] ?? addr['suburb'] ?? '';
                                _cityController.text =
                                    addr['city'] ?? addr['town'] ?? '';
                                _stateController.text = addr['state'] ?? '';
                                _pincodeController.text =
                                    addr['postcode'] ?? '';
                              }
                            });
                          },
                          suggestionsCallback: (pattern) async {
                            return await _searchAddress(pattern);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_lat != null && _lng != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Captured GPS: $_lat, $_lng',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Manual Address Fields
                  TextFormField(
                    controller: _address1Controller,
                    decoration: const InputDecoration(
                      labelText: 'Address Line 1',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address2Controller,
                    decoration: const InputDecoration(
                      labelText: 'Address Line 2 (Optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _pincodeController,
                    decoration: const InputDecoration(labelText: 'Pincode'),
                  ),

                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _save,
                        child: const Text('Save Outlet'),
                      ),
                    ],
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
