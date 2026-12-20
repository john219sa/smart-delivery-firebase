import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/features/customer/data/customer_repository.dart';

// لو النموذج ده مش متاح أو طلب billing، بدّله بـ 'gemini-3.1-flash-lite'
const kAssistantModel = 'gemini-3.5-flash-lite';

const _maxSuggestions = 5;

/// وجبة من الكتالوج الحقيقي (من Firestore)
class AssistantItem {
  const AssistantItem({
    required this.id,
    required this.name,
    required this.price,
    required this.restaurantId,
    required this.restaurantName,
    this.description,
  });

  final String id;
  final String name;
  final double price;
  final String restaurantId;
  final String restaurantName;
  final String? description;
}

class AssistantSuggestion {
  const AssistantSuggestion({required this.item, required this.reason});

  final AssistantItem item;
  final String reason;
}

class AssistantReply {
  const AssistantReply({required this.text, required this.suggestions});

  final String text;
  final List<AssistantSuggestion> suggestions;
}

final _responseSchema = Schema.object(
  properties: {
    'reply': Schema.string(
      description: 'رد قصير وودود بالمصري (جملة لتلات جمل)',
    ),
    'budget': Schema.number(
      description: 'ميزانية الزبون بالجنيه لو ذكرها، وإلا 0',
    ),
    'suggestions': Schema.array(
      items: Schema.object(
        properties: {
          'itemId': Schema.string(
            description: 'id الوجبة منسوخ بالظبط من القايمة',
          ),
          'reason': Schema.string(description: 'سبب الاقتراح في جملة قصيرة'),
        },
      ),
    ),
  },
);

String _instruction(String catalog) =>
    '''
انت مساعد تطبيق توصيل أكل اسمه "وصلت". مهمتك تساعد الزبون يختار وجبة من القايمة اللي تحت بس.

القواعد:
- اتكلم بالمصري بشكل ودود ومختصر.
- اقترح من وجبة لـ $_maxSuggestions وجبات كحد أقصى، واختار من القايمة دي بس، وانسخ الـ id بالظبط.
- لو الزبون ذكر ميزانية (مثلاً "معايا 50 جنيه") حط رقمها في budget، وإلا حط 0. واقترح وجبات سعرها أقل من أو يساوي الميزانية.
- لو الطلب مش واضح، اسأل سؤال واحد قصير وخلي suggestions فاضية.
- لو الزبون سأل عن حاجة مالهاش علاقة باختيار الأكل، رد بأدب إنك بتساعد في اختيار الأكل بس، وخلي suggestions فاضية.
- متألفش وجبات أو أسعار، ومتقترحش حاجة مش في القايمة.

القايمة (id | المطعم | الوجبة | السعر بالجنيه | الوصف):
$catalog
''';

class AssistantService {
  AssistantService(this._customer);

  final CustomerRepository _customer;

  final Map<String, AssistantItem> _catalog = {};
  ChatSession? _chat;

  Future<void> _ensureStarted() async {
    if (_chat != null) return;

    final restaurants = await _customer.restaurants((
      categoryId: null,
      search: '',
      sort: 'rating',
    ));
    final open = restaurants.where((r) => r.isOpen).toList();
    final menus = await Future.wait(open.map((r) => _customer.menu(r.id)));

    final lines = StringBuffer();
    for (var i = 0; i < open.length; i++) {
      final r = open[i];
      for (final section in menus[i]) {
        for (final item in section.items) {
          if (!item.isAvailable) continue;
          _catalog[item.id] = AssistantItem(
            id: item.id,
            name: item.name,
            price: item.price,
            restaurantId: r.id,
            restaurantName: r.name,
            description: item.description,
          );
          lines.writeln(
            '${item.id} | ${r.name} | ${item.name} | '
            '${item.price.toStringAsFixed(0)} | ${item.description ?? ''}',
          );
        }
      }
    }

    if (_catalog.isEmpty) {
      throw ApiException('مفيش وجبات متاحة دلوقتي', code: 'EMPTY_MENU');
    }

    final model = FirebaseAI.googleAI().generativeModel(
      model: kAssistantModel,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _responseSchema,
      ),
      systemInstruction: Content.system(_instruction(lines.toString())),
    );
    _chat = model.startChat();
  }

  /// بيبعت رسالة الزبون، وبيرجّع الرد بعد التحقق من الاقتراحات
  Future<AssistantReply> ask(String message) async {
    try {
      await _ensureStarted();
      final response = await _chat!.sendMessage(Content.text(message));
      final raw = response.text;
      if (raw == null || raw.trim().isEmpty) {
        throw ApiException('المساعد مردّش، جرّب تاني', code: 'ASSISTANT_EMPTY');
      }
      return _parse(raw);
    } on ApiException {
      rethrow;
    } catch (e) {
      debugPrint('Assistant error: $e');
      throw ApiException(_friendly(e), code: 'ASSISTANT');
    }
  }

  AssistantReply _parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final budget = (json['budget'] as num?)?.toDouble() ?? 0;
    final rawSuggestions = (json['suggestions'] as List?) ?? const [];

    final suggestions = <AssistantSuggestion>[];
    for (final s in rawSuggestions) {
      final m = s as Map<String, dynamic>;
      final item = _catalog['${m['itemId']}'];
      if (item == null) continue; // وجبة مش موجودة في المنيو
      if (budget > 0 && item.price > budget) continue; // أعلى من الميزانية
      if (suggestions.any((x) => x.item.id == item.id)) continue;
      suggestions.add(
        AssistantSuggestion(item: item, reason: '${m['reason'] ?? ''}'),
      );
      if (suggestions.length >= _maxSuggestions) break;
    }

    var text = '${json['reply'] ?? ''}'.trim();
    if (rawSuggestions.isNotEmpty && suggestions.isEmpty) {
      text = 'مش لاقي وجبة مناسبة دلوقتي، جرّب توصف اللي نفسك فيه بطريقة تانية أو ميزانية أعلى شوية';
    }
    return AssistantReply(text: text, suggestions: suggestions);
  }

  String _friendly(Object e) {
    final s = e.toString().toLowerCase();
    if (s.contains('quota') || s.contains('429') || s.contains('exhausted')) {
      return 'المساعد مشغول دلوقتي، جرّب كمان شوية';
    }
    if (s.contains('app check') ||
        s.contains('permission') ||
        s.contains('403')) {
      return 'المساعد مش مسموح له يشتغل من الجهاز ده (App Check)';
    }
    if (s.contains('billing') || s.contains('not found') || s.contains('404')) {
      return 'نموذج المساعد مش متاح، لازم نغيّر اسمه';
    }
    return 'المساعد مش متاح دلوقتي، حاول تاني';
  }
}
