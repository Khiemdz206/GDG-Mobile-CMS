import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/features/explore/data/fake_members.dart';
import 'package:gdgocms/features/explore/ui/widgets/member_card.dart';

/// Issue: Màn Explore (Teammates) tìm thành viên CLB.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.members = fakeMembers});

  final List<Member> members;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Member> visibleMembers = filterMembers(widget.members, _query);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            }
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          'Explore',
          style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Chuông thông báo chưa làm ở giai đoạn này.
            },
            icon: const Icon(
              Icons.notifications,
              color: AppColors.grey,
              size: 26,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name, username, email...',
                hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: AppColors.grey),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.grey,
                          size: 20,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightGrey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: visibleMembers.isEmpty
                ? _EmptyState(
                    hasSourceMembers: widget.members.isNotEmpty,
                    query: _query.trim(),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: visibleMembers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return MemberCard(member: visibleMembers[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasSourceMembers, required this.query});

  final bool hasSourceMembers;
  final String query;

  @override
  Widget build(BuildContext context) {
    final bool isNoMatch = hasSourceMembers && query.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isNoMatch ? Icons.search_off_rounded : Icons.group_outlined,
              size: 48,
              color: AppColors.lightGrey,
            ),
            const SizedBox(height: 12),
            Text(
              isNoMatch ? 'No members found' : 'No members yet',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              isNoMatch
                  ? 'No teammates match "$query". Try a different name, username, or email.'
                  : 'Club members will appear here once available.',
              style: const TextStyle(color: AppColors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
