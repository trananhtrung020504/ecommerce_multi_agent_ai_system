


import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/model/user/user_model.dart';

class UserState {
  final UserModel? user;

  UserState({required this.user});


  UserState copyWith({
    UserModel? user
}) {
    return UserState(user: user ?? this.user);
  }
}





/*
  - Với kiến trúc trước đó thì khi read ra sau đó if (user == null ) return SizedBox.shrink()
  thì cách này cực kì khó debug trong tương lai
  - Nên thay bằng cách 1. ở trên nếu có lỗi thì nó sẽ log lỗi ra ngay lập tức dễ dàng debug
 */
class UserNotifierState extends AsyncNotifier<UserState>{
  @override
  Future<UserState> build() async {

    final result = await ref.read(AuthControllerProvider).CheckAuthController();

    if(result is CheckAuthSuccess){
      return UserState(user: result.user);
    }

    await TokenStorage.clearTokens();
    return UserState(user: null);
  }

  void login (UserModel user) => state = AsyncData(UserState(user: user));

  void logout () async {
    await TokenStorage.clearTokens();
    state = AsyncData(UserState(user: null));
  }
}

final UserNotifierStateProvider = AsyncNotifierProvider<UserNotifierState,UserState>(UserNotifierState.new);