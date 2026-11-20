enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded;

  static PaymentStatus fromString(String v) => PaymentStatus.values
      .firstWhere((s) => s.name == v, orElse: () => PaymentStatus.pending);

  String get label => switch (this) {
        PaymentStatus.pending  => 'لم يُدفع',
        PaymentStatus.paid     => 'تم الدفع',
        PaymentStatus.failed   => 'فشل الدفع',
        PaymentStatus.refunded => 'مُسترجع',
      };

  bool get isPaid => this == PaymentStatus.paid;
}
