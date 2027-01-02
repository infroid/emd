import 'package:emd_body3d/src/body_scene.dart';
import 'package:flutter_scene/scene.dart';
import 'package:flutter_test/flutter_test.dart';

// The engine itself needs a graphics chip, which a test has not. What hangs on what needs none.
void main() {
  test('a part that comes out a second time takes its true form out of the holder of the first time', () {
    final truth = Node(name: 'true'), first = Node(name: 'Heart'), second = Node(name: 'Heart');
    hang(truth, first);
    hang(truth, first);
    expect(first.children, [truth]);
    hang(truth, second);
    expect(first.children, isEmpty);
    expect(second.children, [truth]);
  });
}
