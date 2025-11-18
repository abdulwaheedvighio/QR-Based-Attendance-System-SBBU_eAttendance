import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/attendance_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:flutter/services.dart' show rootBundle;

class AttendanceTableScreen extends StatefulWidget {
  const AttendanceTableScreen({super.key});

  @override
  State<AttendanceTableScreen> createState() => _AttendanceTableScreenState();
}

class _AttendanceTableScreenState extends State<AttendanceTableScreen>
    with SingleTickerProviderStateMixin {
  List<AttendanceModel> attendanceList = [];
  bool isLoading = true;
  Map<String, dynamic> subjectSummary = {};
  late AnimationController _controller;

  int totalPresent = 0;
  int totalAbsent = 0;
  int totalLate = 0;

  String _selectedFilter = "all"; // status filter
  String _selectedSubject = "All Subjects"; // subject filter

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAttendance();
    });
  }

  /// Combined filtered list based on status and subject
  List<AttendanceModel> get filteredAttendance {
    return attendanceList.where((record) {
      final statusMatch =
          _selectedFilter == "all" || record.status?.toLowerCase() == _selectedFilter;
      final subjectMatch =
          _selectedSubject == "All Subjects" || record.subject?.name == _selectedSubject;
      return statusMatch && subjectMatch;
    }).toList();
  }

  Future<void> _fetchAttendance() async {
    final attendanceService =
    Provider.of<AttendanceService>(context, listen: false);

    try {
      final result = await attendanceService.getAttendance(context: context);

      if (!mounted) return;

      setState(() {
        attendanceList = result;
        _calculateSubjectWiseSummary();
        _calculateOverallStats();
        isLoading = false;
      });

      _controller.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      debugPrint("Error fetching attendance: $e");
    }
  }

  void _calculateOverallStats() {
    totalPresent =
        attendanceList.where((e) => e.status?.toLowerCase() == "present").length;
    totalAbsent =
        attendanceList.where((e) => e.status?.toLowerCase() == "absent").length;
    totalLate =
        attendanceList.where((e) => e.status?.toLowerCase() == "late").length;
  }

  void _calculateSubjectWiseSummary() {
    final Map<String, Map<String, int>> summary = {};

    for (var record in attendanceList) {
      final subject = record.subject?.name ?? "Unknown";
      final status = record.status?.toLowerCase() ?? "";

      summary.putIfAbsent(subject, () => {"total": 0, "present": 0});
      summary[subject]!["total"] = (summary[subject]!["total"] ?? 0) + 1;

      if (status == "present") {
        summary[subject]!["present"] = (summary[subject]!["present"] ?? 0) + 1;
      }
    }

    final Map<String, dynamic> result = {};
    for (var entry in summary.entries) {
      final total = entry.value["total"] ?? 1;
      final present = entry.value["present"] ?? 0;
      final percentage = (present / total * 100).round();
      result[entry.key] = {
        "total": total,
        "present": present,
        "percentage": percentage
      };
    }

    subjectSummary = result;
  }

  Future<void> _exportPDF() async {
    final pdf = pw.Document();

    final font = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Poppins-Medium.ttf'));

    final imageLogo = pw.MemoryImage(
      (await rootBundle.load('assets/logo/logo-icon.png')).buffer.asUint8List(),
    );

    final filteredList = filteredAttendance;

    final overallPercentage = subjectSummary.isEmpty
        ? 0
        : (subjectSummary.values
        .map((e) => e["percentage"] as int)
        .reduce((a, b) => a + b) /
        subjectSummary.length)
        .round();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Image(imageLogo, height: 80),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      "Shaheed Benazir Bhutto University,",
                      style: pw.TextStyle(
                          font: font,
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      "Shaheed Benazirabad",
                      style: pw.TextStyle(font: font, fontSize: 16),
                    ),
                    pw.Text(
                      "Knowledge, Commitment, Leadership",
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // Overall Stats
          pw.Text("Overall Attendance: $overallPercentage%",
              style: pw.TextStyle(font: font, fontSize: 14)),
          pw.Text("Total Present: $totalPresent",
              style: pw.TextStyle(font: font, fontSize: 14)),
          pw.Text("Total Absent: $totalAbsent",
              style: pw.TextStyle(font: font, fontSize: 14)),
          pw.Text("Total Late: $totalLate",
              style: pw.TextStyle(font: font, fontSize: 14)),
          pw.SizedBox(height: 20),

          // Subject Summary
          pw.Text("Subject-wise Performance",
              style: pw.TextStyle(
                  font: font, fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          ...subjectSummary.entries.map((entry) {
            final data = entry.value;
            return pw.Text(
                "${entry.key}: ${data['percentage']}% (${data['present']}/${data['total']})",
                style: pw.TextStyle(font: font, fontSize: 14));
          }).toList(),
          pw.SizedBox(height: 20),

          // Attendance Table
          pw.Text("Attendance Records",
              style: pw.TextStyle(
                  font: font, fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: ["Name", "Roll No", "Subject", "Status", "Date"],
            data: filteredList
                .map((record) => [
              record.student?.studentName ?? "—",
              record.student?.rollNumber ?? "—",
              record.subject?.name ?? "—",
              record.status ?? "—",
              record.date?.split("T")[0] ?? "—",
            ])
                .toList(),
            cellStyle: pw.TextStyle(font: font, fontSize: 9),
            headerStyle: pw.TextStyle(
                font: font, fontSize: 14, fontWeight: pw.FontWeight.bold),
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.center,
          ),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          child: pw.Text(
              "Page ${context.pageNumber} of ${context.pagesCount} — Generated by SBBU e-Attendance System — ${DateTime.now().toString().split('.').first}",
              style: pw.TextStyle(
                  font: font, fontSize: 10, color: PdfColors.grey600)),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
    isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor =
    isDark ? AppColors.darkBackground : AppColors.lightBackground;

    final overallPercentage = subjectSummary.isEmpty
        ? 0
        : (subjectSummary.values
        .map((e) => e["percentage"] as int)
        .reduce((a, b) => a + b) /
        subjectSummary.length)
        .round();

    final userRole = Provider.of<UserDetailProvider>(context,listen: false).user!.role;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        title: CustomTextWidget(
          text: "Attendance Dashboard",
          fontWeight: FontWeight.bold,
        ),
        centerTitle: true,
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primary,
        actions: [
          if (userRole.toLowerCase() == "admin" || userRole.toLowerCase() == "teacher")
            IconButton(
            icon: Icon(Icons.picture_as_pdf, color: AppColors.lightCard),
            onPressed: _exportPDF,
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.lightCard),
            onPressed: _fetchAttendance,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAttendance,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : attendanceList.isEmpty
              ? Center(
            child: CustomTextWidget(
              text: "No attendance records found.",
              color: textColor.withOpacity(0.7),
              fontSize: 16,
            ),
          )
              : FadeTransition(
            opacity: _controller,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [

                if (userRole.toLowerCase() == "student") // ✅ Only show overall card for students
                  _buildOverallCard(isDark, textColor, overallPercentage, userRole),

                //_buildOverallCard(isDark, textColor, overallPercentage,userRole),
                const SizedBox(height: 10),
                if (userRole.toLowerCase() == "student")
                _buildStatChips(),
                const SizedBox(height: 20),
                if (subjectSummary.isNotEmpty)
                  _buildSubjectSummary(isDark, textColor),
                const SizedBox(height: 20),
                _buildSubjectDropdown(),
                const SizedBox(height: 16),
                _buildFilterChips(),
                const SizedBox(height: 20),
                _buildAttendanceTable(isDark, textColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Status filter chips
  Widget _buildFilterChips() {
    final filters = ["all", "present", "absent",];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: filters.map((filter) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: ChoiceChip(
            label: Text(filter[0].toUpperCase() + filter.substring(1)),
            selected: _selectedFilter == filter,
            onSelected: (_) => setState(() => _selectedFilter = filter),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOverallCard(bool isDark, Color textColor, int overallPercentage, String userRole) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.9),
            AppColors.primaryDark.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 80,
                width: 80,
                child: CircularProgressIndicator(
                  value: overallPercentage / 100,
                  strokeWidth: 8,
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                ),
              ),
              CustomTextWidget(
                text: "$overallPercentage%",
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ],
          ),
          const SizedBox(width: 20),
          if (userRole.toLowerCase() == "student") // ✅ Only show for students
            Expanded(
              child: CustomTextWidget(
                text: overallPercentage >= 75
                    ? "Excellent! Keep it up"
                    : "Try to attend more classes",
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildStatChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildChip("Present", totalPresent, Colors.green),
        _buildChip("Absent", totalAbsent, Colors.red),
      ],
    );
  }

  Widget _buildChip(String label, int count, Color color) {
    return Chip(
      backgroundColor: color.withOpacity(0.1),
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: CustomTextWidget(
          text: "$label: $count",
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 14),
    );
  }

  Widget _buildSubjectSummary(bool isDark, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          text: "Subject-wise Performance",
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: textColor,
        ),
        const SizedBox(height: 10),
        ...subjectSummary.entries.map((entry) {
          final subject = entry.key;
          final data = entry.value;
          final percentage = data["percentage"];
          final color = percentage >= 75
              ? Colors.green
              : (percentage >= 50 ? Colors.orange : Colors.red);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark ? AppColors.primaryDark : AppColors.lightBackground,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(
                  text: subject,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomTextWidget(
                      text: "${data["present"]}/${data["total"]} Present",
                      color: textColor,
                    ),
                    CustomTextWidget(
                      text: "$percentage%",
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                )
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAttendanceTable(bool isDark, Color textColor) {
    final filteredList = this.filteredAttendance;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(
            isDark
                ? AppColors.primaryDark.withOpacity(0.9)
                : AppColors.primary.withOpacity(0.9),
          ),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          dataRowHeight: 60,
          columns: const [
            DataColumn(
                label:
                CustomTextWidget(text: "Name", fontWeight: FontWeight.bold)),
            DataColumn(
                label: CustomTextWidget(
                    text: "Roll No", fontWeight: FontWeight.bold)),
            DataColumn(
                label: CustomTextWidget(
                    text: "Subject", fontWeight: FontWeight.bold)),
            DataColumn(
                label: CustomTextWidget(
                    text: "Status", fontWeight: FontWeight.bold)),
            DataColumn(
                label: CustomTextWidget(
                    text: "Date", fontWeight: FontWeight.bold)),
          ],
          rows: filteredList.map((record) {
            final status = record.status?.toLowerCase() ?? "—";
            final statusColor = status == "present"
                ? Colors.green
                : status == "late"
                ? Colors.orange
                : Colors.red;

            final rowColor = status == "absent"
                ? Colors.red.withOpacity(0.08)
                : status == "late"
                ? Colors.orange.withOpacity(0.08)
                : (isDark
                ? Colors.blueAccent.withOpacity(0.08)
                : Colors.blueAccent.withOpacity(0.08));

            return DataRow(
              color: MaterialStateProperty.all(rowColor),
              cells: [
                DataCell(CustomTextWidget(
                  text: record.student?.studentName ?? "—",
                  color: textColor,
                )),
                DataCell(CustomTextWidget(
                  text: record.student?.rollNumber ?? "—",
                  color: textColor,
                )),
                DataCell(CustomTextWidget(
                  text: record.subject?.name ?? "—",
                  color: textColor,
                )),
                DataCell(Text(
                  record.status ?? "—",
                  style:
                  TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                )),
                DataCell(CustomTextWidget(
                  text: record.date?.split("T")[0] ?? "—",
                  color: textColor,
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Subject dropdown filter
  Widget _buildSubjectDropdown() {
    final subjects = ["All Subjects", ...subjectSummary.keys];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonFormField<String>(
        value: _selectedSubject,
        items: subjects.map((subject) {
          return DropdownMenuItem(
            value: subject,
            child: Text(
              subject,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _selectedSubject = val;
            });
          }
        },
        decoration: InputDecoration(
          hintText: "Select Subject",
          hintStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: AppColors.darkCard, // your custom background color
          border: InputBorder.none, // removes outline/border
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        dropdownColor: AppColors.darkCard, // dropdown menu background
        style: const TextStyle(color: Colors.white),
        iconEnabledColor: Colors.white, // dropdown arrow color
      ),
    );
  }

}
