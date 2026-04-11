class Waypoint {
  const Waypoint({
    required this.x,
    required this.y,
    required this.z,
  });

  final double x;
  final double y;
  final double z;

  factory Waypoint.fromJson(Map<String, dynamic> json) {
    return Waypoint(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      z: (json['z'] as num?)?.toDouble() ?? 0,
    );
  }
}

class QwenResult {
  const QwenResult({
    required this.requestId,
    required this.qwenComplex,
    required this.qwenConfidence,
    required this.qwenError,
    required this.qwenAnswer,
    required this.qwenSceneSummary,
  });

  final String requestId;
  final bool? qwenComplex;
  final double? qwenConfidence;
  final String qwenError;
  final String qwenAnswer;
  final String qwenSceneSummary;

  bool get hasError => qwenError.trim().isNotEmpty;

  const QwenResult.empty()
      : requestId = '',
        qwenComplex = null,
        qwenConfidence = null,
        qwenError = '',
        qwenAnswer = '',
        qwenSceneSummary = '';

  factory QwenResult.fromJson(Map<String, dynamic> json) {
    bool? parseComplex(dynamic raw) {
      if (raw is bool) {
        return raw;
      }
      if (raw is num) {
        return raw != 0;
      }
      if (raw is String) {
        final v = raw.trim().toLowerCase();
        if (v == 'true' || v == '1') {
          return true;
        }
        if (v == 'false' || v == '0') {
          return false;
        }
      }
      return null;
    }

    return QwenResult(
      requestId: (json['request_id'] as String?) ?? '',
      qwenComplex: parseComplex(json['qwen_complex']),
      qwenConfidence: (json['qwen_confidence'] as num?)?.toDouble(),
      qwenError: (json['qwen_error'] as String?) ?? '',
      qwenAnswer: (json['qwen_answer'] as String?) ?? '',
      qwenSceneSummary: (json['qwen_scene_summary'] as String?) ?? '',
    );
  }
}

class CarState {
  const CarState({
    required this.text,
    required this.frameId,
    required this.imageJpegB64,
    required this.rawFrameId,
    required this.rawImageJpegB64,
    required this.waypoints,
    required this.promptProcessing,
    required this.promptUuid,
    required this.promptCompleteTime,
    required this.pendingPromptsCount,
    required this.promptDispatchMode,
    required this.qwenResult,
  });

  final String text;
  final String frameId;
  final String imageJpegB64;
  final String rawFrameId;
  final String rawImageJpegB64;
  final List<Waypoint> waypoints;
  final bool promptProcessing;
  final String? promptUuid;
  final double? promptCompleteTime;
  final int pendingPromptsCount;
  final String promptDispatchMode;
  final QwenResult qwenResult;

  bool get hasImage => imageJpegB64.isNotEmpty;

  factory CarState.empty() {
    return const CarState(
      text: '',
      frameId: '',
      imageJpegB64: '',
      rawFrameId: '',
      rawImageJpegB64: '',
      waypoints: <Waypoint>[],
      promptProcessing: false,
      promptUuid: null,
      promptCompleteTime: null,
      pendingPromptsCount: 0,
      promptDispatchMode: 'single',
      qwenResult: QwenResult.empty(),
    );
  }

  factory CarState.fromJson(Map<String, dynamic> json) {
    final waypointsJson = json['waypoints'] as List<dynamic>? ?? const [];
    final qwenResultJson = json['qwen_result'];
    final qwenResultMap = qwenResultJson is Map<String, dynamic>
        ? qwenResultJson
        : (qwenResultJson is Map ? qwenResultJson.cast<String, dynamic>() : const <String, dynamic>{});

    return CarState(
      text: (json['text'] as String?) ?? '',
      frameId: (json['frame_id'] as String?) ?? '',
      imageJpegB64: (json['image_jpeg_b64'] as String?) ?? '',
      rawFrameId: (json['raw_frame_id'] as String?) ?? '',
      rawImageJpegB64: (json['raw_image_jpeg_b64'] as String?) ?? '',
      waypoints: waypointsJson
          .whereType<Map<String, dynamic>>()
          .map(Waypoint.fromJson)
          .toList(growable: false),
      promptProcessing: json['prompt_processing'] == true,
      promptUuid: (json['prompt_uuid'] as String?)?.trim().isEmpty == true
          ? null
          : (json['prompt_uuid'] as String?),
      promptCompleteTime: (json['prompt_complete_time'] as num?)?.toDouble(),
      pendingPromptsCount: (json['pending_prompts_count'] as num?)?.toInt() ?? 0,
      promptDispatchMode: ((json['prompt_dispatch_mode'] as String?) ?? 'single').trim(),
      qwenResult: QwenResult.fromJson(qwenResultMap),
    );
  }
}