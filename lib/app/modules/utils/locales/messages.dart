import 'languages/ar.dart';
import 'languages/da.dart';
import 'languages/fi.dart';
import 'languages/fr.dart';
import 'languages/no.dart';
import 'languages/se.dart';
import 'languages/ge.dart';
import 'languages/is.dart';
import 'package:get/get.dart';


class Messages extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'AR': Arabic.language,
        'DK': Danish.language,
        'FI': Finnish.language,
        'FR': French.language,
        'GE': German.language,
        'IS': Icelandic.language,
        'NO': Norwegian.language,
        'SE': Swedish.language,
      };
}
