import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/providers/dummy_data_provider.dart';
import '../../../shared/widgets/call_tile_widget.dart';
import '../../../shared/widgets/premium_page_shell.dart';
import '../../../shared/widgets/premium_section_header.dart';
import '../../call/screens/active_call_screen.dart';
import '../../../shared/widgets/search_bar_widget.dart';

/// Calls tab showing call history
class CallsTab extends ConsumerStatefulWidget {
  const CallsTab({super.key});

  @override
  ConsumerState<CallsTab> createState() => _CallsTabState();
}

class _CallsTabState extends ConsumerState<CallsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calls = ref.watch(dummyCallsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final emptyStyle = TextStyle(
      fontSize: 16,
      color: colorScheme.onSurface.withOpacity(0.6),
    );

    final filteredCalls = _searchQuery.isEmpty
        ? calls
        : calls.where((call) =>
            call.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumPageShell(
        child: Column(
          children: [
            const SizedBox(height: AppConstants.paddingM),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
              child: PremiumSectionHeader(
                title: AppStrings.calls,
                subtitle: 'Recent activity & missed calls',
                icon: Icons.refresh,
              ),
            ),
            SearchBarWidget(
              hintText: AppStrings.searchCalls,
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              onClear: () {
                setState(() {
                  _searchQuery = '';
                });
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
                child: filteredCalls.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.noCalls,
                          style: emptyStyle,
                        ),
                      )
                    : Material(
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        elevation: 6,
                        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
                            itemCount: filteredCalls.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                            ),
                            itemBuilder: (context, index) {
                              final call = filteredCalls[index];
                              return CallTileWidget(
                                call: call,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => ActiveCallScreen(call: call),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
