import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/controller/debug_console.dart';
import 'package:wayagram/core/helpers/debug.dart';
import 'package:wayagram/features/auth/account_creation/vm/set_notification_vm.dart';
import 'package:wayagram/features/explore/search/model/user_detail.dart';
import 'package:wayagram/shared/features/user/repo/user_repository.dart';

class States {
  final List<UserDetails> usersDetails;

  States({this.usersDetails = const []});

  States copyWith({List<UserDetails>? usersDetails}) {
    return States(usersDetails: usersDetails ?? this.usersDetails);
  }

}

class UserProvider extends StateNotifier<States> {
  final UserRepository userRepository;

  UserProvider(this.userRepository) : super(States());

    Future<void> getAllUsers() async {
    try {
      final response = await userRepository.getAllUsers();

      if (response.success) {
        final data = response.data['data'];
        final docs = (data['docs'] as List)
            .map((doc) => UserDetails.fromJson(doc))
            .toList();
        state = state.copyWith(usersDetails: docs);
        //print("Total users fetched: ${docs.length}");
        for (var user in docs) {
          print("User: ${user.fullname}, Email: ${user.email}");
        }
      } else {
        print("Failed to fetch users: ${response.message}");
      }
    } catch (e) {
      print("Error fetching users: $e");
      WayaDebugConsoleController.instance.addException(
        WayaDebugHelpers.getMessage(e),
        e,
        WayaDebugEventModule.feed,
        WayaDebugHelpers.getStackTrace(e),
      );
    }
  }
}

final userNotifierProvider = StateNotifierProvider<UserProvider, States>((ref) {
  return UserProvider(UserRepository(ref));
});
