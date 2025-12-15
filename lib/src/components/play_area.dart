import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../brick_breaker.dart';

class PlayArea extends RectangleComponent
    with CollisionCallbacks, HasGameRef<BrickBreaker> {
  PlayArea() : super(paint: Paint()..color = Colors.transparent);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    size = gameRef.size;

    // ======================
    // TOP wall
    // ======================
    add(RectangleHitbox(position: Vector2(0, -10), size: Vector2(size.x, 10)));

    // ======================
    // LEFT wall
    // ======================
    add(RectangleHitbox(position: Vector2(-10, 0), size: Vector2(10, size.y)));

    // ======================
    // RIGHT wall
    // ======================
    add(
      RectangleHitbox(position: Vector2(size.x, 0), size: Vector2(10, size.y)),
    );
  }
}
