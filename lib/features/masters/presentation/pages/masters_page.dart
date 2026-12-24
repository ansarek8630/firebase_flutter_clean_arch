import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../widgets/customer_master_tab.dart';
import '../widgets/item_master_tab.dart';

class MastersPage extends StatelessWidget {
  const MastersPage({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: 'Item Master'),
                Tab(text: 'Customer Master'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [_Keep(ItemMasterTab()), _Keep(CustomerMasterTab())],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Keep extends StatefulWidget {
  const _Keep(this.child);
  final Widget child;

  @override
  State<_Keep> createState() => _KeepState();
}

class _KeepState extends State<_Keep> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
