import 'dart:math';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/shop/buyer/views/dialogs/review_product.dart';
import 'package:wayagram/features/shop/data/repo/shop_repository.dart';
import 'package:wayagram/features/shop/order/data/model/order_response_model.dart';

part 'confirm_order_delivery_vm.g.dart';

@riverpod
class OrderPin extends _$OrderPin {
  @override
  String build() => '';

  void updatePin(String pin) {
    state = pin;
  }

  void appendDigit(String digit) {
    if (state.length < 10) {
      state = state + digit;
    }
  }

  void removeLastDigit() {
    if (state.isNotEmpty) {
      state = state.substring(0, state.length - 1);
    }
  }

  void clear() {
    state = '';
  }
}

class States {
  final bool isLoading;

  States({this.isLoading = false});

  States copyWith({bool? isLoading}) {
    return States(isLoading: isLoading ?? this.isLoading);
  }
}

@riverpod
class ConfirmOrderDeliveryVm extends _$ConfirmOrderDeliveryVm {
  @override
  States build() => States();

  void handleKeyPress(String value) {
    ref.read(orderPinProvider.notifier).appendDigit(value);
  }

  void handleBackspace() {
    ref.read(orderPinProvider.notifier).removeLastDigit();
  }

  void handleLongPressBackspace() {
    ref.read(orderPinProvider.notifier).clear();
  }

  Future<void> submitPins({
    required BuildContext context,
    required Order order,
  }) async {
    final pin = ref.read(orderPinProvider);

    try {
      if (pin.length < 10) {
        WayaUtils.showNotice(
          context: context,
          title: 'Invalid Code Entered!',
          message:
              'The code you entered is incorrect. Please double-check and try again',
          onPress: () {
            WayaNav.goBack();
          },
          icon: Image.asset('assets/icons/d-code-invalid.svg'),
          buttonText: 'Try Again',
        );

        return;
      }
      state = state.copyWith(isLoading: true);
      final response = await ShopRepository.instance.addToken(
        deliveryToken: pin.toString(),
      );
      print("object ${response.responseCodeError}");

      if (response.success && context.mounted) {
        clearPins();
        state = state.copyWith(isLoading: false);
        await WayaUtils.showModalSheet(
          context,
          child: ReviewProduct(order: order),
        );
      }
    } catch (error) {
      print("sssss ${error.toString()}");
      debugPrint(error.toString());
      clearPins();
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearPins() {
    ref.read(orderPinProvider.notifier).clear();
  }
}
