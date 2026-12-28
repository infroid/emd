import 'package:flutter/widgets.dart';

import 'widgets/doctor_chat_page.dart';
import 'widgets/sample_chat_page.dart';

/// The chat between the clinic and a patient. With the [id] of a reply: the real chat, from the side of the clinic. Without: the question on
/// the third day as the patient sees it in the app, a sample to try out.
class PxChatScreen extends StatelessWidget {
  const PxChatScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context) => id == null ? const SampleChatPage() : DoctorChatPage(replyId: id!);
}
