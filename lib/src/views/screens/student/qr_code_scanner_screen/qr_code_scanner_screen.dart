import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/location/location_service.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:ui';

class QRCodeScannerScreen extends StatefulWidget {
  static const routeName = "/QRScannerScreen";
  const QRCodeScannerScreen({super.key});

  @override
  State<QRCodeScannerScreen> createState() => _QRCodeScannerScreenState();
}

class _QRCodeScannerScreenState extends State<QRCodeScannerScreen>
    with SingleTickerProviderStateMixin {
  String? scannedData;
  double? latitude;
  double? longitude;
  bool isFlashOn = false;
  bool isScanning = true;
  bool isAuthenticated = false;
  bool hasCameraPermission = false;

  final MobileScannerController cameraController = MobileScannerController();
  final LocalAuthentication auth = LocalAuthentication();

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _animationController =
    AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 260).animate(_animationController);
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final locationStatus = await Permission.locationWhenInUse.request();

    if (cameraStatus.isPermanentlyDenied) await openAppSettings();

    if (cameraStatus.isGranted && locationStatus.isGranted) {
      setState(() => hasCameraPermission = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Please allow camera & location permissions."),
        ),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  /// ✅ Biometric Authentication
  Future<void> _authenticate() async {
    try {
      final canAuthenticate = await auth.canCheckBiometrics;
      final supported = await auth.isDeviceSupported();

      if (!canAuthenticate && !supported) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Biometric not supported.")),
        );
        return;
      }

      final available = await auth.getAvailableBiometrics();
      final authenticated = await auth.authenticate(
        localizedReason: available.contains(BiometricType.face)
            ? 'Verify your face to mark attendance'
            : 'Verify your fingerprint or PIN to mark attendance',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      if (authenticated) {
        setState(() {
          isAuthenticated = true;
          isScanning = false;
        });
        await cameraController.stop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Authentication failed")),
        );
      }
    } catch (e) {
      debugPrint("Biometric auth error: $e");
    }
  }

  /// ✅ Process Scan + Location + Attendance
  Future<void> _processScan(String rawValue) async {
    if (!isScanning) return;
    setState(() => isScanning = false);

    final tokenValue = rawValue;

    // Step 1: Get Location
    final position = await LocationService.getCurrentLocation();
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Location not available")),
      );
      setState(() => isScanning = true);
      return;
    }

    latitude = position.latitude;
    longitude = position.longitude;

    // Step 2: Biometric Auth
    await _authenticate();

    if (!isAuthenticated) {
      setState(() => isScanning = true);
      return;
    }

    // Step 3: Get Device Info
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    final deviceId = androidInfo.id;

    // Step 4: Mark Attendance
    final attendanceService =
    Provider.of<AttendanceService>(context, listen: false);

    final result = await attendanceService.scanQrAttendance(
      context: context,
      tokenValue: tokenValue,
      latitude: latitude!,
      longitude: longitude!,
      deviceId: deviceId,
    );

    if (result != null && result["success"] == true) {
      setState(() => scannedData = rawValue);
    }

    // Step 5: Re-scan delay
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => isScanning = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: hasCameraPermission
            ? Stack(
          children: [
            /// Camera View
            MobileScanner(
              controller: cameraController,
              onDetect: (capture) async {
                for (final barcode in capture.barcodes) {
                  if (barcode.rawValue != null) {
                    await _processScan(barcode.rawValue!);
                  }
                }
              },
            ),

            /// Glass Overlay Frame
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white70, width: 2),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Positioned(
                        top: _animation.value,
                        left: 0,
                        right: 0,
                        child: Container(
                          width: 280,
                          height: 2,
                          color: Colors.greenAccent,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            /// Flash + Switch Buttons
            Positioned(
              top: 50,
              right: 20,
              child: Column(
                children: [
                  _circleButton(
                    icon: isFlashOn
                        ? Icons.flash_on
                        : Icons.flash_off,
                    onTap: () {
                      cameraController.toggleTorch();
                      setState(() => isFlashOn = !isFlashOn);
                    },
                  ),
                  const SizedBox(height: 16),
                  _circleButton(
                    icon: Icons.cameraswitch,
                    onTap: () => cameraController.switchCamera(),
                  ),
                ],
              ),
            ),

            /// Glass Success Card
            if (scannedData != null && isAuthenticated)
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle,
                              color: Colors.greenAccent, size: 40),
                          const SizedBox(height: 10),
                          const Text(
                            "Attendance Marked Successfully 🎉",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Lat: ${latitude?.toStringAsFixed(5)} | Lng: ${longitude?.toStringAsFixed(5)}",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        )
            : const Center(
          child: Text(
            "📷 Waiting for camera permission...",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      ),
    );
  }

  /// 🔘 Circle Button (Flash & Switch)
  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black26,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white70),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
