import 'package:aetteullo_idst/service/dio_service.dart';

class OutWhService {
  Future<List<Map<String, dynamic>>> fetchOutwhRqstList({
    String? startDate,
    String? endDate,
    String? ptnrNm,
    String? itemNm,
  }) async {
    final rst = await DioCookieClient.http.get<List<dynamic>>(
      '/i/outwh/rqst',
      queryParameters: <String, dynamic>{
        'startDate': startDate,
        'endDate': endDate,
        'ptnrNm': ptnrNm,
        'itemNm': itemNm,
      },
    );

    return (rst.data ?? []).cast<Map<String, dynamic>>();
  }
}
