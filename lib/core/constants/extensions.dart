import 'package:jiffy/jiffy.dart';

extension FormatDate on DateTime {
  String yMMMEd() => Jiffy.parseFromDateTime(this).yMMMEd;
}

extension FormatDate3 on DateTime {
  String ddMMYY() => Jiffy.parseFromDateTime(this).yMMMd;
}

extension FormatDate2 on DateTime {
  String jm() => Jiffy.parseFromDateTime(this).jm;
}

extension FromNow on DateTime {
  String fromNow() => Jiffy.parseFromDateTime(this).fromNow();
}
