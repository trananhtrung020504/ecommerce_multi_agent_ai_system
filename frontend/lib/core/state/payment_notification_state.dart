import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentNotificationNotifier extends Notifier<int> {
	@override
	int build() => 0;

	void increment() => state = state + 1;

	void reset() => state = 0;
}

final paymentNotificationCountProvider =
		NotifierProvider<PaymentNotificationNotifier, int>(
			PaymentNotificationNotifier.new,
		);
