import 'package:mool_e_task/core/database/api_dbhelper.dart';
import 'package:mool_e_task/core/database/database_backend.dart';
import 'package:mool_e_task/core/database/local_dbhelper.dart';

export 'package:mool_e_task/core/database/api_dbhelper.dart';
export 'package:mool_e_task/core/database/database_backend.dart';
export 'package:mool_e_task/core/database/local_dbhelper.dart';

class DbHelper {
  static DatabaseBackend get external => ApiDbHelper.instance;
  static DatabaseBackend get local => LocalDbHelper.instance;

  // Kept for existing callers. Public/application data should use
  // DbHelper.external explicitly; private feature data uses DbHelper.local.
  static DatabaseBackend get instance => external;
}
