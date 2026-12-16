/// One import for the code editor package and the highlighting rules the
/// JS Compiler uses.
library;

export 'package:re_editor/re_editor.dart';
export 'package:re_highlight/languages/css.dart' show langCss;
export 'package:re_highlight/languages/javascript.dart' show langJavascript;
export 'package:re_highlight/languages/json.dart' show langJson;
export 'package:re_highlight/languages/xml.dart' show langXml;
export 'package:re_highlight/styles/atom-one-light.dart' show atomOneLightTheme;
export 'package:re_highlight/styles/monokai-sublime.dart'
    show monokaiSublimeTheme;
