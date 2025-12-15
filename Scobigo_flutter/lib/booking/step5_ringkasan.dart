// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class Step5Ringkasan extends StatelessWidget {
  final String vehicleType;
  final DateTime selectedDate;
  final String selectedPlan;
  final String selectedPrice;
  final int selectedVehicleNumber;
  final TimeOfDay selectedStartTime;
  final String name;
  final String phone;
  final VoidCallback onPayment;

  const Step5Ringkasan({
    super.key,
    required this.vehicleType,
    required this.selectedDate,
    required this.selectedPlan,
    required this.selectedPrice,
    required this.selectedVehicleNumber,
    required this.selectedStartTime,
    required this.name,
    required this.phone,
    required this.onPayment,
  });

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  TimeOfDay _calculateEndTime(TimeOfDay startTime, String paket) {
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

  @override
  Widget build(BuildContext context) {
    final endTime = _calculateEndTime(selectedStartTime, selectedPlan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ringkasan Pesanan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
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
              _buildInfoRow('Tanggal',
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
              const Divider(height: 24),
              _buildInfoRow('Paket Waktu', selectedPlan),
              const Divider(height: 24),
              _buildInfoRow('Jam Sewa', '${_formatTime(selectedStartTime)} - ${_formatTime(endTime)}'),
              const Divider(height: 24),
              _buildInfoRow('Tipe Kendaraan', vehicleType),
              const Divider(height: 24),
              _buildInfoRow('Nomor', '$selectedVehicleNumber'),
              const Divider(height: 24),
              _buildInfoRow('Nama Penyewa', name),
              const Divider(height: 24),
              _buildInfoRow('No Telepon', phone),
              const Divider(height: 24),
              _buildInfoRow('Total Harga', selectedPrice, isBold: true),
            ],
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Konfirmasi'),
                  content: const Text('Apakah data sudah benar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Perbaiki'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009F9D),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onPayment();
                      },
                      child: const Text('Lanjutkan',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009F9D),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Bayar',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? const Color(0xFF009F9D) : Colors.black87,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}