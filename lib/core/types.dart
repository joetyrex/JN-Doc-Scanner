/// Type definitions used across the app
import 'package:flutter/material.dart';

// Generic Either type for functional programming
typedef Either<L, R> = _Either<L, R>;

class _Either<L, R> {
  final L? leftValue;
  final R? rightValue;
  final bool isRight;

  _Either.left(this.leftValue)
      : rightValue = null,
        isRight = false;

  _Either.right(this.rightValue)
      : leftValue = null,
        isRight = true;

  T fold<T>(T Function(L) leftFn, T Function(R) rightFn) {
    if (isRight && rightValue != null) {
      return rightFn(rightValue as R);
    } else if (leftValue != null) {
      return leftFn(leftValue as L);
    }
    throw StateError('Either has no value');
  }

  static _Either<L, R> createLeft<L, R>(L value) => _Either.left(value);
  static _Either<L, R> createRight<L, R>(R value) => _Either.right(value);
}

/// Callback types
typedef VoidCallback = void Function();
typedef StringCallback = void Function(String);
typedef IntCallback = void Function(int);
typedef BoolCallback = void Function(bool);

/// Document type enum
enum DocumentType {
  pdf,
  image,
}

/// Filter type enum
enum FilterType {
  original,
  autoEnhance,
  blackAndWhite,
  grayscale,
  magicColor,
}

/// PDF Quality enum
enum PdfQuality {
  low,
  medium,
  high,
}

/// Document status
enum DocumentStatus {
  scanning,
  processing,
  completed,
  error,
}
