enum PaymentMethod {
  cash,
  online;

  static PaymentMethod fromString(String v) =>
      v == 'online' ? PaymentMethod.online : PaymentMethod.cash;

  String get label => switch (this) {
        PaymentMethod.cash   => 'الدفع عند الاستلام',
        PaymentMethod.online => 'الدفع أونلاين',
      };

  String get dbValue => name;
}
