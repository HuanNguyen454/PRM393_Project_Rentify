import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/chat_models.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ApiChatRepository(ref.watch(apiClientProvider));
});

abstract class ChatRepository {
  Future<ChatMessageResponse> sendMessage(ChatMessageRequest request);
  Future<ActionConfirmResponse> confirmAction(String actionId);
  Future<ActionConfirmResponse> cancelAction(String actionId);
  Future<List<ChatHistoryItem>> getHistory();
  Future<void> clearHistory();
}

class ApiChatRepository implements ChatRepository {
  const ApiChatRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<ChatMessageResponse> sendMessage(ChatMessageRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/chat/messages',
      data: request.toJson(),
    );
    return ChatMessageResponse.fromJson(response);
  }

  @override
  Future<ActionConfirmResponse> confirmAction(String actionId) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/chat/actions/$actionId/confirm',
    );
    return ActionConfirmResponse.fromJson(response);
  }

  @override
  Future<ActionConfirmResponse> cancelAction(String actionId) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/chat/actions/$actionId/cancel',
    );
    return ActionConfirmResponse.fromJson(response);
  }

  @override
  Future<List<ChatHistoryItem>> getHistory() async {
    final response = await _apiClient.get<List<dynamic>>('api/chat/history');
    return response
        .whereType<Map>()
        .map((item) => ChatHistoryItem.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<void> clearHistory() async {
    await _apiClient.delete<void>('api/chat/history');
  }
}
