import 'package:sisters_trucking/core/screens/error_screen.dart';
import 'package:sisters_trucking/core/screens/loader.dart';
import 'package:sisters_trucking/features/friends/presentation/widgets/request_tile.dart';
import 'package:sisters_trucking/features/friends/providers/get_all_friend_requests_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RequestsList extends ConsumerStatefulWidget {
  const RequestsList({super.key});
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _RequestsListState();
}

class _RequestsListState extends ConsumerState<RequestsList> {
  @override
  Widget build(BuildContext context) {
    final requestList = ref.watch(getAllFriendRequestsProvider);

    return requestList.when(
      data: (requests) {
        debugPrint("number_of_request: " + requests.length.toString());
        return SliverList.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final userId = requests.elementAt(index);
            debugPrint("request_id: " + userId);
            return RequestTile(
              userId: userId,
            );
          },
        );
      },
      error: (error, stackTrace) {
        return SliverToBoxAdapter(
          child: ErrorScreen(error: error.toString()),
        );
      },
      loading: () {
        return const SliverToBoxAdapter(
          child: Loader(),
        );
      },
    );
  }
}
