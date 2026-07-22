class ChatMessageRequest {
  const ChatMessageRequest({required this.message});

  final String message;

  Map<String, dynamic> toJson() {
    return {'message': message};
  }
}

class ToolCallInfo {
  const ToolCallInfo({
    required this.toolName,
    this.arguments,
    this.result,
  });

  final String toolName;
  final String? arguments;
  final String? result;

  factory ToolCallInfo.fromJson(Map<String, dynamic> json) {
    return ToolCallInfo(
      toolName: json['toolName']?.toString() ?? '',
      arguments: json['arguments']?.toString(),
      result: json['result']?.toString(),
    );
  }
}

class ChatMessageResponse {
  const ChatMessageResponse({
    required this.type,
    this.response,
    this.answer,
    this.reason,
    required this.missingFields,
    this.actionId,
    this.confirmationData,
    required this.usedTools,
    this.errorCode,
    required this.executedToolCalls,
    this.pendingAction,
    this.createdAt,
  });

  final String type; // 'answer' | 'clarification_required' | 'confirmation_required' | 'error'
  final String? response;
  final String? answer;
  final String? reason;
  final List<String> missingFields;
  final String? actionId;
  final Map<String, dynamic>? confirmationData;
  final List<String> usedTools;
  final String? errorCode;
  final List<ToolCallInfo> executedToolCalls;
  final Map<String, dynamic>? pendingAction;
  final DateTime? createdAt;

  String get textContent {
    if (answer != null && answer!.trim().isNotEmpty) return answer!;
    if (response != null && response!.trim().isNotEmpty) return response!;
    if (reason != null && reason!.trim().isNotEmpty) return reason!;
    return 'Không có nội dung phản hồi.';
  }

  factory ChatMessageResponse.fromJson(Map<String, dynamic> json) {
    return ChatMessageResponse(
      type: json['type']?.toString() ?? 'answer',
      response: json['response']?.toString(),
      answer: json['answer']?.toString(),
      reason: json['reason']?.toString(),
      missingFields: (json['missingFields'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      actionId: json['actionId']?.toString(),
      confirmationData: json['confirmationData'] is Map
          ? (json['confirmationData'] as Map).cast<String, dynamic>()
          : null,
      usedTools: (json['usedTools'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      errorCode: json['errorCode']?.toString(),
      executedToolCalls: (json['executedToolCalls'] as List? ?? [])
          .whereType<Map>()
          .map((item) => ToolCallInfo.fromJson(item.cast()))
          .toList(),
      pendingAction: json['pendingAction'] is Map
          ? (json['pendingAction'] as Map).cast<String, dynamic>()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class ActionConfirmResponse {
  const ActionConfirmResponse({
    required this.success,
    required this.alreadyProcessed,
    required this.actionId,
    this.maintenanceRequestId,
    required this.message,
  });

  final bool success;
  final bool alreadyProcessed;
  final String actionId;
  final int? maintenanceRequestId;
  final String message;

  factory ActionConfirmResponse.fromJson(Map<String, dynamic> json) {
    return ActionConfirmResponse(
      success: json['success'] == true,
      alreadyProcessed: json['alreadyProcessed'] == true,
      actionId: json['actionId']?.toString() ?? '',
      maintenanceRequestId: json['maintenanceRequestId'] != null
          ? int.tryParse(json['maintenanceRequestId'].toString())
          : null,
      message: json['message']?.toString() ?? '',
    );
  }
}

class ChatHistoryItem {
  const ChatHistoryItem({
    required this.id,
    required this.role,
    required this.content,
    this.createdAt,
  });

  final int id;
  final String role; // 'user' | 'model'
  final String content;
  final DateTime? createdAt;

  factory ChatHistoryItem.fromJson(Map<String, dynamic> json) {
    return ChatHistoryItem(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      role: json['role']?.toString() ?? 'user',
      content: json['content']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

enum ActionState { none, pending, confirmed, cancelled }

class ChatUiMessage {
  ChatUiMessage({
    required this.id,
    required this.role,
    required this.content,
    this.createdAt,
    this.type = 'answer',
    this.actionId,
    this.confirmationData,
    this.actionState = ActionState.none,
    this.statusMessage,
  });

  final String id;
  final String role; // 'user' | 'model'
  String content;
  final DateTime? createdAt;
  final String type;
  final String? actionId;
  final Map<String, dynamic>? confirmationData;
  ActionState actionState;
  String? statusMessage;

  bool get isUser => role == 'user';
  bool get isConfirmationRequired =>
      type == 'confirmation_required' &&
      actionId != null &&
      actionState == ActionState.pending;
}
