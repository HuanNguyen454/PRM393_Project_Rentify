import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../models/chat_models.dart';
import '../repositories/chat_repository.dart';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isClearing = false,
    this.actionProcessingId,
    this.error,
  });

  final List<ChatUiMessage> messages;
  final bool isLoading;
  final bool isSending;
  final bool isClearing;
  final String? actionProcessingId;
  final String? error;

  ChatState copyWith({
    List<ChatUiMessage>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isClearing,
    String? actionProcessingId,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      isClearing: isClearing ?? this.isClearing,
      actionProcessingId: actionProcessingId ?? this.actionProcessingId,
      error: error,
    );
  }
}

final chatViewModelProvider =
    NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);

class ChatNotifier extends Notifier<ChatState> {
  late final ChatRepository _repository;

  @override
  ChatState build() {
    _repository = ref.watch(chatRepositoryProvider);
    Future.microtask(() => loadHistory());
    return const ChatState();
  }

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final history = await _repository.getHistory();
      final uiMessages = history.map((item) {
        return ChatUiMessage(
          id: item.id.toString(),
          role: item.role,
          content: item.content,
          createdAt: item.createdAt,
        );
      }).toList();

      state = state.copyWith(messages: uiMessages, isLoading: false);
    } catch (e) {
      final message = e is AppException ? e.message : e.toString();
      state = state.copyWith(isLoading: false, error: message);
    }
  }

  Future<bool> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    final userMsgId = DateTime.now().millisecondsSinceEpoch.toString();
    final userMessage = ChatUiMessage(
      id: userMsgId,
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );

    final currentMessages = List<ChatUiMessage>.from(state.messages)..add(userMessage);
    state = state.copyWith(
      messages: currentMessages,
      isSending: true,
      error: null,
    );

    try {
      final response = await _repository.sendMessage(
        ChatMessageRequest(message: trimmed),
      );

      final botMsgId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
      final botMessage = ChatUiMessage(
        id: botMsgId,
        role: 'model',
        content: response.textContent,
        createdAt: response.createdAt ?? DateTime.now(),
        type: response.type,
        actionId: response.actionId,
        confirmationData: response.confirmationData,
        actionState: response.type == 'confirmation_required' && response.actionId != null
            ? ActionState.pending
            : ActionState.none,
      );

      final updatedMessages = List<ChatUiMessage>.from(state.messages)..add(botMessage);
      state = state.copyWith(messages: updatedMessages, isSending: false);
      return true;
    } catch (e) {
      final errorMsg = e is AppException ? e.message : e.toString();
      final errorBotMessage = ChatUiMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'model',
        content: 'Lỗi gửi tin nhắn: $errorMsg',
        type: 'error',
        createdAt: DateTime.now(),
      );

      final updatedMessages = List<ChatUiMessage>.from(state.messages)..add(errorBotMessage);
      state = state.copyWith(messages: updatedMessages, isSending: false);
      return false;
    }
  }

  Future<void> confirmAction(String actionId, String messageId) async {
    state = state.copyWith(actionProcessingId: actionId, error: null);

    try {
      final res = await _repository.confirmAction(actionId);

      final updatedList = state.messages.map((msg) {
        if (msg.id == messageId) {
          msg.actionState = ActionState.confirmed;
          msg.statusMessage = res.message.isNotEmpty ? res.message : 'Đã xác nhận thành công.';
        }
        return msg;
      }).toList();

      state = state.copyWith(
        messages: updatedList,
        actionProcessingId: null,
      );
    } catch (e) {
      final message = e is AppException ? e.message : e.toString();
      state = state.copyWith(actionProcessingId: null, error: message);
    }
  }

  Future<void> cancelAction(String actionId, String messageId) async {
    state = state.copyWith(actionProcessingId: actionId, error: null);

    try {
      final res = await _repository.cancelAction(actionId);

      final updatedList = state.messages.map((msg) {
        if (msg.id == messageId) {
          msg.actionState = ActionState.cancelled;
          msg.statusMessage = res.message.isNotEmpty ? res.message : 'Đã hủy hành động.';
        }
        return msg;
      }).toList();

      state = state.copyWith(
        messages: updatedList,
        actionProcessingId: null,
      );
    } catch (e) {
      final message = e is AppException ? e.message : e.toString();
      state = state.copyWith(actionProcessingId: null, error: message);
    }
  }

  Future<void> clearHistory() async {
    state = state.copyWith(isClearing: true, error: null);

    try {
      await _repository.clearHistory();
      state = state.copyWith(messages: [], isClearing: false);
    } catch (e) {
      final message = e is AppException ? e.message : e.toString();
      state = state.copyWith(isClearing: false, error: message);
    }
  }
}
