import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/chat_ai/ai_messages.dart';
import 'package:base_getx/core/models/post_data/post_data.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class AIChatRepository {
  static AIChatRepository get call => Injection.locator<AIChatRepository>();

  int _threadId = -1;

  Future<List<AIMessage>> getMessages() async {
    final data = await ApiService.call().getAIMessages({});
    _threadId = data.result['channel_info']['id'];
    if (data.result['messages'] != null) {
      return (data.result['messages'] as List<dynamic>).map((e) => AIMessage.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  Future<AIMessage> postMessage(String message) async {
    final postData = PostData();
    final response = await ApiService.call().postMessage(postData.toJson({'thread_id': _threadId, 'message': message}));
    return AIMessage.fromJson(response.result);
  }
}