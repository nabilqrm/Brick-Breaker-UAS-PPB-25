import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../brick_breaker.dart';
import 'bat.dart';
import 'brick.dart';
import 'play_area.dart';

class Ball extends CircleComponent
    with CollisionCallbacks, HasGameRef<BrickBreaker> {
  Ball({
    required this.velocity,
    required super.position,
    required double radius,
    required this.difficultyModifier,
  }) : super(
         radius: radius,
         anchor: Anchor.center,
         paint: Paint()
           ..color = const Color(0xff1e6091)
           ..style = PaintingStyle.fill,
         children: [CircleHitbox()],
       );

  final Vector2 velocity;
  final double difficultyModifier;

  bool _isDead = false;

  @override
  void update(double dt) {
    super.update(dt);

    position += velocity * dt;

    // ======================
    // FALL BELOW SCREEN → GAME OVER
    // ======================
    if (!_isDead && position.y - radius > gameRef.height) {
      _isDead = true;

      gameRef.shakeCamera(intensity: 12);
      gameRef.flashScreen();

      add(
        RemoveEffect(
          delay: 0.3,
          onComplete: () {
            gameRef.playState = PlayState.gameOver;
          },
        ),
      );
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (_isDead) return;

    // ======================
    // WALLS
    // ======================
    if (other is PlayArea) {
      final point = intersectionPoints.first;

      if (point.y <= 0) {
        velocity.y = -velocity.y;
        gameRef.shakeCamera(intensity: 4);
      } else if (point.x <= 0 || point.x >= gameRef.width) {
        velocity.x = -velocity.x;
        gameRef.shakeCamera(intensity: 4);
      }
    }
    // ======================
    // BAT
    // ======================
    else if (other is Bat) {
      velocity.y = -velocity.y;
      velocity.x +=
          (position.x - other.position.x) / other.size.x * gameRef.width * 0.3;

      gameRef.shakeCamera(intensity: 6);
    }
    // ======================
    // BRICK
    // ======================
    else if (other is Brick) {
      if (position.y < other.position.y - other.size.y / 2 ||
          position.y > other.position.y + other.size.y / 2) {
        velocity.y = -velocity.y;
      } else {
        velocity.x = -velocity.x;
      }

      velocity.setFrom(velocity * difficultyModifier);

      gameRef.shakeCamera(intensity: 5);
      gameRef.flashScreen();
    }
  }
}
