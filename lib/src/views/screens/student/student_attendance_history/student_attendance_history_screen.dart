import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/model/attendance_model.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class StudentAttendanceHistoryScreen extends StatefulWidget {
  static const routeName = "/StudentAttendanceHistoryScreen";
  const StudentAttendanceHistoryScreen({super.key});

  @override
  State<StudentAttendanceHistoryScreen> createState() =>
      _StudentAttendanceHistoryScreenState();
}

class _StudentAttendanceHistoryScreenState
    extends State<StudentAttendanceHistoryScreen> with TickerProviderStateMixin {
  Map<String, Map<String, dynamic>> subjectSummary = {};
  bool isLoading = true;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchAttendanceData();
  }

  Future<void> fetchAttendanceData() async {
    setState(() => isLoading = true);
    try {
      final attendanceService =
      Provider.of<AttendanceService>(context, listen: false);

      final allAttendance =
      await attendanceService.getAttendance(context: context);

      // Subject-wise calculation
      Map<String, Map<String, dynamic>> summary = {};
      for (var item in allAttendance) {
        final subjectName = item.subject?.name ?? "Unknown Subject";
        final status = item.status ?? "absent";

        if (!summary.containsKey(subjectName)) {
          summary[subjectName] = {"present": 0, "total": 0, "percentage": 0};
        }

        summary[subjectName]!["total"] += 1;
        if (status.toLowerCase() == "present") {
          summary[subjectName]!["present"] += 1;
        }
      }

      // Calculate percentages
      summary.forEach((key, value) {
        value["percentage"] =
            ((value["present"] / value["total"]) * 100).toDouble();
      });

      setState(() {
        subjectSummary = summary;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("❌ Attendance Fetch Error: $e");
      setState(() => isLoading = false);
    }
  }

  double getOverallPercentage() {
    if (subjectSummary.isEmpty) return 0;
    double totalPercent = 0;
    subjectSummary.forEach((subject, data) {
      totalPercent += (data["percentage"] ?? 1).toDouble();
    });
    return totalPercent / subjectSummary.length;
  }

  List<Map<String, dynamic>> getSubjectAttendanceList() {
    List<Map<String, dynamic>> list = [];
    subjectSummary.forEach((subjectName, data) {
      list.add({
        "subject": subjectName,
        "attendance": data["percentage"] ?? 0,
        "present": data["present"] ?? 0,
        "total": data["total"] ?? 0,
      });
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final attendanceService = Provider.of<AttendanceService>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        title: CustomTextWidget(
          text: "Attendance History",
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
        bottom: TabBar(
          automaticIndicatorColorAdjustment: false,
          controller: _tabController,
          tabs: const [
            Tab(text: "Overview"),
            Tab(text: "Subjects"),
          ],
        ),
      ),
      body: attendanceService.isLoading || isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          buildOverviewTab(isDark),
          buildSubjectListTab(isDark),
        ],
      ),
    );
  }

  Widget buildOverviewTab(bool isDark) {
    final data = getSubjectAttendanceList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                CustomTextWidget(
                  text: "Overall Attendance",
                  fontSize: 18,
                  color: isDark? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 12),
                CustomTextWidget(
                  text: "${getOverallPercentage().toStringAsFixed(1)}%",
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          buildAttendanceBarChart(data, isDark),
        ],
      ),
    );
  }

  Widget buildSubjectListTab(bool isDark) {
    final subjects = getSubjectAttendanceList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextWidget(
                        text: subject["subject"],
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                      const SizedBox(height: 6),
                      CustomTextWidget(
                        text: "${subject["present"]}/${subject["total"]} classes",
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ],
                  ),
                ),
                CustomTextWidget(
                  text: "${(subject["attendance"] as double).toStringAsFixed(1)}%",
                  fontSize: 16, // apni desired size
                  fontWeight: FontWeight.bold,
                  color: subject["attendance"] >= 75
                      ? Colors.green
                      : (subject["attendance"] >= 50 ? Colors.orange : Colors.red),
                ),

              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildAttendanceBarChart(
      List<Map<String, dynamic>> data, bool isDark) {
    return Container(
      height: 350,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          maxY: 100,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawHorizontalLine: true,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                getTitlesWidget: (value, meta) => Text(
                  "${value.toInt()}%",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        data[index]["subject"],
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(data.length, (index) {
            final percentage = (data[index]["attendance"] as double);
            Color barColor = percentage >= 75
                ? Colors.green
                : (percentage >= 50 ? Colors.orange : Colors.red);

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: percentage,
                  width: 28,
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [barColor.withOpacity(0.7), barColor],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100,
                    color: isDark ? Colors.white12 : Colors.grey.shade200,
                  ),
                ),
              ],
              showingTooltipIndicators: [0],
            );
          }),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final subject = data[group.x.toInt()]["subject"];
                final attendance = (data[group.x.toInt()]["attendance"] as double)
                    .toStringAsFixed(1);
                return BarTooltipItem(
                  "$subject\n$attendance%",
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

}
