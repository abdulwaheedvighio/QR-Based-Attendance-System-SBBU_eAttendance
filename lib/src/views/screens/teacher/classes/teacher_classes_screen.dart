import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/subject_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class TeacherClassesTimetableScreen extends StatefulWidget {
  const TeacherClassesTimetableScreen({super.key});

  @override
  State<TeacherClassesTimetableScreen> createState() =>
      _TeacherClassesTimetableScreenState();
}

class _TeacherClassesTimetableScreenState
    extends State<TeacherClassesTimetableScreen> {
  List<Subjects> assignedSubjects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssignedSubjects();
  }

  Future<void> _fetchAssignedSubjects() async {
    final subjectService = Provider.of<SubjectService>(context, listen: false);

    setState(() => isLoading = true);

    final subjects = await subjectService.getAssignedSubjects(context);

    if (!mounted) return;

    setState(() {
      assignedSubjects = subjects;
      isLoading = false;
    });
  }

  Widget _buildTimetableDataTable(bool isDark) {
    final days = ["Mon", "Tue", "Wed", "Thu", "Fri"];
    final periods = ["09:00 - 10:30", "10:45 - 12:15", "12:30 - 14:00", "14:15 - 15:45"];

    final userDetail = Provider.of<UserDetailProvider>(context,listen: false);
    // Dummy timetable mapping
    Map<String, List<Subjects?>> timetable = {};
    int subjectIndex = 0;
    for (var day in days) {
      timetable[day] = [];
      for (int i = 0; i < periods.length; i++) {
        timetable[day]!.add(subjectIndex < assignedSubjects.length ? assignedSubjects[subjectIndex] : null);
        subjectIndex++;
        if (subjectIndex >= assignedSubjects.length) subjectIndex = 0;
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
          isDark ? Colors.blueGrey[700] : Colors.blue[200],
        ),
        headingTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        dataRowHeight: 60,
        columns: [
           DataColumn(
            label: CustomTextWidget(
              text: "Period",
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          for (var day in days)
            DataColumn(
              label: CustomTextWidget(
                text: day,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
        ],
        rows: [
          for (int p = 0; p < periods.length; p++)
            DataRow(
              cells: [
                DataCell(CustomTextWidget(
                  text: periods[p],
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                )),
                for (var day in days)
                  DataCell(
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                       // color: isDark ? Colors.blueGrey[600] : Colors.blue[50],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomTextWidget(
                            text: timetable[day]![p]?.name ?? "-",
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            textAlign: TextAlign.center,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,

                          ),
                          CustomTextWidget(
                            text: "(${userDetail.user!.name ?? '-'})",
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Timetable"),
        centerTitle: true,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAssignedSubjects,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : assignedSubjects.isEmpty
            ? const Center(child: Text("No subjects assigned."))
            : Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildTimetableDataTable(isDark),
        ),
      ),
    );
  }
}
