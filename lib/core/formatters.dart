import 'package:intl/intl.dart';

String digitalDuration(Duration duration, {bool roundUp = false}) {
  final milliseconds = duration.inMilliseconds;
  final seconds = roundUp ? (milliseconds + 999) ~/ 1000 : milliseconds ~/ 1000;
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(seconds ~/ 3600)}:${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
}

String dayLabel(DateTime day, String locale) =>
    DateFormat('d MMMM y, EEEE', locale).format(day);

String timeLabel(DateTime time, String locale) =>
    DateFormat('HH:mm', locale).format(time);
