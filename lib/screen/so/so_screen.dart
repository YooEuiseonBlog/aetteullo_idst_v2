import 'package:aetteullo_idst/function/color_utils.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/service/so_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/so_card.dart';
import 'package:aetteullo_idst/widget/filterbar/date_filter_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SoScreen extends StatefulWidget {
  const SoScreen({super.key});

  @override
  State<SoScreen> createState() => _SoScreenState();
}

class _SoScreenState extends State<SoScreen> {
  List<Map<String, dynamic>> _soList = [];
  String? _selectStat;
  final SoService _soService = SoService();

  DateTime? _selectedDate;
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectStat = context
        .read<AppStateProvider>()
        .state
        .comCodes['so_stat']
        ?.first
        .key;

    _loadSoList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSoList() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    final soStats = context.read<AppStateProvider>().state.comCodes['so_stat'];
    if (soStats == null || soStats.isEmpty) return;

    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      final rst = await _soService.fetchSoList(
        startSoDate: _selectedDate,
        endSoDate: _selectedDate,
        stat: _selectStat,
      );

      _soList = rst
          .map(
            (r) => {
              ...r,
              'statNm': soStats.where((s) => s.key == r['stat']).first.name,
            },
          )
          .toList();

      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('수주 데이터를 가져오는 중에 에러가 발생했습니다.')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fixSo({required Map<String, dynamic> so}) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });

    try {
      final rst = await _soService.confirmSo(soIdList: [so['soId'] as int]);
      if (!rst) throw Exception('수주 확정 실패!!!');
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['so_stat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '20').first;
          setState(() {
            so['stat'] = stat.key;
            so['statNm'] = stat.name;
            _soList.removeWhere((s) => s['soId'] == so['soId']);
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
      }
    } on Exception catch (e) {
      debugPrint('_fixSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _rejectSo({required Map<String, dynamic> so}) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });

    try {
      final rst = await _soService.rejectSo(soIdList: [so['soId'] as int]);
      if (!rst) throw throw Exception('수주 거절 실패!!!');
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['so_stat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '99').first;
          setState(() {
            so['stat'] = stat.key;
            so['statNm'] = stat.name;
            _soList.removeWhere((s) => s['soId'] == so['soId']);
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
      }
    } on Exception catch (e) {
      debugPrint('_rejectSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final soStatList = context
        .read<AppStateProvider>()
        .state
        .comCodes['so_stat'];

    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '수주관리',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showBasket: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 상단 단일 날짜 필터 바 ───────────────────
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DateFilterBar(
                    initialDate: _selectedDate,
                    onDateChanged: (date) {
                      _selectedDate = date;
                      _loadSoList();
                    },
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    dropdownColor: Colors.white,
                    value: _selectStat,
                    items: soStatList
                        ?.map(
                          (s) => DropdownMenuItem<String>(
                            value: s.key,
                            child: Text(s.name),
                          ),
                        )
                        .toList(),
                    onChanged: (stat) {
                      setState(() => _selectStat = stat);
                      _loadSoList();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (_soList.isEmpty) {
                    return NoData();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    itemCount: _soList.length,
                    itemBuilder: (context, index) {
                      final so = _soList[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoCard(
                          ptnrNm: so['ptnrNm'] ?? '',
                          stat: so['stat'] ?? '',
                          amount: so['totAmnt'],
                          statNm: so['statNm'] ?? '',
                          soNo: so['soNo'] ?? '',
                          soDate: so['soDate'] ?? '',
                          rqstDate: so['rqstDate'] ?? '',
                          // amount: soAmnt,
                          statColor: getSoStatColor(so['stat']),
                          // onTap: () async {
                          //   final updated = await Navigator.push<bool>(
                          //     context,
                          //     MaterialPageRoute(
                          //       builder: (_) => SoDtlScreen(soMap: so),
                          //     ),
                          //   );
                          //   if (updated != null && updated) {
                          //     debugPrint('updated!!!');
                          //     await _loadSoList();
                          //   }
                          // },
                          onPressFix: () => _fixSo(so: so),
                          onPressReject: () => _rejectSo(so: so),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
