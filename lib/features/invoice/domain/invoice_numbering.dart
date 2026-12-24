class InvoiceNumbering {
  static String format(int year, int sequence) =>
      'INV-$year-${sequence.toString().padLeft(3, '0')}';
}
