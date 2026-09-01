import 'package:intl/intl.dart';

const String googleMapApiKey = "YOUR_GOOGLE_API_KEY";

const String emailPattern =
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';

const String phonePattern = r'(^[0-9]{10}$)';

const String passwordPattern = r"^(?=.*[a-zA-Z])(?=.*[0-9]).{6,}$";

String dateFortter1(DateTime value) => DateFormat('yyyy-MM-dd').format(value);

String dateFortter2(DateTime value) => DateFormat('dd MMM, yyyy').format(value);

String dateFortter3(DateTime value) => DateFormat('d MMM').format(value);

String timeFormatter(DateTime value) => DateFormat('h:mm a').format(value);

/// "Just now" / "5m ago" / "3h ago" / "2d ago", falling back to a real date
/// once it's old enough that a relative label stops being useful.
String timeAgo(DateTime value) {
  final Duration diff = DateTime.now().difference(value);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return dateFortter3(value);
}

const String noImg =
    "https://upload.wikimedia.org/wikipedia/commons/thumb/a/ac/No_image_available.svg/600px-No_image_available.svg.png";

String countryFlagApi(String countryCode) =>
    "https://img.geonames.org/flags/x/${(countryCode.toLowerCase())}.gif";

const String apiKey = 'YOUR_APPSYNC_API_KEY';

final Uri graph_ql_api = Uri.parse(
    'https://YOUR_APPSYNC_ID.appsync-api.us-east-2.amazonaws.com/graphql');

extension StringCasingExtension on String {
  String toCapitalized() => length > 0 ?'${this[0].toUpperCase()}${substring(1).toLowerCase()}':'';
  String toTitleCase() => replaceAll(RegExp(' +'), ' ').split(' ').map((str) => str.toCapitalized()).join(' ');
}
