/// The steps of the shop registration wizard, in order.
enum RegistrationStep {
  owner('Owner details'),
  shop('Shop details'),
  media('Photo & location'),
  review('Review')
  ;

  const RegistrationStep(this.title);

  final String title;

  /// 1-based, for "Step n of 4".
  int get number => index + 1;

  bool get isFirst => index == 0;

  bool get isLast => index == values.length - 1;

  RegistrationStep get next => isLast ? this : values[index + 1];

  RegistrationStep get previous => isFirst ? this : values[index - 1];
}
