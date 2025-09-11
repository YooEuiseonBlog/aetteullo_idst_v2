import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SoService {
  Future<List<Map<String, dynamic>>> fetchSoList({
    DateTime? startSoDate,
    DateTime? endSoDate,
    String? stat,
  }) async {
    String? formattedStartSoDate;
    String? formattedEndSoDate;

    if (startSoDate != null) {
      formattedStartSoDate = DateFormat('yyyyMMdd').format(startSoDate);
    }
    if (endSoDate != null) {
      formattedEndSoDate = DateFormat('yyyyMMdd').format(endSoDate);
    }

    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/i/so',
        queryParameters: <String, dynamic>{
          'startSoDate': formattedStartSoDate,
          'endSoDate': formattedEndSoDate,
          'stat': stat,
          'type': stat != null && int.parse(stat) >= 80 ? 'overview' : null,
        },
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on Exception catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }

  // 수주 확정 api
  Future<bool> confirmSo({required List<int> soIdList}) async {
    try {
      final resp = await DioCookieClient.http.patch<Map<String, dynamic>>(
        '/i/so/confirm',
        data: <String, dynamic>{'soIdList': soIdList},
      );
      final rst = resp.data;
      final state = rst?['state'] as String;
      return state == 'success';
    } on DioException catch (e) {
      debugPrint('fixSo error: $e');
      rethrow;
    }
  }

  // 수주 거절 api
  Future<bool> rejectSo({required List<int> soIdList}) async {
    try {
      final resp = await DioCookieClient.http.patch<Map<String, dynamic>>(
        '/i/so/reject',
        data: <String, dynamic>{'soIdList': soIdList},
      );
      final rst = resp.data;
      final state = rst?['state'] as String;
      return state == 'success';
    } on DioException catch (e) {
      debugPrint('fixSo error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchConfirmItemList({
    String? startSoDate,
    String? endSoDate,
    String? startRqstDate,
    String? endRqstDate,
    String? ptnrNm,
    String? itemNm,
    String? type,
  }) async {
    final resp = await DioCookieClient.http.get<List<dynamic>>(
      '/i/so/confirmDtl',
      queryParameters: <String, dynamic>{
        'startSoDate': startSoDate,
        'endSoDate': endSoDate,
        'startRqstDate': startRqstDate,
        'endRqstDate': endRqstDate,
        'ptnrNm': ptnrNm,
        'itemNm': itemNm,
        'type': type,
      },
    );
    return (resp.data ?? []).cast<Map<String, dynamic>>();
  }

  // 출고 요청 등록 api
  Future<bool> rqstOutwh({
    required List<Map<String, dynamic>> confirmItems,
  }) async {
    try {
      final resp = await DioCookieClient.http.patch<Map<String, dynamic>>(
        '/i/so/rqstOutwh',
        data: confirmItems,
      );
      return (resp.data?['state'] as String?) == 'success';
    } on Exception catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }

  // /// 재고 목록 조회
  // /// GET /mobile/idst/stck?itemId={itemId}
  // Future<List<Map<String, dynamic>>> selectStckList({
  //   required int itemId,
  // }) async {
  //   try {
  //     final res = await DioCookieClient.http.get<List<dynamic>>(
  //       '/mobile/idst/so/stck',
  //       queryParameters: {'itemId': itemId},
  //     );
  //     // 최상위 List → List<Map<String, dynamic>> 로 캐스팅
  //     final rawList = (res.data ?? []).cast<Map<String, dynamic>>();
  //     return rawList;
  //   } on DioException catch (e) {
  //     debugPrint('getStckList error: $e');
  //     rethrow;
  //   }
  // }

  // /// 출고 요청 처리
  // Future<void> registerOutWh({
  //   required String soNo,
  //   required int soSeq,
  //   required int itemId,
  //   required List<Map<String, dynamic>> stocks,
  // }) async {
  //   final payload = <String, dynamic>{
  //     'soNo': soNo,
  //     'soSeq': soSeq,
  //     'itemId': itemId,
  //     'stocks': stocks,
  //   };

  //   try {
  //     await DioCookieClient.http.post<void>(
  //       '/mobile/idst/so/out',
  //       data: payload,
  //     );
  //   } on DioException catch (e) {
  //     debugPrint('registerOutWh error: $e');
  //     rethrow;
  //   }
  // }
}
