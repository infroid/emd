import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart';

import 'widgets/doctor_chat_page.dart';
import 'widgets/sample_chat_page.dart';

/// The question on the third day, over WhatsApp. With the [id] of a reply: the real chat, from the side of the clinic. Without: a sample from
/// the side of the patient.
class WaFollowScreen extends StatelessWidget {
  const WaFollowScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context) =>
      id == null ? const SampleChatPage(SampleChatKind.followUp) : DoctorChatPage(replyId: id!);
}
