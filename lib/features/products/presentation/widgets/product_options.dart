import 'package:flutter/material.dart';

/// Ready-made size and color lists (owners can still add their own).
abstract final class ProductOptions {
  static const clothingSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    '3XL',
    'Free Size',
  ];

  static const shoeSizes = [
    '36',
    '37',
    '38',
    '39',
    '40',
    '41',
    '42',
    '43',
    '44',
    '45',
  ];

  static const allSizes = [...clothingSizes, ...shoeSizes];

  static const colorSwatches = <String, Color>{
    'أسود': Colors.black,
    'أبيض': Colors.white,
    'رمادي': Colors.grey,
    'كحلي': Color(0xFF1F2A44),
    'أزرق': Colors.blue,
    'سماوي': Colors.lightBlue,
    'أحمر': Colors.red,
    'نبيتي': Color(0xFF800020),
    'وردي': Colors.pink,
    'أخضر': Colors.green,
    'زيتي': Color(0xFF556B2F),
    'أصفر': Colors.amber,
    'برتقالي': Colors.orange,
    'بنفسجي': Colors.purple,
    'بيج': Color(0xFFD9C3A0),
    'كاكي': Color(0xFFC3B091),
    'بني': Colors.brown,
  };

  static List<String> get colorNames => colorSwatches.keys.toList();
}
