enum DiscountType {
  percent,
  fixed;

  static DiscountType fromString(String value) =>
      value == 'fixed' ? DiscountType.fixed : DiscountType.percent;
}
