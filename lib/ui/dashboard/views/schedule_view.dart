import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/schedule_provider.dart';
import '../../../../providers/outlet_provider.dart';
import '../../../../data/models/outlet_models.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  String? _selectedOutletId;
  bool _isInit = false;

  // Track pending modifications locally before saving
  final Map<DateTime, Map<String, dynamic>> _modifications = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final outletProvider = context.read<OutletProvider>();
      if (outletProvider.outlets.isEmpty) {
        outletProvider.loadOutlets().then((_) {
          if (mounted) {
            if (outletProvider.outlets.isNotEmpty) {
              setState(() => _selectedOutletId = outletProvider.outlets.first.id);
              _loadSchedules();
              _loadWeeklySchedules();
            } else {
              // Show dialog if still empty after load
              _showNoOutletDialog();
            }
          }
        });
      } else {
        _selectedOutletId = outletProvider.outlets.first.id;
        _loadSchedules();
        _loadWeeklySchedules();
      }
      _isInit = true;
    }
  }

  void _showNoOutletDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('No Outlets Found'),
            content: const Text(
                'You need to create at least one outlet before you can manage schedules. Please head over to the Outlets section.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });
  }

  void _loadSchedules() {
    if (_selectedOutletId != null) {
      _modifications.clear();
      context.read<ScheduleProvider>().loadSchedules(_selectedOutletId!);
    }
  }

  Future<void> _saveChanges() async {
    if (_selectedOutletId == null || _modifications.isEmpty) return;

    final list = _modifications.entries.map((e) {
      return {
        'scheduleDate': "${e.key.year.toString().padLeft(4, '0')}-${e.key.month.toString().padLeft(2, '0')}-${e.key.day.toString().padLeft(2, '0')}",
        'isOpen': e.value['isOpen'],
        'openingTime': e.value['openingTime'],
        'closingTime': e.value['closingTime'],
      };
    }).toList();

    try {
      await context.read<ScheduleProvider>().bulkSetSchedules(_selectedOutletId!, list);
      setState(() {
        _modifications.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Schedules saved successfully'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    }
  }

  Future<TimeOfDay?> _pickTime(BuildContext context, String? current) async {
    TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);
    if (current != null && current.contains(':')) {
      final parts = current.split(':');
      initial = TimeOfDay(hour: int.tryParse(parts[0]) ?? 9, minute: int.tryParse(parts[1]) ?? 0);
    }
    return await showTimePicker(context: context, initialTime: initial);
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return '';
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final outletsProvider = context.watch<OutletProvider>();
    final schedProvider = context.watch<ScheduleProvider>();

    if (!outletsProvider.isLoading && outletsProvider.outlets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No Outlets Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'You must create at least one outlet before you can manage schedules.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // This assumes the parent dashboard can switch tabs/views
                // For now we just show a message or let the user navigate manually
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please go to the Outlets section to add one.')),
                );
              },
              child: const Text('Go to Outlets'),
            ),
          ],
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width < 600 ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 16,
              spacing: 16,
              children: [
                Text('Outlet schedules', style: Theme.of(context).textTheme.headlineMedium),
                if (_selectedTab == 0)
                  ElevatedButton.icon(
                    onPressed: schedProvider.isLoading ? null : _saveWeeklyChanges,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Standard Hours'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: _modifications.isEmpty || schedProvider.isLoading ? null : _saveChanges,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Overrides'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (outletsProvider.outlets.isNotEmpty)
              DropdownButtonFormField<String>(
                value: _selectedOutletId,
                decoration: const InputDecoration(labelText: 'Select Outlet'),
                items: outletsProvider.outlets.map((o) => DropdownMenuItem(value: o.id, child: Text(o.name ?? o.addressLine1 ?? 'Unnamed'))).toList(),
                onChanged: (val) {
                  if (val != null && val != _selectedOutletId) {
                    setState(() => _selectedOutletId = val);
                    _loadSchedules();
                    _loadWeeklySchedules();
                  }
                },
              ),
            const SizedBox(height: 16),

            TabBar(
              onTap: (index) {
                setState(() => _selectedTab = index);
                if (index == 0) _loadWeeklySchedules();
                if (index == 1) _loadSchedules();
              },
              tabs: const [
                Tab(text: 'Standard Hours', icon: Icon(Icons.loop)),
                Tab(text: 'Calendar Overrides', icon: Icon(Icons.calendar_month)),
              ],
            ),
            const SizedBox(height: 24),

            Expanded(
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(), // Prevent swipe conflict with list
                children: [
                  _buildWeeklyTab(schedProvider),
                  _buildOverridesTab(schedProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _selectedTab = 0;
  final Map<int, Map<String, dynamic>> _weeklyMods = {};

  Widget _buildWeeklyTab(ScheduleProvider provider) {
    if (provider.isLoading && provider.weeklySchedules.isEmpty) return const Center(child: CircularProgressIndicator());
    
    final days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    
    return ListView.builder(
      itemCount: 7,
      itemBuilder: (context, index) {
        // index 0 = Sunday matching JS getDay()
        final existing = provider.weeklySchedules.find((w) => w['day_of_week'] == index);
        
        final isOpen = _weeklyMods[index]?['isOpen'] ?? existing?['is_open'] ?? true;
        final openT = _weeklyMods[index]?['openingTime'] ?? existing?['opening_time'] ?? '09:00:00';
        final closeT = _weeklyMods[index]?['closingTime'] ?? existing?['closing_time'] ?? '21:00:00';

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: 100, child: Text(days[index], style: const TextStyle(fontWeight: FontWeight.bold))),
                Switch(
                  value: isOpen,
                  onChanged: (v) => setState(() => _weeklyMods[index] = {'isOpen': v, 'openingTime': openT, 'closingTime': closeT}),
                ),
                if (isOpen) ...[
                  TextButton(
                    onPressed: () async {
                      final t = await _pickTime(context, openT);
                      if (t != null) setState(() => _weeklyMods[index] = {'isOpen': isOpen, 'openingTime': '${_formatTime(t)}:00', 'closingTime': closeT});
                    },
                    child: Text(openT.substring(0, 5)),
                  ),
                  const Text('to'),
                  TextButton(
                    onPressed: () async {
                      final t = await _pickTime(context, closeT);
                      if (t != null) setState(() => _weeklyMods[index] = {'isOpen': isOpen, 'openingTime': openT, 'closingTime': '${_formatTime(t)}:00'});
                    },
                    child: Text(closeT.substring(0, 5)),
                  ),
                ] else const Text('Closed', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverridesTab(ScheduleProvider provider) {
    if (provider.isLoading && provider.schedules.isEmpty) return const Center(child: CircularProgressIndicator());
    
    return ListView.builder(
      itemCount: provider.schedules.length,
      itemBuilder: (context, index) {
        final sched = provider.schedules[index];
        final date = sched.scheduleDate;
        
        final currentOpen = _modifications[date]?['isOpen'] ?? sched.isOpen;
        final currentOpenT = _modifications[date]?['openingTime'] ?? sched.openingTime ?? '09:00:00';
        final currentCloseT = _modifications[date]?['closingTime'] ?? sched.closingTime ?? '21:00:00';

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text('${date.day}/${date.month}/${date.year} (${_getDayName(date.weekday)})'),
            subtitle: Text(currentOpen ? '$currentOpenT - $currentCloseT' : 'Closed'),
            trailing: IconButton(
              icon: Icon(currentOpen ? Icons.edit_calendar : Icons.event_busy, color: currentOpen ? Colors.blue : Colors.red),
              onPressed: () => _editOverride(context, date, currentOpen, currentOpenT, currentCloseT),
            ),
          ),
        );
      },
    );
  }

  void _editOverride(BuildContext context, DateTime date, bool isOpen, String openT, String closeT) {
    bool tempOpen = isOpen;
    String tempIn = openT;
    String tempOut = closeT;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          title: Text('Override for ${date.day}/${date.month}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Is Open'),
                value: tempOpen,
                onChanged: (v) => setLocalState(() => tempOpen = v),
              ),
              if (tempOpen) ...[
                ListTile(
                  title: const Text('Opening Time'),
                  trailing: Text(tempIn.substring(0, 5)),
                  onTap: () async {
                    final t = await _pickTime(context, tempIn);
                    if (t != null) setLocalState(() => tempIn = '${_formatTime(t)}:00');
                  },
                ),
                ListTile(
                  title: const Text('Closing Time'),
                  trailing: Text(tempOut.substring(0, 5)),
                  onTap: () async {
                    final t = await _pickTime(context, tempOut);
                    if (t != null) setLocalState(() => tempOut = '${_formatTime(t)}:00');
                  },
                ),
              ]
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(onPressed: () async {
              final mod = {'isOpen': tempOpen, 'openingTime': tempIn, 'closingTime': tempOut};
              Navigator.pop(ctx);
              
              if (_selectedOutletId != null) {
                final list = [{
                  'scheduleDate': "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
                  'isOpen': mod['isOpen'],
                  'openingTime': mod['openingTime'],
                  'closingTime': mod['closingTime'],
                }];
                
                try {
                  await context.read<ScheduleProvider>().bulkSetSchedules(_selectedOutletId!, list);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Override saved')));
                  }
                } catch (e) {
                   if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                  }
                }
              }
            }, child: const Text('Set Override')),
          ],
        ),
      ),
    );
  }

  Future<void> _saveWeeklyChanges() async {
    if (_selectedOutletId == null || _weeklyMods.isEmpty) return;
    final list = _weeklyMods.entries.map((e) => {
      'dayOfWeek': e.key,
      'isOpen': e.value['isOpen'],
      'openingTime': e.value['openingTime'],
      'closingTime': e.value['closingTime'],
    }).toList();

    try {
      await context.read<ScheduleProvider>().updateWeeklySchedules(_selectedOutletId!, list);
      setState(() {
        _weeklyMods.clear();
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Weekly schedules saved')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _loadWeeklySchedules() {
    if (_selectedOutletId != null) {
      _weeklyMods.clear();
      context.read<ScheduleProvider>().loadWeeklySchedules(_selectedOutletId!);
    }
  }

  String _getDayName(int weekday) {
    const names = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[weekday];
  }
}

extension ListExt on List {
  dynamic find(bool Function(dynamic) test) {
    try {
      return firstWhere(test);
    } catch (_) {
      return null;
    }
  }
}
