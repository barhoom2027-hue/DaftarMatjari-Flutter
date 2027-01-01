import 'dart:convert';
import 'package:http/http.dart' as http;

class AiParseResult {
  const AiParseResult({required this.operationType,required this.party,required this.currency,this.amount,this.summary=''});
  final String operationType,party,currency,summary;
  final double? amount;
}
class AiParserService {
  static const String endpoint=String.fromEnvironment('AI_WORKER_URL');
  static Future<AiParseResult> parse(String text) async {
    if(endpoint.isEmpty) throw Exception('لم يتم إعداد رابط خدمة الذكاء الاصطناعي. يلزم نشر Cloudflare Worker وتمرير AI_WORKER_URL عند بناء التطبيق.');
    final response=await http.post(Uri.parse(endpoint),headers:{'Content-Type':'application/json'},body:jsonEncode({'text':text,'locale':'ar-YE'})).timeout(const Duration(seconds:35));
    if(response.statusCode!=200) throw Exception('الخدمة أعادت رمز ${response.statusCode}');
    final data=jsonDecode(response.body) as Map<String,dynamic>;
    final raw=data['amount']; final amount=raw is num?raw.toDouble():double.tryParse('$raw');
    final kind=(data['operation_type']??'sale').toString(); const allowed={'sale','purchase','receipt','payment'};
    return AiParseResult(operationType:allowed.contains(kind)?kind:'sale',party:(data['party']??'').toString(),currency:(data['currency']??'YER').toString(),amount:amount,summary:(data['summary']??'').toString());
  }
}