import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/attendance_model.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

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

  // 🔥 NEW: filter variable
  String _selectedFilter = "all";

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    final attendanceService =
    Provider.of<AttendanceService>(context, listen: false);
    final result = await attendanceService.getAttendance(context: context);

    if (mounted) {
      setState(() {
        attendanceList = result;
        _calculateSubjectWiseSummary();
        _calculateOverallStats();
        isLoading = false;
      });
      _controller.forward();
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
      final status = record.status ?? "";

      summary.putIfAbsent(subject, () => {"total": 0, "present": 0});
      summary[subject]!["total"] = (summary[subject]!["total"] ?? 0) + 1;

      if (status.toLowerCase() == "present") {
        summary[subject]!["present"] =
            (summary[subject]!["present"] ?? 0) + 1;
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

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        title: CustomTextWidget(
          text: "Attendance Dashboard",
          fontWeight: FontWeight.bold,
          //style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primary,
        actions: [
          // 🔥 NEW: Refresh icon
          IconButton(
            icon: Icon(Icons.refresh,color: AppColors.lightCard,),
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
                _buildOverallCard(isDark, textColor, overallPercentage),
                const SizedBox(height: 16),
                _buildStatChips(),
                const SizedBox(height: 20),

                if (subjectSummary.isNotEmpty)
                  _buildSubjectSummary(isDark, textColor),

                const SizedBox(height: 20),

                // 🔥 NEW: Filter chips for All / Present / Absent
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

  // 🔥 NEW: Filter chips row
  Widget _buildFilterChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text("All"),
          selected: _selectedFilter == "all",
          onSelected: (_) => setState(() => _selectedFilter = "all"),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: const Text("Present"),
          selected: _selectedFilter == "present",
          onSelected: (_) => setState(() => _selectedFilter = "present"),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: const Text("Absent"),
          selected: _selectedFilter == "absent",
          onSelected: (_) => setState(() => _selectedFilter = "absent"),
        ),
      ],
    );
  }

  Widget _buildOverallCard(bool isDark, Color textColor, int overallPercentage) {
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

              // Text(
              //   "$overallPercentage%",
              //   style: const TextStyle(
              //     color: Colors.white,
              //     fontWeight: FontWeight.bold,
              //     fontSize: 18,
              //   ),
              // ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: CustomTextWidget(
              text:  overallPercentage >= 75
                  ? "Excellent! Keep it up "
                  : "Try to attend more classes ",
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
            ),
          )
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
        text:  "$label: $count",
            color: color, fontWeight: FontWeight.bold, fontSize: 14),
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
          color:
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color:
              isDark ? AppColors.primaryDark : AppColors.lightBackground,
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
    // 🔥 Apply filter before showing data
    final filteredList = attendanceList.where((record) {
      if (_selectedFilter == "all") return true;
      return record.status?.toLowerCase() == _selectedFilter;
    }).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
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
            DataColumn(label: CustomTextWidget(text: "Name",fontWeight: FontWeight.bold,)),
            DataColumn(label: CustomTextWidget(text: "Roll No",fontWeight: FontWeight.bold)),
            DataColumn(label: CustomTextWidget(text: "Subject",fontWeight: FontWeight.bold)),
            DataColumn(label: CustomTextWidget(text: "Status",fontWeight: FontWeight.bold)),
            DataColumn(label: CustomTextWidget(text: "Date",fontWeight: FontWeight.bold)),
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
              color: WidgetStateProperty.all(rowColor),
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
                  style: TextStyle(
                      color: statusColor, fontWeight: FontWeight.bold),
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
}
