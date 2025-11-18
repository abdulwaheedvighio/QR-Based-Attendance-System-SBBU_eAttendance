import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/service/announcement_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_images.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:intl/intl.dart';

class AnnouncementListScreen extends StatefulWidget {
  const AnnouncementListScreen({super.key});

  @override
  State<AnnouncementListScreen> createState() => _AnnouncementListScreenState();
}

class _AnnouncementListScreenState extends State<AnnouncementListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AnnouncementService>(context, listen: false)
          .fetchAnnouncements(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<AnnouncementService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title:  Text("Announcements"),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),

      body: service.isLoading
          ? const Center(child: CircularProgressIndicator())
          : service.announcements.isEmpty
          ? Center(
        child: Text(
          "No announcements yet.",
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black54,
            fontSize: 16,
          ),
        ),
      )

          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: service.announcements.length,
        itemBuilder: (context, index) {
          final ann = service.announcements[index];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 4,
            color: isDark ? AppColors.darkCard : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? Colors.white12 : Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Logo and University Info
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(AppImages.appLogo, width: 50, height: 50),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          //crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextWidget(
                              text: "Shaheed Benazir Bhutto University",
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                            CustomTextWidget(
                              text: "Shaheed Benazirabad",
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                            CustomTextWidget(
                              text: "Knowledge, Commitment, Leadership",
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Announcement Title
                  CustomTextWidget(
                    text: ann.title,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),

                  const SizedBox(height: 8),

                  // Announcement Message
                  CustomTextWidget(
                    text: ann.message,
                    fontSize: 12,
                    textAlign: TextAlign.justify,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),

                  const SizedBox(height: 12),

                  // Target Info
                  Text(
                    "Target: ${ann.targetType == 'All' ? 'All Users' : (ann.targetType == 'Student' ? 'Students' : 'Specific Teachers')}",
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Footer with Date and Approval
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Approved by Admin",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.greenAccent.shade200 : Colors.green.shade700,
                        ),
                      ),
                      Text(
                        DateFormat("dd MMM yyyy, hh:mm a").format(ann.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

        },
      ),
    );
  }
}
