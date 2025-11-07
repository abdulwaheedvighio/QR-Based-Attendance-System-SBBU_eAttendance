import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';


class StudentAttendanceHistoryScreen extends StatefulWidget {
  static const routeName = "/StudentAttendanceHistoryScreen";
  const StudentAttendanceHistoryScreen({super.key});

  @override
  State<StudentAttendanceHistoryScreen> createState() =>
      _StudentAttendanceHistoryScreenState();
}

class _StudentAttendanceHistoryScreenState
    extends State<StudentAttendanceHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Dummy subject attendance data
  final List<Map<String, dynamic>> subjectAttendance = [
    {"subject": "Mobile App Dev", "teacher": "Abdul Waheed", "code": "DEV101", "attendance": 90},
    {"subject": "Database Systems", "teacher": "Ali Raza", "code": "DBS202", "attendance": 80},
    {"subject": "Operating Systems", "teacher": "Sara Khan", "code": "OS303", "attendance": 75},
    {"subject": "Software Engg", "teacher": "Usman Khan", "code": "SE404", "attendance": 88},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double getOverallPercentage() {
    double total = 0;
    for (var s in subjectAttendance) {
      total += s["attendance"];
    }
    return total / subjectAttendance.length;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: CustomTextWidget(
          text: "Attendance History",
          fontSize: 20,
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            CupertinoIcons.back,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor:
          isDark ? AppColors.darkTextPrimary : AppColors.darkBackground,
          tabs: const [
            Tab(text: "Monthly"),
            Tab(text: "Overall"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          /// ---------- Monthly Attendance Tab ----------
          ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: 6, // filhal dummy data
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                      horizontal: USizes.defaultSpace,
                      vertical: USizes.defaultSpace,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? AppColors.lightText.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomTextWidget(
                            text: "09:00 AM",
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightText,
                          ),
                          SizedBox(width: USizes.spaceBtwItems),
                          CustomTextWidget(
                            text: "Mobile App Dev",
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightText,
                          ),
                        ],
                      ),
                      SizedBox(height: USizes.spaceBtwItems),
                      Row(
                        children: [
                          CustomTextWidget(
                            text: "DEV 101",
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightText,
                          ),
                          SizedBox(width: USizes.spaceBtwItems),
                          CustomTextWidget(
                            text: "Abdul Waheed",
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightText,
                          ),
                          const Spacer(),
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          /// ---------- Overall Attendance Tab ----------
          ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ...subjectAttendance.map((subject) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? AppColors.lightText.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Subject Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextWidget(
                                text: subject["subject"],
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightText,
                              ),
                              const SizedBox(height: 4),
                              CustomTextWidget(
                                text:
                                "${subject["code"]} | ${subject["teacher"]}",
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.darkTextPrimary.withOpacity(0.7)
                                    : Colors.grey[700],
                              ),
                            ],
                          ),
                        ),

                        // Attendance Percentage
                        CustomTextWidget(
                          text: "${subject["attendance"]}%",
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: subject["attendance"] >= 75
                              ? Colors.green
                              : Colors.red,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),

              // Overall Percentage Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.bar_chart, size: 50, color: Colors.white),
                    const SizedBox(height: 8),
                    CustomTextWidget(
                      text:
                      "Overall Attendance: ${getOverallPercentage().toStringAsFixed(1)}%",
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
