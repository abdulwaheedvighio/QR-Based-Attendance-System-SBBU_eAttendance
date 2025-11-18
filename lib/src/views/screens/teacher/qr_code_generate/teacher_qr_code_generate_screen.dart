import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/subject_model.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class QRCodeGeneratorScreen extends StatefulWidget {
  static const routeName = "/QRCodeGeneratorScreen";
  const QRCodeGeneratorScreen({super.key});

  @override
  State<QRCodeGeneratorScreen> createState() => _QRCodeGeneratorScreenState();
}

class _QRCodeGeneratorScreenState extends State<QRCodeGeneratorScreen> {
  String? selectedClass;
  String? selectedSection;
  String? selectedTime;
  String? qrImageBase64;


  final ValueNotifier<int> remainingSecondsNotifier = ValueNotifier(0);
  Timer? _timer;

  List<Subjects> _subjects = [];
  String? _selectedSubjectId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchSubjects();
  }

  Future<void> _fetchSubjects() async {
    final auth = Provider.of<SubjectService>(context, listen: false);
    final subjects = await auth.getAssignedSubjects(context);

    setState(() {
      _subjects = subjects;
      _loading = false;
    });
  }

  final List<String> classes = ["BS-IT", "BSCS", "BBA", "BSSE", "MBA"];
  final List<String> sections = ["A", "B"];
  final List<String> times = ["09:00 to 10:00 AM", "10:00 to 11:00 AM", "11:00 to 12:00 PM", "Break 12:00 to 01:00 PM","01:00 to 02:00 PM","02:00 to 03:00 PM"];

  bool isGenerating = false;

  Uint8List? _safeBase64Decode(String? base64String) {
    if (base64String == null || base64String.isEmpty) return null;
    try {
      final cleanString = base64String.contains(',')
          ? base64String.split(',').last
          : base64String;
      return base64Decode(cleanString);
    } catch (e) {
      debugPrint("⚠️ Invalid Base64: $e");
      return null;
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception("Enable location services");

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permission denied");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied");
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  // ✅ Timer Start Function
  void _startTimer() {
    _timer?.cancel();
    remainingSecondsNotifier.value = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSecondsNotifier.value > 0) {
        remainingSecondsNotifier.value--;
      } else {
        timer.cancel();
        qrImageBase64 = null; // hide expired QR only
        if (mounted) setState(() {});
      }
    });
  }

  // 🔥 Generate QR Function
  Future<void> _generateQRFromBackend() async {
    if (_selectedSubjectId == null ||
        selectedClass == null ||
        selectedSection == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Subject, Class, Section & Time")),
      );
      return;
    }

    setState(() => isGenerating = true);

    try {
      // ✅ Get teacher's location
      final position = await _getCurrentLocation();
      debugPrint("Teacher Position: ${position.latitude}, ${position.longitude}");

      final attendanceService =
      Provider.of<AttendanceService>(context, listen: false);

      // ✅ Pass teacher coordinates
      final response = await attendanceService.generateQrAttendance(
        context: context,
        title: "${selectedClass!}-${selectedSection!} ($selectedTime)",
        subjectId: _selectedSubjectId!,
        latitude: position.latitude,
        longitude: position.longitude,
        radiusMeters: 40,
      );

      if (response != null && response["success"] == true) {
        setState(() {
          qrImageBase64 = response["qr"]["qrImage"];
        });
        _startTimer();
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("❌ Error: $e")));
    } finally {
      if (mounted) setState(() => isGenerating = false);
    }
  }


  @override
  void dispose() {
    _timer?.cancel();
    remainingSecondsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final attendanceService = Provider.of<AttendanceService>(context);
    final qrBytes = _safeBase64Decode(qrImageBase64);

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: CustomTextWidget(
          text: "QR Code Generator",
          color:
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔹 SUBJECT DROPDOWN
            SizedBox(
              width: double.infinity,
              child: CustomTextFormFieldWidget(
                hintText: "Select Subject",
                isDropdown: true,
                items: _subjects.map((s) => s.name ?? "Unknown").toList(),
                value: _selectedSubjectId != null
                    ? _subjects
                    .firstWhere((s) => s.sId == _selectedSubjectId)
                    .name
                    : null,
                onChanged: (val) {
                  final selected = _subjects.firstWhere(
                          (s) => s.name == val,
                      orElse: () => _subjects.first);
                  setState(() => _selectedSubjectId = selected.sId);
                },
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Flexible(
                  flex: 1,
                  child: CustomTextFormFieldWidget(
                    hintText: "Select Class",
                    isDropdown: true,
                    items: classes,
                    value: selectedClass,
                    onChanged: (val) => setState(() => selectedClass = val),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 1,
                  child: CustomTextFormFieldWidget(
                    hintText: "Select Section",
                    isDropdown: true,
                    items: sections,
                    value: selectedSection,
                    onChanged: (val) => setState(() => selectedSection = val),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            CustomTextFormFieldWidget(
              hintText: "Select Time",
              isDropdown: true,
              items: times,
              value: selectedTime,
              onChanged: (val) => setState(() => selectedTime = val),
            ),
            const SizedBox(height: 25),

            if (qrBytes != null)
              Column(
                children: [
                  Image.memory(qrBytes, height: 200, width: 200),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<int>(
                    valueListenable: remainingSecondsNotifier,
                    builder: (_, seconds, __) {
                      return Text(
                        seconds > 0
                            ? "QR expires in $seconds sec"
                            : "QR expired. Please regenerate.",
                        style: TextStyle(
                          color: seconds > 0
                              ? AppColors.primary
                              : Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ],
              )
            else
              Column(
                children: [
                  const Icon(Icons.qr_code_2, size: 160, color: Colors.grey),
                  const SizedBox(height: 10),
                  Text(
                    "Tap below to generate your attendance QR",
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ],
              ),

            const Spacer(),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
              onPressed: isGenerating || attendanceService.isLoading
                  ? null
                  : _generateQRFromBackend,
              icon: const Icon(Icons.qr_code_2, color: Colors.white),
              label: Text(
                isGenerating ? "Generating..." : "Generate QR with Location",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
