// ignore_for_file: deprecated_member_use, sized_box_for_whitespace

import 'package:flutter/material.dart';
import 'step1_pilih_hari.dart';
import 'step2_pilih_waktu.dart';
import 'step2a_pilih_jam.dart';
import 'step3_pilih_nomor.dart';
import 'step4_data_penyewa.dart';
import 'step5_ringkasan.dart';
import 'payment_screen.dart';

class SewaScreen extends StatefulWidget {
  final String vehicleType;

  const SewaScreen({super.key, required this.vehicleType});

  @override
  State<SewaScreen> createState() => _SewaScreenState();
}

class _SewaScreenState extends State<SewaScreen> {
  int currentStep = 1;
  
  // Data yang akan disimpan
  DateTime? selectedDate;
  String? selectedPlan;
  String? selectedPrice;
  TimeOfDay? selectedStartTime;
  int? selectedVehicleNumber;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.addListener(() => setState(() {}));
    phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<bool> _showConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Konfirmasi'),
            content: const Text('Apakah Anda yakin ingin membatalkan penyewaan?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Tidak'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF009F9D),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Ya', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void goToNextStep() {
    setState(() {
      currentStep++;
    });
  }

  void goToPreviousStep() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    }
  }

  void updateSelectedDate(DateTime date) {
    setState(() {
      selectedDate = date;
    });
  }

  void updateSelectedPlan(String plan, String price) {
    setState(() {
      selectedPlan = plan;
      selectedPrice = price;
    });
  }

  void updateSelectedStartTime(TimeOfDay time) {
    setState(() {
      selectedStartTime = time;
    });
  }

  void updateSelectedVehicleNumber(int number) {
    setState(() {
      selectedVehicleNumber = number;
    });
  }

  // Helper function untuk membersihkan format harga
  String _cleanPrice(String price) {
    return price.replaceAll(RegExp(r'[^0-9]'), '');
  }

  // Helper function untuk format tanggal ke YYYY-MM-DD
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Helper function untuk format waktu ke HH:MM:SS
  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }

  // Hitung jam selesai berdasarkan durasi paket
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final shouldPop = await _showConfirmationDialog();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FB),
        body: SafeArea(
          child: Column(
            children: [
              // Header dengan background image
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    height: 130,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/bg.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 130,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.1),
                          Colors.black.withOpacity(0.07),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  // Teks di tengah
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Pesan Sewa',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sewa ${widget.vehicleType.toLowerCase()} Anda',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  // Tombol back
                  Positioned(
                    left: 16,
                    top: 16,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () async {
                        final shouldPop = await _showConfirmationDialog();
                        if (shouldPop && context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ],
              ),

              // Body dengan border radius
              Expanded(
                child: Container(
                  transform: Matrix4.translationValues(0, -20, 0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Step Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        color: Colors.white,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildStepIndicator(1, 'Pilih Hari'),
                              _buildDashedLine(currentStep > 1),
                              _buildStepIndicator(2, 'Pilih Waktu'),
                              _buildDashedLine(currentStep > 2),
                              _buildStepIndicator(3, 'Pilih Jam'),
                              _buildDashedLine(currentStep > 3),
                              _buildStepIndicator(4, 'Pilih No'),
                              _buildDashedLine(currentStep > 4),
                              _buildStepIndicator(5, 'Data'),
                              _buildDashedLine(currentStep > 5),
                              _buildStepIndicator(6, 'Pembayaran'),
                            ],
                          ),
                        ),
                      ),

                      // Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
                          child: _buildStepContent(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isCompleted = currentStep > step;
    final isActive = currentStep == step;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isCompleted
                ? Colors.green
                : (isActive ? const Color(0xFF009F9D) : Colors.grey.shade300),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text('$step',
                    style: TextStyle(
                        color: isActive ? Colors.white : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 9,
                color: isCompleted
                    ? Colors.green
                    : (isActive
                        ? const Color(0xFF009F9D)
                        : Colors.grey.shade600),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildDashedLine(bool isActive) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: CustomPaint(
        painter: DashedLinePainter(
            color: isActive ? Colors.green : Colors.grey.shade300),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 1:
        return Step1PilihHari(
          selectedDate: selectedDate,
          onDateSelected: updateSelectedDate,
          onNext: goToNextStep,
        );
      case 2:
        return Step2PilihWaktu(
          selectedPlan: selectedPlan,
          onPlanSelected: updateSelectedPlan,
          onNext: goToNextStep,
        );
      case 3:
        return Step2APilihJam(
          selectedPlan: selectedPlan!,
          selectedStartTime: selectedStartTime,
          onTimeSelected: updateSelectedStartTime,
          onNext: goToNextStep,
        );
      case 4:
        return Step3PilihNomor(
          vehicleType: widget.vehicleType,
          selectedDate: selectedDate!,
          selectedPlan: selectedPlan!,
          selectedStartTime: selectedStartTime!,
          selectedVehicleNumber: selectedVehicleNumber,
          onNumberSelected: updateSelectedVehicleNumber,
          onNext: goToNextStep,
        );
      case 5:
        return Step4DataPenyewa(
          vehicleType: widget.vehicleType,
          selectedDate: selectedDate!,
          selectedPlan: selectedPlan!,
          selectedPrice: selectedPrice!,
          selectedVehicleNumber: selectedVehicleNumber!,
          nameController: nameController,
          phoneController: phoneController,
          onNext: goToNextStep,
        );
      case 6:
        return Step5Ringkasan(
          vehicleType: widget.vehicleType,
          selectedDate: selectedDate!,
          selectedPlan: selectedPlan!,
          selectedPrice: selectedPrice!,
          selectedVehicleNumber: selectedVehicleNumber!,
          selectedStartTime: selectedStartTime!,
          name: nameController.text,
          phone: phoneController.text,
          onPayment: () {
            // Clean price: hapus "Rp", ".", dan spasi
            final cleanedPrice = _cleanPrice(selectedPrice!);
            
            // Format tanggal ke YYYY-MM-DD untuk database
            final formattedDate = _formatDate(selectedDate!);
            
            // Format waktu ke HH:MM:SS
            final jamMulai = _formatTime(selectedStartTime!);
            final jamSelesai = _formatTime(_calculateEndTime(selectedStartTime!, selectedPlan!));
            
            final bookingData = {
              'tanggal': formattedDate,
              'paket': selectedPlan!,
              'tipe': widget.vehicleType,
              'nomor': selectedVehicleNumber!,
              'nama': nameController.text,
              'telepon': phoneController.text,
              'harga': cleanedPrice,
              'jam_mulai': jamMulai,
              'jam_selesai': jamSelesai,
            };

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PaymentScreen(bookingData: bookingData),
              ),
            );
          },
        );
      default:
        return Container();
    }
  }
}

// Custom painter untuk garis putus-putus
class DashedLinePainter extends CustomPainter {
  final Color color;
  DashedLinePainter({this.color = Colors.grey});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashWidth = 4;
    const dashSpace = 3;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
          Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}