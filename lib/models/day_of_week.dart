enum Weekday {
  monday('Monday', 'Mon'),
  tuesday('Tuesday', 'Tue'),
  wednesday('Wednesday', 'Wed'),
  thursday('Thursday', 'Thu'),
  friday('Friday', 'Fri'),
  saturday('Saturday', 'Sat'),
  sunday('Sunday', 'Sun');

  const Weekday(this.label, this.shortLabel);

  final String label;
  final String shortLabel;

  static Weekday fromDateTime(DateTime date) {
    return Weekday.values[date.weekday - 1];
  }
}
