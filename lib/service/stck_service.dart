import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class StckService {
  Future<List<Map<String, dynamic>>> fetchStckList({
    int? whCd,
    String? whNm,
    int? itemId,
    String? itemNm,
  }) async {
    try {
      final rst = await DioCookieClient.http.get<List<dynamic>>(
        '/i/stck',
        queryParameters: <String, dynamic>{
          'whCd': whCd,
          'whNm': whNm,
          'itemId': itemId,
          'itemNm': itemNm,
        },
      );

      return (rst.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }
}
