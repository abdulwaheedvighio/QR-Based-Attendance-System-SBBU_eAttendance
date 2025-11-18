import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/service/announcement_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class AdminAnnouncementScreen extends StatefulWidget {
  const AdminAnnouncementScreen({super.key});

  @override
  State<AdminAnnouncementScreen> createState() => _AdminAnnouncementScreenState();
}

class _AdminAnnouncementScreenState extends State<AdminAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _targetType = "All";
  List<String> _selectedTeacherIds = [];

  @override
  void initState() {
    super.initState();
    // 🔥 Load announcements on start
    Future.microtask(() {
      Provider.of<AnnouncementService>(context, listen: false)
          .fetchAnnouncements(context);
    });
  }

  Future<void> _submitAnnouncement(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final service = Provider.of<AnnouncementService>(context, listen: false);

    final success = await service.createAnnouncement(
      context: context,
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      targetType: _targetType,
      targetTeacherIds: _selectedTeacherIds,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Announcement sent successfully!")),
      );
      _titleController.clear();
      _messageController.clear();
      setState(() {
        _targetType = "All";
        _selectedTeacherIds = [];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(service.errorMessage ?? "Failed to send.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<AnnouncementService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Announcements"),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),

      body: RefreshIndicator(
        onRefresh: () => service.fetchAnnouncements(context),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= FORM =================
              const Text(
                "Create Announcement",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Title

                    CustomTextFormFieldWidget(
                    controller: _titleController,
                    hintText: "Title",
                    validator: (v) => v!.isEmpty ? "Enter title" : null,
                ),

                    // TextFormField(
                    //   controller: _titleController,
                    //   decoration: InputDecoration(
                    //     labelText: "Title",
                    //     border: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(12),
                    //     ),
                    //   ),
                    //   validator: (v) => v!.isEmpty ? "Enter title" : null,
                    // ),
                    const SizedBox(height: 16),

                    // Message

                    CustomTextFormFieldWidget(
                      controller: _messageController,
                      hintText: "Message",
                      maxLines: 4,
                      validator: (v) => v!.isEmpty ? "Enter message" : null,

                    ),

                    // TextFormField(
                    //   controller: _messageController,
                    //   maxLines: 4,
                    //   decoration: InputDecoration(
                    //     labelText: "Message",
                    //     alignLabelWithHint: true,
                    //     border: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(12),
                    //     ),
                    //   ),
                    //   validator: (v) => v!.isEmpty ? "Enter message" : null,
                    // ),
                    const SizedBox(height: 16),

                    // Target Type
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: DropdownButton<String>(
                        value: _targetType,
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (val) => setState(() => _targetType = val!),
                        items: const [
                          DropdownMenuItem(
                              value: "All", child: Text("All Users")),
                          DropdownMenuItem(
                              value: "Teacher",
                              child: Text("Specific Teacher")),
                        ],
                      ),
                    ),

                    if (_targetType == "Teacher") ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey.shade900
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Teacher selection list will be added here...",
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: service.isLoading
                            ? null
                            : () => _submitAnnouncement(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2.0),
                          ),
                        ),
                        child: Text(
                          service.isLoading
                              ? "Sending..."
                              : "Send Announcement",
                          style: TextStyle(fontSize: 16,color: AppColors.darkTextPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
              const Divider(),
              const SizedBox(height: 10),

              // ================= LIST =================
              const Text(
                "All Announcements",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (service.isLoading && service.announcements.isEmpty)
                const Center(child: CircularProgressIndicator()),

              if (!service.isLoading && service.announcements.isEmpty)
                const Center(
                  child: Text(
                    "No announcements yet.",
                    style: TextStyle(fontSize: 14),
                  ),
                ),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: service.announcements.length,
                itemBuilder: (context, index) {
                  final a = service.announcements[index];
                  return Card(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        a.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: CustomTextWidget(text: a.message, textAlign: TextAlign.justify,color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,fontSize: 11,),
                      trailing: Text(
                        "${a.createdAt.day}/${a.createdAt.month}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
