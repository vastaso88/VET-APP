import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_radii.dart';
import '../../../l10n/l10n.dart';
import '../../account_consents/application/chat_notice.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/presentation/pages/pet_detail_page.dart';
import '../data/chat_demo_store.dart';
import 'pages/chat_conversation_detail_page.dart';

/// Starts a new chat about a pet and opens it. The one way in, shared by the
/// pet's Chat tab, by Home and by the widget: first the number of chats per pet, then the
/// notice of the first chat, and only then the conversation. The limits of the
/// plan are the server's and are met when a question is sent.
///
/// With no room for another chat it says so and offers the pet's chats, where an old
/// one can be deleted; not when they are already on the page ([fromChats]).
Future<void> startChatWithPet(
  BuildContext context, {
  required String petId,
  required String petName,
  bool fromChats = false,
  Future<bool> Function(BuildContext context) noticeGate = ChatNotice.ensure,
}) async {
  final store = ChatDemoStore.instance;
  if (!store.canStartConversation(petId)) {
    await _showLimitDialog(context, petId, petName, offerChats: !fromChats);
    return;
  }
  // Before the chat exists: declining must not leave an empty one in the list.
  if (!await noticeGate(context) || !context.mounted) return;

  final conversation = store.startConversation(petId: petId, petName: petName);
  // Not awaited: the caller is done as soon as the chat is open.
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChatConversationDetailPage(
        conversationId: conversation.id,
        initialConversation: conversation,
      ),
    ),
  );
}

Future<void> _showLimitDialog(
  BuildContext context,
  String petId,
  String petName, {
  required bool offerChats,
}) async {
  final pet = offerChats ? PetDemoStore.instance.byId(petId) : null;
  final toChats = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.large)),
      title: Text(context.l10n.petsDetailChatLimitTitle),
      content: Text(
        context.l10n.petsDetailChatLimitMessage(ChatDemoStore.maxConversationsPerPet, petName),
      ),
      actions: [
        if (pet == null)
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.petsDetailChatLimitOk),
          )
        else ...[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.petsDetailChatLimitChoose),
          ),
        ],
      ],
    ),
  );
  if (toChats != true || pet == null || !context.mounted) return;
  unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PetDetailPage(pet: pet, initialTab: PetDetailPage.chatTab),
      ),
    ),
  );
}
