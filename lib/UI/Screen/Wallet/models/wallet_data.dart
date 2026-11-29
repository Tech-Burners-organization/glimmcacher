// AI Generate Data Model
class AIGenerateData {
  final String id;
  final String url;

  AIGenerateData({
    required this.id,
    required this.url,
  });

  factory AIGenerateData.fromJson(Map<String, dynamic> json) {
    return AIGenerateData(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
    };
  }
}

// Image Video Data Model
class ImageVideoData {
  final AIGenerateData? aiGenerate;
  final Map<String, dynamic>? otherData;

  ImageVideoData({
    this.aiGenerate,
    this.otherData,
  });

  factory ImageVideoData.fromJson(Map<String, dynamic> json) {
    return ImageVideoData(
      aiGenerate: json['aiGenerate'] != null
          ? AIGenerateData.fromJson(json['aiGenerate'] as Map<String, dynamic>)
          : null,
      otherData: Map<String, dynamic>.from(json)..remove('aiGenerate'),
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (aiGenerate != null) {
      data['aiGenerate'] = aiGenerate!.toJson();
    }
    if (otherData != null) {
      data.addAll(otherData!);
    }
    return data;
  }
}

class TextData {
  final String id;
  final String title;
  final String description;

  TextData({
    required this.id,
    required this.title,
    required this.description,
  });

  factory TextData.fromJson(Map<String, dynamic> json) {
    return TextData(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
    };
  }
}

class VoiceData {
  final String id;
  final String title;
  final VoiceLink? voiceLink;

  VoiceData({
    required this.id,
    required this.title,
    this.voiceLink,
  });

  factory VoiceData.fromJson(Map<String, dynamic> json) {
    return VoiceData(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      voiceLink: json['voiceLink'] != null
          ? VoiceLink.fromJson(json['voiceLink'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'voiceLink': voiceLink?.toJson(),
    };
  }
}

class VoiceLink {
  final String id;
  final String url;

  VoiceLink({
    required this.id,
    required this.url,
  });

  factory VoiceLink.fromJson(Map<String, dynamic> json) {
    return VoiceLink(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
    };
  }
}

class WalletMeta {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  WalletMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  factory WalletMeta.fromJson(Map<String, dynamic> json) {
    return WalletMeta(
      page: json['page']?.toInt() ?? 1,
      limit: json['limit']?.toInt() ?? 10,
      total: json['total']?.toInt() ?? 0,
      totalPage: json['totalPage']?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPage': totalPage,
    };
  }
}

class WalletData {
  final String id;
  final String user;
  final String type;
  final VoiceData? voice;
  final TextData? text;
  final ImageVideoData? imageVideo;
  final AIGenerateData? aiGenerate;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  WalletData({
    required this.id,
    required this.user,
    required this.type,
    this.voice,
    this.text,
    this.imageVideo,
    this.aiGenerate,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WalletData.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing WalletData from JSON:');
    print('📦 Raw JSON: $json');
    print('🎨 Raw imageVideo: ${json['imageVideo']}');
    print('🤖 Raw aiGenerate: ${json['aiGenerate']}');

    ImageVideoData? parsedImageVideo;
    if (json['imageVideo'] != null) {
      try {
        if (json['imageVideo'] is Map<String, dynamic>) {
          parsedImageVideo = ImageVideoData.fromJson(json['imageVideo'] as Map<String, dynamic>);
          print('✅ Successfully parsed imageVideo: ${parsedImageVideo.toJson()}');
        } else {
          print('⚠️ imageVideo is not a Map: ${json['imageVideo'].runtimeType}');
        }
      } catch (e) {
        print('❌ Error parsing imageVideo: $e');
      }
    } else {
      print('⚠️ imageVideo is null in JSON');
    }

    AIGenerateData? parsedAIGenerate;
    if (json['aiGenerate'] != null) {
      try {
        if (json['aiGenerate'] is Map<String, dynamic>) {
          parsedAIGenerate = AIGenerateData.fromJson(json['aiGenerate'] as Map<String, dynamic>);
          print('✅ Successfully parsed aiGenerate: ${parsedAIGenerate.toJson()}');
        } else {
          print('⚠️ aiGenerate is not a Map: ${json['aiGenerate'].runtimeType}');
        }
      } catch (e) {
        print('❌ Error parsing aiGenerate: $e');
      }
    } else {
      print('⚠️ aiGenerate is null in JSON');
    }

    return WalletData(
      id: json['_id']?.toString() ?? '',
      user: json['user']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      voice: json['voice'] != null ? VoiceData.fromJson(json['voice'] as Map<String, dynamic>) : null,
      text: json['text'] != null ? TextData.fromJson(json['text'] as Map<String, dynamic>) : null,
      imageVideo: parsedImageVideo,
      aiGenerate: parsedAIGenerate,
      isDeleted: json['isDeleted'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user': user,
      'type': type,
      'voice': voice?.toJson(),
      'text': text?.toJson(),
      'imageVideo': imageVideo?.toJson(),
      'aiGenerate': aiGenerate?.toJson(),
      'isDeleted': isDeleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Helper methods for easy access
  String get displayTitle {
    switch (type) {
      case 'text':
        return text?.title ?? 'Untitled Text';
      case 'voice':
        return voice?.title ?? 'Untitled Voice';
      case 'ai_generate':
        return 'AI Generated Image';
      default:
        return 'Untitled Entry';
    }
  }

  String get displayContent {
    switch (type) {
      case 'text':
        return text?.description ?? 'No content available';
      case 'voice':
        return voice?.title ?? 'No content available';
      case 'ai_generate':
        return 'AI Generated Content';
      default:
        return 'No content available';
    }
  }

  String? get voiceUrl {
    return voice?.voiceLink?.url;
  }

  // Helper method to get AI generated image URL
  String? get aiImageUrl {
    // Try aiGenerate at root level first (new structure)
    if (aiGenerate?.url != null && aiGenerate!.url.isNotEmpty) {
      return aiGenerate!.url;
    }
    // Fallback to imageVideo.aiGenerate (old structure)
    return imageVideo?.aiGenerate?.url;
  }

  // Helper method to get AI generate data
  AIGenerateData? get aiGenerateData {
    // Try aiGenerate at root level first (new structure)
    if (aiGenerate != null) {
      return aiGenerate;
    }
    // Fallback to imageVideo.aiGenerate (old structure)
    return imageVideo?.aiGenerate;
  }
}

class WalletResponse {
  final bool success;
  final String message;
  final List<WalletData> data;
  final WalletMeta meta;

  WalletResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory WalletResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing WalletResponse from JSON:');
    print('📊 Data count: ${(json['data'] as List?)?.length ?? 0}');

    return WalletResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List? ?? [])
          .map((item) => WalletData.fromJson(item as Map<String, dynamic>))
          .toList(),
      meta: WalletMeta.fromJson(json['meta'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
      'meta': meta.toJson(),
    };
  }
}