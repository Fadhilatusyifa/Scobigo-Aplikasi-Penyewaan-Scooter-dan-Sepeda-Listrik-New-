// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class Step2APilihJam extends StatefulWidget {
  final String selectedPlan;
  final TimeOfDay? selectedStartTime;
  final Function(TimeOfDay) onTimeSelected;
  final VoidCallback onNext;

  const Step2APilihJam({
    super.key,
    required this.selectedPlan,
    required this.selectedStartTime,
    required this.onTimeSelected,
    required this.onNext,
  });

  @override
  State<Step2APilihJam> createState() => _Step2APilihJamState();
}

class _Step2APilihJamState extends State<Step2APilihJam> {
  // Hitung jam selesai berdasarkan durasi paket
  TimeOfDay? _calculateEndTime(TimeOfDay startTime, String paket) {
    int additionalMinutes = 0;
    
    switch (paket) {
      case '30 Menit':
        additionalMinutes = 30;
        break;
      case '1 Jam':
        additionalMinutes = 60;
        break;
      case '2 Jam':
        additionalMinutes = 120;
        break;
      case '3 Jam':
        additionalMinutes = 180;
        break;
      case '5 Jam':
        additionalMinutes = 300;
        break;
      case '10 Jam':
        additionalMinutes = 600;
        break;
    }

    final totalMinutes = startTime.hour * 60 + startTime.minute + additionalMinutes;
    final endHour = (totalMinutes ~/ 60) % 24;
    final endMinute = totalMinutes % 60;

    return TimeOfDay(hour: endHour, minute: endMinute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final endTime = widget.selectedStartTime != null
        ? _calculateEndTime(widget.selectedStartTime!, widget.selectedPlan)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info paket yang dipilih
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.access_time, color: Colors.orange.shade700),
              const SizedBox(width: 8),
              Text(
                'Paket: ${widget.selectedPlan}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Pilih jam mulai penyewaan',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 16),

        // Card pilih jam
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jam Mulai',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: widget.selectedStartTime ?? TimeOfDay.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Color(0xFF009F9D),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (time != null) {
                    widget.onTimeSelected(time);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.selectedStartTime == null
                            ? 'Pilih Jam Mulai'
                            : _formatTime(widget.selectedStartTime!),
                        style: TextStyle(
                          fontSize: 16,
                          color: widget.selectedStartTime == null
                              ? Colors.grey
                              : Colors.black87,
                        ),
                      ),
                      const Icon(Icons.access_time, color: Color(0xFF009F9D)),
                    ],
                  ),
                ),
              ),

              // Tampilkan jam selesai otomatis
              if (endTime != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Jam Selesai (Otomatis)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF009F9D).withOpacity(0.1),
                    border: Border.all(color: const Color(0xFF009F9D).withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatTime(endTime),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF009F9D),
                        ),
                      ),
                      const Icon(Icons.check_circle, color: Color(0xFF009F9D)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Waktu sewa: ${_formatTime(widget.selectedStartTime!)} - ${_formatTime(endTime)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 32),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: widget.selectedStartTime != null ? widget.onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009F9D),
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Lanjutkan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}