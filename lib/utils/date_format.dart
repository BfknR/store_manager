// Small date and time formatting helpers (English, no extra packages).

const List<String> monthNames = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

const List<String> weekdayNames = [
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
  "Sunday",
];

/// "Nov 11, 2026"
String formatLongDate(DateTime date) =>
    "${monthNames[date.month - 1].substring(0, 3)} ${date.day}, ${date.year}";

/// "9:00", "18:30"
String formatTime(DateTime time) =>
    "${time.hour}:${time.minute.toString().padLeft(2, "0")}";

/// "Nov 11"
String formatShortDate(DateTime date) =>
    "${monthNames[date.month - 1].substring(0, 3)} ${date.day}";
