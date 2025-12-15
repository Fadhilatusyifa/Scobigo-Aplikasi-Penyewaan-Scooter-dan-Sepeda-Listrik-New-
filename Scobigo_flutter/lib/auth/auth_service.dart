import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2/scobigo/Scobigo_api';
    
  // Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_info': 'Flutter Mobile App',
        }),
      );

      final data = jsonDecode(response.body);
      
      if (data['success']) {
        // Simpan token dan user data
        await _saveUserData(data['data']);
      }
      
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Register
  static Future<Map<String, dynamic>> register(
    String nama,
    String email,
    String password,
    String noTelp,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': nama,
          'email': email,
          'password': password,
          'no_telp': noTelp,
          'device_info': 'Flutter Mobile App',
        }),
      );

      final data = jsonDecode(response.body);
      
      if (data['success']) {
        // Simpan token dan user data
        await _saveUserData(data['data']);
      }
      
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Reset Password - Ubah password tanpa verifikasi password lama (untuk lupa password)
  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String newPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reset_password.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'new_password': newPassword,
          // TIDAK mengirim old_password, jadi tidak perlu verifikasi
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Change Password - Ubah password dengan verifikasi password lama (dari profile)
  static Future<Map<String, dynamic>> changePassword(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reset_password.php'), // Pakai endpoint yang sama!
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'old_password': oldPassword, // Kirim old_password untuk verifikasi
          'new_password': newPassword,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Change Password V2 - Dengan token authentication (versi baru)
  static Future<Map<String, dynamic>> changePasswordV2({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final email = prefs.getString('email');
      
      if (token == null || email == null) {
        return {
          'success': false,
          'message': 'Sesi login telah berakhir',
        };
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/change_password.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': token,
          'email': email,
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Create Booking
  static Future<Map<String, dynamic>> createBooking({
    required String tanggal,
    required String paket,
    required String tipe,
    required int nomor,
    required String nama,
    required String telepon,
    required String harga,
    required String jamMulai,
    required String jamSelesai,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Sesi login telah berakhir',
        };
      }
      
      final requestBody = {
        'token': token,
        'tanggal': tanggal,
        'paket': paket,
        'tipe': tipe,
        'nomor': nomor,
        'nama': nama,
        'telepon': telepon,
        'harga': harga,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
      };
      
      final response = await http.post(
        Uri.parse('$baseUrl/create_booking.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      
      // Cek apakah response body kosong
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message': 'Server tidak memberikan response',
        };
      }
      
      // Coba parse JSON
      try {
        final data = jsonDecode(response.body);
        return data;
      } catch (e) {
        return {
          'success': false,
          'message': 'Response dari server tidak valid: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Get Bookings
  static Future<Map<String, dynamic>> getBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Sesi login telah berakhir',
        };
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/get_bookings.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': token,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Check Available Vehicles
  static Future<Map<String, dynamic>> checkAvailableVehicles({
    required String tanggal,
    required String tipe,
    required String jamMulai,
    required String paket,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/check_available_vehicles.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tanggal': tanggal,
          'tipe': tipe,
          'jam_mulai': jamMulai,
          'paket': paket,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Koneksi gagal: ${e.toString()}',
      };
    }
  }

  // Logout
  static Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token != null) {
        await http.post(
          Uri.parse('$baseUrl/logout.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'token': token}),
        );
      }

      // Hapus semua data lokal
      await prefs.clear();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Verify Token
  static Future<Map<String, dynamic>?> verifyToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return null;

      final response = await http.post(
        Uri.parse('$baseUrl/verify_token.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );

      final data = jsonDecode(response.body);
      
      if (data['success']) {
        await _saveUserData(data['data']);
        return data['data'];
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  // Simpan user data ke SharedPreferences
  static Future<void> _saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', userData['token']);
    await prefs.setString('user_id', userData['id'].toString());
    await prefs.setString('nama', userData['nama']);
    await prefs.setString('email', userData['email']);
    await prefs.setString('no_telp', userData['no_telp'] ?? '');
    await prefs.setString('foto_profile', userData['foto_profile']);
    await prefs.setInt('gopoin', userData['gopoin']);
    await prefs.setString('membership', userData['membership']);
  }

  // Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  // Get user data dari SharedPreferences
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if (token == null) return null;
    
    return {
      'token': token,
      'user_id': prefs.getString('user_id'),
      'nama': prefs.getString('nama'),
      'email': prefs.getString('email'),
      'no_telp': prefs.getString('no_telp'),
      'foto_profile': prefs.getString('foto_profile'),
      'gopoin': prefs.getInt('gopoin'),
      'membership': prefs.getString('membership'),
    };
  }
}