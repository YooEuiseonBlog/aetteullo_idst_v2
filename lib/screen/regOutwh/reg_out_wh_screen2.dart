import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class RegOutWhScreen2 extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const RegOutWhScreen2({super.key, required this.items});

  @override
  State<RegOutWhScreen2> createState() => _RegOutWhScreen2State();
}

class _RegOutWhScreen2State extends State<RegOutWhScreen2> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(title: '출고등록'),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(children: [Text('test')]),
      ),
      bottomNavigationBar: MobileBottomNavigationBar(),
    );
  }
}
