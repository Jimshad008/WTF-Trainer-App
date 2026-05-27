import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedSlotIndex;
  final _noteController = TextEditingController();

  final List<String> _slots = [
    '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM', '04:00 PM', '04:30 PM', '06:00 PM'
  ];

  void _submit() {
    if (_selectedSlotIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a time slot')));
      return;
    }
    
    // Parse time
    final slot = _slots[_selectedSlotIndex!];
    final parts = slot.split(' ');
    final timeParts = parts[0].split(':');
    var hour = int.parse(timeParts[0]);
    if (parts[1] == 'PM' && hour != 12) hour += 12;
    if (parts[1] == 'AM' && hour == 12) hour = 0;
    final minute = int.parse(timeParts[1]);

    final scheduledFor = DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day, hour, minute
    );

    if (scheduledFor.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot schedule in the past')));
      return;
    }

    final user = ref.read(authServiceProvider).currentUser!;
    final req = CallRequest(
      id: const Uuid().v4(),
      memberId: user.id,
      trainerId: user.assignedTrainerId!,
      requestedAt: DateTime.now(),
      scheduledFor: scheduledFor,
      note: _noteController.text,
      status: 'pending',
    );

    ref.read(callServiceProvider).createRequest(req);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Call requested. Waiting for trainer approval.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Call')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 14)),
              onDateChanged: (date) => setState(() => _selectedDate = date),
            ),
            const Divider(),
            const Text('Select Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(_slots.length, (index) {
                final isSelected = _selectedSlotIndex == index;
                return ChoiceChip(
                  label: Text(_slots[index]),
                  selected: isSelected,
                  onSelected: (selected) => setState(() => _selectedSlotIndex = selected ? index : null),
                );
              }),
            ),
            const Divider(),
            const Text('Note for Trainer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLength: 140,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'E.g., Macros review',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Request Call'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
