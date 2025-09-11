import 'package:aetteullo_idst/screen/regOutwh/modal/reg_out_wh_modal.dart';
import 'package:aetteullo_idst/screen/regOutwh/reg_out_wh_success_screen.dart';
import 'package:aetteullo_idst/service/stck_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class RegOutWhScreen2 extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const RegOutWhScreen2({super.key, required this.items});

  @override
  State<RegOutWhScreen2> createState() => _RegOutWhScreen2State();
}

class _RegOutWhScreen2State extends State<RegOutWhScreen2> {
  late List<Map<String, dynamic>> _items;
  final StckService _stckService = StckService();

  bool _isLoading = false;

  /// 하나라도 outStat == '1' 인 항목이 있으면 true
  bool get _hasCompleted => _items.any((i) => (i['outStat'] as String?) == '1');

  bool get _allCompleted =>
      _items.every((i) => (i['outStat'] as String) == '1');

  List<Map<String, dynamic>> get _completedItems =>
      _items.where((i) => i['outStat'] == '1').toList();

  /// itemId를 키로 하고 해당 아이템의 재고 리스트를 값으로 하는 Map
  late Map<int, List<Map<String, dynamic>>> _stckListByItem;

  @override
  void initState() {
    super.initState();
    _items = widget.items
        .map(
          (i) => <String, dynamic>{
            ...i,
            'outWhDetails': <Map<String, dynamic>>[], // 출고 상세 정보 저장
            'outStat': '0',
            'outStatNm': '선택',
          },
        )
        .toList();
    _stckListByItem = {};
    _loadStckList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadStckList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      // 방법 3: MapEntry 패턴 사용 (가장 깔끔)
      final entryFutures = _items.map((item) async {
        final itemId = item['itemId'] as int;
        final stckList = await _stckService.fetchStckList(itemId: itemId);
        return MapEntry(itemId, stckList);
      });

      final entries = await Future.wait(entryFutures);

      setState(() {
        _stckListByItem = Map.fromEntries(entries);
      });
    } catch (e) {
      debugPrint('_loadStckList error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('재고 데이터를 가져오는 중에 오류가 발생했습니다.')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showBottomModalSheet({required Map<String, dynamic> item}) async {
    final itemId = item['itemId'] as int;
    final itemStckList = _stckListByItem[itemId] ?? [];

    final outWhDetails = await showModalBottomSheet<List<Map<String, dynamic>>>(
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      context: context,
      builder: (cxt) {
        final screenHeight = MediaQuery.of(cxt).size.height;
        return SizedBox(
          height: screenHeight * 0.8,
          child: RegOutWhModal(item: item, stckList: itemStckList),
        );
      },
    );

    // 모달에서 데이터가 반환되면 아이템 상태 업데이트
    if (outWhDetails != null && outWhDetails.isNotEmpty) {
      setState(() {
        item['outWhDetails'] = outWhDetails;
        item['outStat'] = '1';
        item['outStatNm'] = '완료';
      });
    }
  }

  void _submitOutWhList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      // Submit 데이터 구조 생성
      final submitList = _buildSubmitData();

      // TODO: API 호출
      // await _outWhService.submitOutWhList(submitList);

      // 임시: 성공 화면으로 이동
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OutWhSuccessScreen()),
      );
    } on Exception catch (e) {
      debugPrint('_submitOutWhList error: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('출고 등록 중에 에러가 발생하였습니다.')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Submit용 데이터 구조 생성
  List<Map<String, dynamic>> _buildSubmitData() {
    final Map<String, List<Map<String, dynamic>>> groupedByWhAndDate = {};

    for (final item in _completedItems) {
      final outWhDetails = item['outWhDetails'] as List<Map<String, dynamic>>;

      for (final detail in outWhDetails) {
        final whId = detail['whId'] as int;
        final outDate = item['soDate'] as String; // 또는 현재 날짜
        final ptnrCd = item['ptnrCd'] as String;

        // 그룹 키 생성 (whId + outDate + ptnrCd)
        final groupKey = '${whId}_${outDate}_$ptnrCd';

        if (!groupedByWhAndDate.containsKey(groupKey)) {
          groupedByWhAndDate[groupKey] = [];
        }

        // row 데이터 생성 (기존 fetchStckList 구조 + 출고 정보)
        final itemStckList = _stckListByItem[item['itemId']] ?? [];
        final stckInfo = itemStckList.firstWhere(
          (s) => s['whId'] == whId,
          orElse: () => {},
        );

        final rowData = {
          'whId': whId,
          'whNm': stckInfo['whNm'] ?? '',
          'outQty': detail['qty'],
          'outPrice': item['price'] ?? 0,
          'outAmnt': (detail['qty'] as num) * (item['price'] ?? 0),
          'outDate': outDate,
          'prodDate': stckInfo['prodDate'] ?? '',
          'expDate': stckInfo['expDate'] ?? '',
          'inPrice': stckInfo['inPrice'] ?? 0,
          // 추가 필요한 필드들...
          'itemId': item['itemId'],
          'itemNm': item['itemNm'],
          'stckNo': detail['stckNo'],
        };

        groupedByWhAndDate[groupKey]!.add(rowData);
      }
    }

    // Parent 구조로 변환
    return groupedByWhAndDate.entries.map((entry) {
      final keyParts = entry.key.split('_');
      final whId = int.parse(keyParts[0]);
      final outDate = keyParts[1];
      final ptnrCd = keyParts[2];

      return {
        'whId': whId,
        'outDate': outDate,
        'ptnrCd': ptnrCd,
        'outDiv': '0',
        'dtlList': entry.value,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '출고등록'),
      body: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return _buildListTile(item);
              },
            ),
          ),
        ],
      ),
      bottomSheet: _hasCompleted
          ? BottomSheet(
              onClosing: () {},
              elevation: 8,
              backgroundColor: Colors.white,
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '완료된 출고: ${_completedItems.length}건',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        width: 120,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: _allCompleted ? _submitOutWhList : null,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text('저장'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : null,
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  ListTile _buildListTile(Map<String, dynamic> item) {
    final itemId = item['itemId'] as int;
    final hasStckData =
        _stckListByItem.containsKey(itemId) &&
        _stckListByItem[itemId]!.isNotEmpty;

    return ListTile(
      titleAlignment: ListTileTitleAlignment.center,
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
      leading: CustomCachedNetworkImage(
        imageUrl: item['img1'] ?? '',
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
      title: Text(
        '${item['itemNm']} '
        '(${(item['qty'] as double?)?.toInt()})',
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '상태: ',
                style: TextStyle(
                  color: item['outStat'] == '1' ? Colors.blue : null,
                  fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
                ),
              ),
              Text(
                '${item['outStatNm']}',
                style: TextStyle(
                  color: item['outStat'] == '1' ? Colors.blue : null,
                  fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
                ),
              ),
            ],
          ),
          // 출고 상세 정보 표시
          if (item['outStat'] == '1') ...[
            const SizedBox(height: 4),
            _buildOutWhSummary(
              item['outWhDetails'] as List<Map<String, dynamic>>,
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 완료 상태일 때 초기화 아이콘
          if (item['outStat'] == '1') ...[
            IconButton(
              icon: Icon(
                Icons.refresh,
                color: Colors.orange.shade600,
                size: 20,
              ),
              tooltip: '출고 설정 초기화',
              onPressed: () => _resetItemStatus(item),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
            const SizedBox(width: 4),
          ],

          // 출고 버튼
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: item['outStat'] == '0' && hasStckData
                  ? Colors.green
                  : Colors.grey,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: item['outStat'] == '0' && hasStckData
                ? () => _showBottomModalSheet(item: item)
                : null,
            child: Text(
              item['outStat'] == '0' ? (hasStckData ? '출고 설정' : '재고 없음') : '완료',
            ),
          ),
        ],
      ),
    );
  }

  /// 출고 상세 요약 표시
  Widget _buildOutWhSummary(List<Map<String, dynamic>> outWhDetails) {
    if (outWhDetails.isEmpty) return const SizedBox();

    final totalQty = outWhDetails.fold<int>(
      0,
      (sum, detail) => sum + (detail['qty'] as int),
    );

    final whNames = outWhDetails
        .map((detail) {
          final whId = detail['whId'] as int;
          final itemStckList = _stckListByItem.values.expand((list) => list);
          final whInfo = itemStckList.firstWhere(
            (s) => s['whId'] == whId,
            orElse: () => {'whNm': '알 수 없음'},
          );
          return whInfo['whNm'] as String;
        })
        .toSet()
        .join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$whNames에서 총 $totalQty개 출고',
        style: TextStyle(
          fontSize: 11,
          color: Colors.green.shade700,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// 아이템 상태 초기화
  void _resetItemStatus(Map<String, dynamic> item) {
    setState(() {
      item['outWhDetails'] = <Map<String, dynamic>>[];
      item['outStat'] = '0';
      item['outStatNm'] = '선택';
    });
  }
}
