// ignore_for_file: deprecated_member_use, sized_box_for_whitespace

import 'package:flutter/material.dart';
import '/auth/auth_service.dart';

class Step3PilihNomor extends StatefulWidget {
  final String vehicleType;
  final DateTime selectedDate;
  final String selectedPlan;
  final TimeOfDay selectedStartTime;
  final int? selectedVehicleNumber;
  final Function(int) onNumberSelected;
  final VoidCallback onNext;

  const Step3PilihNomor({
    super.key,
    required this.vehicleType,
    required this.selectedDate,
    required this.selectedPlan,
    required this.selectedStartTime,
    required this.selectedVehicleNumber,
    required this.onNumberSelected,
    required this.onNext,
  });

  @override
  State<Step3PilihNomor> createState() => _Step3PilihNomorState();
}

class _Step3PilihNomorState extends State<Step3PilihNomor> {
  List<int> _bookedNumbers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookedVehicles();
  }

  Future<void> _loadBookedVehicles() async {
    setState(() {
      _isLoading = true;
    });

    // Format tanggal ke YYYY-MM-DD
    final formattedDate = '${widget.selectedDate.year}-${widget.selectedDate.month.toString().padLeft(2, '0')}-${widget.selectedDate.day.toString().padLeft(2, '0')}';
    
    // Format jam mulai ke HH:MM:SS
    final jamMulai = '${widget.selectedStartTime.hour.toString().padLeft(2, '0')}:${widget.selectedStartTime.minute.toString().padLeft(2, '0')}:00';

    final result = await AuthService.checkAvailableVehicles(
      tanggal: formattedDate,
      tipe: widget.vehicleType,
      jamMulai: jamMulai,
      paket: widget.selectedPlan,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          _bookedNumbers = List<int>.from(result['data']['booked_numbers'] ?? []);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF009F9D).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Color(0xFF009F9D)),
              const SizedBox(width: 8),
              Text(
                'Tanggal: ${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF009F9D),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(
                widget.vehicleType == 'Sepeda'
                    ? Icons.directions_bike
                    : Icons.electric_scooter,
                color: Colors.green.shade700,
              ),
              const SizedBox(width: 8),
              Text(
                'Tipe: ${widget.vehicleType}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pilih Nomor ${widget.vehicleType}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (_isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF009F9D),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Legend
        Row(
          children: [
            _buildLegendItem(Colors.white, 'Tersedia'),
            const SizedBox(width: 16),
            _buildLegendItem(const Color(0xFF009F9D), 'Dipilih'),
            const SizedBox(width: 16),
            _buildLegendItem(Colors.red.shade100, 'Tidak Tersedia'),
          ],
        ),
        const SizedBox(height: 16),

        Container(
          height: 200,
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF009F9D),
                  ),
                )
              : GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    final number = index + 1;
                    final isSelected = widget.selectedVehicleNumber == number;
                    final isBooked = _bookedNumbers.contains(number);

                    return GestureDetector(
                      onTap: isBooked
                          ? null
                          : () => widget.onNumberSelected(number),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isBooked
                              ? Colors.red.shade100
                              : (isSelected
                                  ? const Color(0xFF009F9D)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isBooked
                                ? Colors.red.shade300
                                : (isSelected
                                    ? const Color(0xFF009F9D)
                                    : Colors.grey.shade300),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                '$number',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isBooked
                                      ? Colors.red.shade700
                                      : (isSelected
                                          ? Colors.white
                                          : Colors.black87),
                                ),
                              ),
                            ),
                            if (isBooked)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Icon(
                                  Icons.block,
                                  size: 16,
                                  color: Colors.red.shade700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: widget.selectedVehicleNumber != null ? widget.onNext : null,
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

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: color == Colors.white ? Colors.grey.shade300 : color,
              width: 2,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}