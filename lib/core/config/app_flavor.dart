/// Which app this binary is: one codebase, two entry points (ADR-0001).
enum AppFlavor {
  admin('Vegham Admin'),
  shop('Vegham Shop')
  ;

  const AppFlavor(this.appName);

  final String appName;
}
