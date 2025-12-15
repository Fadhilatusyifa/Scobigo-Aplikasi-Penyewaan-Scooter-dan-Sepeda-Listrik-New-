// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class Step2PilihWaktu extends StatelessWidget {
  final String? selectedPlan;
  final Function(String, String) onPlanSelected;
  final VoidCallback onNext;

  const Step2PilihWaktu({
    super.key,
    required this.selectedPlan,
    required this.onPlanSelected,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih paket waktu yang Anda inginkan untuk menyewa kendaraan dengan mudah.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 24),
        _buildPlanOption('30 Menit', 'Rp 7.000'),
        const SizedBox(height: 12),
        _buildPlanOption('1 Jam', 'Rp 12.000'),
        const SizedBox(height: 12),
        _buildPlanOption('2 Jam', 'Rp 20.000'),
        const SizedBox(height: 12),
        _buildPlanOption('3 Jam', 'Rp 28.000'),
        const SizedBox(height: 12),
        _buildPlanOption('5 Jam', 'Rp 40.000'),
        const SizedBox(height: 12),
        _buildPlanOption('10 Jam', 'Rp 65.000'),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: selectedPlan != null ? onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009F9D),
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Lanjutkan',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanOption(String duration, String price) {
    final isSelected = selectedPlan == duration;
    return GestureDetector(
      onTap: () => onPlanSelected(duration, price),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF009F9D) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isSelected ? const Color(0xFF009F9D) : Colors.grey.shade300,
              width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(duration,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87)),
            Text(price,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87)),
          ],
        ),
      ),
    );
  }
}