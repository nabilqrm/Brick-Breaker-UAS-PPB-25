import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../brick_breaker.dart';
import '../config.dart';
import 'ball.dart';
import 'bat.dart';

class Brick extends RectangleComponent
    with CollisionCallbacks, HasGameRef<BrickBreaker> {
  Brick({required super.position, required Color color})
    : super(
        size: Vector2(brickWidth, brickHeight),
        anchor: Anchor.center,
        paint: Paint()
          ..color = color
          ..style = PaintingStyle.fill,
        children: [RectangleHitbox()],
      );

  bool _destroyed = false;

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (_destroyed) return;
    if (other is! Ball) return;

    _destroyed = true;

    // ======================
    // FEEDBACK
    // ======================
    gameRef.shakeCamera(intensity: 5);
    gameRef.flashScreen();

    // ======================
    // REMOVE BRICK
    // ======================
    removeFromParent();
    gameRef.score.value++;

    // ======================
    // WIN CONDITION
    // ======================
    final remaining = gameRef.world.children.query<Brick>().length - 1;

    if (remaining <= 0) {
      gameRef.playState = PlayState.won;

      gameRef.shakeCamera(intensity: 14);
      gameRef.flashScreen();

      gameRef.world.removeAll(gameRef.world.children.query<Ball>());
      gameRef.world.removeAll(gameRef.world.children.query<Bat>());
    }
  }
}
