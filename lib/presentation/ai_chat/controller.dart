import 'package:base_getx/core/models/chat_ai/ai_messages.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AIChatController extends GetxController {
  static AIChatController get call => Get.find();
  final inputController = TextEditingController();
  final _aiChatRepository = AIChatRepository.call;
  final listController = RefreshController();

  final _conversation = RxList<AIMessage>();
  List<AIMessage> get conversation => _conversation;

  final lastMessage = ''.obs;
  final loading = false.obs;

//   void _initFCM() {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       final notification = message.data['message'];
//       if (notification != null) {
//         lastMessage.value = notification ?? '';
//       }
//     });
//   }

  void getConversation() async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    final data = await _aiChatRepository.getMessages();
    _conversation.value = data;
    EasyLoading.dismiss();
    listController.loadComplete();
    listController.refreshCompleted();
    listController.loadNoData();
  }

  void sendMessage(String message) async {
    loading.value = true;
    _conversation.insert(
      0,
      AIMessage(
        authorId: UserRepository.call.partnerId,
        body: "<p>$message</p>",
      ),
    );
    _conversation.insert(
      0,
      AIMessage(
        authorId: -1,
        body: '',
      ),
    );
    final msgResponse = await _aiChatRepository.postMessage(message);
    loading.value = false;
    _conversation.removeAt(0);
    _conversation.insert(0, msgResponse);
  }

  @override
  void onClose() {
    inputController.dispose();
    listController.dispose();
    super.onClose();
  }
}
