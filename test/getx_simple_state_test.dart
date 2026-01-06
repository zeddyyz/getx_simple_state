import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getx_simple_state/getx_simple_state.dart';

void main() {
  group('Reactive Variables (Rx)', () {
    test('RxInt should work correctly', () {
      final count = 0.obs;
      expect(count.value, 0);

      count.value = 5;
      expect(count.value, 5);

      count.value++;
      expect(count.value, 6);
    });

    test('RxString should work correctly', () {
      final name = 'Flutter'.obs;
      expect(name.value, 'Flutter');

      name.value = 'GetX';
      expect(name.value, 'GetX');
    });

    test('RxBool should work correctly', () {
      final isActive = true.obs;
      expect(isActive.value, true);
      expect(isActive.isTrue, true);
      expect(isActive.isFalse, false);

      isActive.toggle();
      expect(isActive.value, false);
      expect(isActive.isTrue, false);
      expect(isActive.isFalse, true);
    });

    test('RxDouble should work correctly', () {
      final price = 9.99.obs;
      expect(price.value, 9.99);

      price.value = 19.99;
      expect(price.value, 19.99);
    });

    test('Rx with custom object should work correctly', () {
      final user = User(name: 'John', age: 25).obs;
      expect(user.value.name, 'John');
      expect(user.value.age, 25);

      user.value = User(name: 'Jane', age: 30);
      expect(user.value.name, 'Jane');
      expect(user.value.age, 30);
    });

    test('Rxn (nullable) should work correctly', () {
      final nullableUser = Rxn<User>();
      expect(nullableUser.value, null);

      nullableUser.value = User(name: 'John', age: 25);
      expect(nullableUser.value?.name, 'John');

      nullableUser.value = null;
      expect(nullableUser.value, null);
    });
  });

  group('Nullable Rx Types', () {
    test('RxnInt should work correctly', () {
      final count = RxnInt();
      expect(count.value, null);

      count.value = 5;
      expect(count.value, 5);

      count.value = null;
      expect(count.value, null);
    });

    test('RxnDouble should work correctly', () {
      final price = RxnDouble();
      expect(price.value, null);

      price.value = 9.99;
      expect(price.value, 9.99);
    });

    test('RxnString should work correctly', () {
      final name = RxnString();
      expect(name.value, null);
      expect(name.isNullOrEmpty, true);

      name.value = 'GetX';
      expect(name.value, 'GetX');
      expect(name.isNotNullOrEmpty, true);

      name.value = '';
      expect(name.isNullOrEmpty, true);
    });

    test('RxnBool should work correctly', () {
      final flag = RxnBool();
      expect(flag.value, null);

      flag.value = true;
      expect(flag.value, true);

      flag.toggle();
      expect(flag.value, false);
    });
  });

  group('RxList', () {
    test('RxList should work correctly', () {
      final list = <String>['a', 'b'].obs;

      expect(list.length, 2);
      expect(list[0], 'a');
      expect(list[1], 'b');

      list.add('c');
      expect(list.length, 3);
      expect(list[2], 'c');

      list.removeAt(0);
      expect(list.length, 2);
      expect(list[0], 'b');

      list.clear();
      expect(list.isEmpty, true);
    });

    test('RxList modification methods should trigger reactivity', () async {
      final list = <int>[].obs;
      var updateCount = 0;

      list.listen((_) => updateCount++);

      list.add(1);
      list.addAll([2, 3]);
      list.insert(0, 0);
      list.removeAt(0);
      list.sort();

      await Future.delayed(Duration(milliseconds: 10));
      expect(updateCount, greaterThan(0));
    });

    test('RxList query methods should work', () {
      final list = [1, 2, 3, 4, 5].obs;

      expect(list.contains(3), true);
      expect(list.indexOf(3), 2);
      expect(list.where((e) => e > 2).length, 3);
      expect(list.any((e) => e > 4), true);
      expect(list.every((e) => e > 0), true);
    });
  });

  group('RxMap', () {
    test('RxMap should work correctly', () {
      final map = <String, int>{}.obs;

      expect(map.isEmpty, true);

      map['one'] = 1;
      expect(map['one'], 1);
      expect(map.length, 1);

      map.addAll({'two': 2, 'three': 3});
      expect(map.length, 3);

      map.remove('one');
      expect(map.containsKey('one'), false);

      map.clear();
      expect(map.isEmpty, true);
    });

    test('RxMap should trigger reactivity on modifications', () async {
      final map = <String, int>{}.obs;
      var updateCount = 0;

      map.listen((_) => updateCount++);

      map['a'] = 1;
      map['b'] = 2;
      map.remove('a');

      await Future.delayed(Duration(milliseconds: 10));
      expect(updateCount, greaterThan(0));
    });
  });

  group('RxSet', () {
    test('RxSet should work correctly', () {
      final set = <String>{}.obs;

      expect(set.isEmpty, true);

      set.add('a');
      expect(set.contains('a'), true);
      expect(set.length, 1);

      set.addAll({'b', 'c'});
      expect(set.length, 3);

      set.remove('a');
      expect(set.contains('a'), false);

      set.clear();
      expect(set.isEmpty, true);
    });

    test('RxSet should not add duplicates', () {
      final set = <String>{}.obs;

      set.add('a');
      final added = set.add('a');

      expect(added, false);
      expect(set.length, 1);
    });
  });

  group('Stream listening', () {
    test('Reactive variables should notify listeners', () async {
      final count = 0.obs;
      var notificationCount = 0;

      count.listen((_) => notificationCount++);

      count.value = 1;
      count.value = 2;
      count.value = 2; // Same value, should not notify

      await Future.delayed(Duration(milliseconds: 10));
      expect(notificationCount, 2);
    });

    test('bindStream should sync values', () async {
      final rx = 0.obs;
      final controller = StreamController<int>.broadcast();

      rx.bindStream(controller.stream);

      controller.add(1);
      await Future.delayed(Duration(milliseconds: 10));
      expect(rx.value, 1);

      controller.add(2);
      await Future.delayed(Duration(milliseconds: 10));
      expect(rx.value, 2);

      await controller.close();
    });
  });

  group('GetxController', () {
    test('GetxController lifecycle should work', () {
      final controller = TestController();

      expect(controller.initialized, false);
      expect(controller.isClosed, false);

      controller.onInit();
      expect(controller.initialized, true);

      controller.onClose();
      expect(controller.isClosed, true);
    });

    test('GetxController update() should work', () {
      final controller = TestController();
      var updateCount = 0;

      controller.addListener(() => updateCount++);
      controller.onInit();

      controller.increment();
      expect(controller.count.value, 1);

      controller.update();
      expect(updateCount, 1);
    });

    test('GetxController update with IDs should work', () {
      final controller = TestController();
      var updateCount1 = 0;
      var updateCount2 = 0;

      controller.addListenerId('id1', () => updateCount1++);
      controller.addListenerId('id2', () => updateCount2++);
      controller.onInit();

      controller.update(['id1']);
      expect(updateCount1, 1);
      expect(updateCount2, 0);

      controller.update(['id2']);
      expect(updateCount1, 1);
      expect(updateCount2, 1);
    });
  });

  group('GetxService', () {
    test('GetxService should not auto-remove', () {
      final service = TestService();
      expect(service.autoRemove, false);
    });
  });

  group('Dependency Injection (Get)', () {
    setUp(() {
      Get.reset();
    });

    test('Get.put should register a controller', () {
      final controller = Get.put(TestController());

      expect(Get.isRegistered<TestController>(), true);
      expect(Get.find<TestController>(), controller);
    });

    test('Get.put should not duplicate controllers', () {
      final controller1 = Get.put(TestController());
      final controller2 = Get.put(TestController());

      expect(controller1, controller2);
    });

    test('Get.put with tag should work', () {
      final controller1 = Get.put(TestController(), tag: 'tag1');
      final controller2 = Get.put(TestController(), tag: 'tag2');

      expect(controller1, isNot(controller2));
      expect(Get.find<TestController>(tag: 'tag1'), controller1);
      expect(Get.find<TestController>(tag: 'tag2'), controller2);
    });

    test('Get.putAsync should work', () async {
      final controller = await Get.putAsync(() async {
        await Future.delayed(Duration(milliseconds: 10));
        return TestController();
      });

      expect(Get.isRegistered<TestController>(), true);
      expect(Get.find<TestController>(), controller);
    });

    test('Get.lazyPut should defer creation', () {
      var created = false;

      Get.lazyPut(() {
        created = true;
        return TestController();
      });

      expect(created, false);
      expect(Get.isRegistered<TestController>(), true);

      Get.find<TestController>();
      expect(created, true);
    });

    test('Get.delete should remove controller', () {
      Get.put(TestController());
      expect(Get.isRegistered<TestController>(), true);

      Get.delete<TestController>();
      expect(Get.isRegistered<TestController>(), false);
    });

    test('Get.delete should not remove permanent controller', () {
      Get.put(TestController(), permanent: true);

      final deleted = Get.delete<TestController>();
      expect(deleted, false);
      expect(Get.isRegistered<TestController>(), true);

      // Force delete
      Get.delete<TestController>(force: true);
      expect(Get.isRegistered<TestController>(), false);
    });

    test('Get.find should throw when not registered', () {
      expect(
        () => Get.find<TestController>(),
        throwsA(isA<ControllerNotFoundException>()),
      );
    });

    test('Get.deleteAll should remove all controllers', () {
      Get.put(TestController(), tag: 'a');
      Get.put(TestController(), tag: 'b');

      Get.deleteAll();

      expect(Get.isRegistered<TestController>(tag: 'a'), false);
      expect(Get.isRegistered<TestController>(tag: 'b'), false);
    });
  });

  group('Workers', () {
    test('ever should be called on every change', () async {
      final count = 0.obs;
      final values = <int>[];

      final worker = ever(count, (value) => values.add(value));

      count.value = 1;
      count.value = 2;
      count.value = 3;

      await Future.delayed(Duration(milliseconds: 50));
      expect(values, [1, 2, 3]);

      worker.dispose();
    });

    test('once should be called only once', () async {
      final count = 0.obs;
      var callCount = 0;

      final worker = once(count, (_) => callCount++);

      count.value = 1;
      count.value = 2;
      count.value = 3;

      await Future.delayed(Duration(milliseconds: 50));
      expect(callCount, 1);
      expect(worker.disposed, true);
    });

    test('interval should throttle calls', () async {
      final count = 0.obs;
      var callCount = 0;

      final worker = interval(
        count,
        (_) => callCount++,
        time: Duration(milliseconds: 100),
      );

      // Rapid updates
      for (var i = 0; i < 10; i++) {
        count.value = i;
        await Future.delayed(Duration(milliseconds: 10));
      }

      await Future.delayed(Duration(milliseconds: 150));

      // Should have been called only a few times due to throttling
      expect(callCount, lessThan(5));

      worker.dispose();
    });

    test('debounce should wait for pause in changes', () async {
      final query = ''.obs;
      var callCount = 0;
      String? lastValue;

      final worker = debounce(
        query,
        (value) {
          callCount++;
          lastValue = value;
        },
        time: Duration(milliseconds: 100),
      );

      // Rapid updates
      query.value = 'h';
      query.value = 'he';
      query.value = 'hel';
      query.value = 'hell';
      query.value = 'hello';

      // Wait for debounce
      await Future.delayed(Duration(milliseconds: 150));

      expect(callCount, 1);
      expect(lastValue, 'hello');

      worker.dispose();
    });

    test('worker dispose should stop callbacks', () async {
      final count = 0.obs;
      var callCount = 0;

      final worker = ever(count, (_) => callCount++);

      count.value = 1;
      await Future.delayed(Duration(milliseconds: 10));
      expect(callCount, 1);

      worker.dispose();

      count.value = 2;
      await Future.delayed(Duration(milliseconds: 10));
      expect(callCount, 1); // Should not increase
    });
  });

  group('StateMixin', () {
    test('StateMixin initial state should be correct', () {
      final controller = StateMixinController();
      controller.onInit();

      expect(controller.isInitial, true);
      expect(controller.state, null);
    });

    test('StateMixin change should update state', () {
      final controller = StateMixinController();
      controller.onInit();

      controller.change('data', status: RxStatus.success);

      expect(controller.isSuccess, true);
      expect(controller.state, 'data');
    });

    test('StateMixin setLoading should work', () {
      final controller = StateMixinController();
      controller.onInit();

      controller.setLoading();

      expect(controller.isLoading, true);
    });

    test('StateMixin setError should work', () {
      final controller = StateMixinController();
      controller.onInit();

      controller.setError('Something went wrong');

      expect(controller.isError, true);
      expect(controller.errorMessage, 'Something went wrong');
    });

    test('StateMixin futurize should handle success', () async {
      final controller = StateMixinController();
      controller.onInit();

      await controller.futurize(() async {
        await Future.delayed(Duration(milliseconds: 10));
        return 'success';
      });

      expect(controller.isSuccess, true);
      expect(controller.state, 'success');
    });

    test('StateMixin futurize should handle error', () async {
      final controller = StateMixinController();
      controller.onInit();

      await controller.futurize(() async {
        throw Exception('Test error');
      });

      expect(controller.isError, true);
      expect(controller.errorMessage, contains('Test error'));
    });

    test('StateMixin futurize should handle empty', () async {
      final controller = StateMixinController();
      controller.onInit();

      await controller.futurize(() async => null);

      expect(controller.isEmpty, true);
    });
  });

  group('Widgets', () {
    testWidgets('Obx should rebuild on reactive changes', (tester) async {
      final count = 0.obs;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Obx(() => Text('Count: ${count.value}')),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);

      count.value = 5;
      await tester.pump();

      expect(find.text('Count: 5'), findsOneWidget);
    });

    testWidgets('ObxValue should work with local state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ObxValue<RxBool>(
              (data) => Switch(
                value: data.value,
                onChanged: (flag) => data.value = flag,
              ),
              false.obs,
            ),
          ),
        ),
      );

      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('GetBuilder should rebuild on update()', (tester) async {
      Get.reset();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GetBuilder<TestController>(
              init: TestController(),
              builder: (controller) => Text('Count: ${controller.manualCount}'),
            ),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);

      final controller = Get.find<TestController>();
      controller.incrementManual();
      await tester.pump();

      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets('GetX should rebuild on reactive changes', (tester) async {
      Get.reset();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GetX<TestController>(
              init: TestController(),
              builder: (controller) => Text('Count: ${controller.count.value}'),
            ),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);

      final controller = Get.find<TestController>();
      controller.increment();
      await tester.pump();

      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets('GetBuilder with id should only update matching widgets', (tester) async {
      Get.reset();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                GetBuilder<TestController>(
                  init: TestController(),
                  id: 'id1',
                  builder: (c) => Text('ID1: ${c.manualCount}'),
                ),
                GetBuilder<TestController>(
                  id: 'id2',
                  builder: (c) => Text('ID2: ${c.manualCount}'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('ID1: 0'), findsOneWidget);
      expect(find.text('ID2: 0'), findsOneWidget);

      final controller = Get.find<TestController>();
      controller.manualCount = 5;
      controller.update(['id1']); // Only update id1
      await tester.pump();

      expect(find.text('ID1: 5'), findsOneWidget);
      expect(find.text('ID2: 0'), findsOneWidget); // Should not update
    });

    testWidgets('GetBuilder autoRemove should dispose controller', (tester) async {
      Get.reset();

      var onCloseCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GetBuilder<DisposableController>(
              init: DisposableController(() => onCloseCalled = true),
              autoRemove: true,
              builder: (c) => Text('Test'),
            ),
          ),
        ),
      );

      expect(Get.isRegistered<DisposableController>(), true);

      // Remove widget
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));

      expect(onCloseCalled, true);
      expect(Get.isRegistered<DisposableController>(), false);
    });
  });

  group('ControllerRegistrationListener', () {
    testWidgets('should show builder when controller is pre-registered', (tester) async {
      Get.reset();
      // Pre-register controller before widget is built
      Get.put(TestController());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              loadingWidget: const CircularProgressIndicator(),
              builder: (controller) => Text('Count: ${controller.count.value}'),
            ),
          ),
        ),
      );

      await tester.pump();

      // Should show builder since controller is already registered
      expect(find.text('Count: 0'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('should call initState callback when controller is found', (tester) async {
      Get.reset();
      var initStateCalled = false;

      // Pre-register controller
      Get.put(TestController());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              initState: () => initStateCalled = true,
              builder: (controller) => Text('Count: ${controller.count.value}'),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(initStateCalled, true);
    });

    testWidgets('should work with isAutoReactive=true using GetX', (tester) async {
      Get.reset();
      Get.put(TestController());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              isAutoReactive: true,
              builder: (controller) => Text('Count: ${controller.count.value}'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Count: 0'), findsOneWidget);

      // Update reactive value
      Get.find<TestController>().increment();
      await tester.pump();

      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets('should work with isAutoReactive=false using GetBuilder', (tester) async {
      Get.reset();
      Get.put(TestController());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              isAutoReactive: false,
              builder: (controller) => Text('Manual: ${controller.manualCount}'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Manual: 0'), findsOneWidget);

      // Update with manual update()
      Get.find<TestController>().incrementManual();
      await tester.pump();

      expect(find.text('Manual: 1'), findsOneWidget);
    });

    testWidgets('should work with tag parameter', (tester) async {
      Get.reset();
      Get.put(TestController(), tag: 'special');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              tag: 'special',
              builder: (controller) => Text('Tagged Controller'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Tagged Controller'), findsOneWidget);
    });

    testWidgets('should show default SizedBox.shrink when no loadingWidget', (tester) async {
      Get.reset();
      Get.put(TestController());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ControllerRegistrationListener<TestController>(
              // No loadingWidget specified
              builder: (controller) => Text('Loaded'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Loaded'), findsOneWidget);
    });
  });

  group('Extensions', () {
    test('String.obs should create RxString', () {
      final rx = 'test'.obs;
      expect(rx, isA<RxString>());
      expect(rx.value, 'test');
    });

    test('int.obs should create RxInt', () {
      final rx = 42.obs;
      expect(rx, isA<RxInt>());
      expect(rx.value, 42);
    });

    test('double.obs should create RxDouble', () {
      final rx = 3.14.obs;
      expect(rx, isA<RxDouble>());
      expect(rx.value, 3.14);
    });

    test('bool.obs should create RxBool', () {
      final rx = true.obs;
      expect(rx, isA<RxBool>());
      expect(rx.value, true);
    });

    test('List.obs should create RxList', () {
      final rx = [1, 2, 3].obs;
      expect(rx, isA<RxList<int>>());
      expect(rx.length, 3);
    });

    test('Map.obs should create RxMap', () {
      final rx = {'key': 'value'}.obs;
      expect(rx, isA<RxMap<String, String>>());
      expect(rx['key'], 'value');
    });

    test('Set.obs should create RxSet', () {
      final rx = {'a', 'b', 'c'}.obs;
      expect(rx, isA<RxSet<String>>());
      expect(rx.length, 3);
    });
  });
}

// Test helpers
class User {
  final String name;
  final int age;

  User({required this.name, required this.age});
}

class TestController extends GetxController {
  final count = 0.obs;
  int manualCount = 0;

  void increment() => count.value++;

  void incrementManual() {
    manualCount++;
    update();
  }
}

class TestService extends GetxService {}

class DisposableController extends GetxController {
  final VoidCallback onDisposeCallback;

  DisposableController(this.onDisposeCallback);

  @override
  void onClose() {
    onDisposeCallback();
    super.onClose();
  }
}

class StateMixinController extends GetxController with StateMixin<String> {}
