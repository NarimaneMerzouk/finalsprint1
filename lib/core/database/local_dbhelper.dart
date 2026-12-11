import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:mool_e_task/core/database/database_backend.dart';

class LocalDbHelper extends DatabaseBackend {
  static final LocalDbHelper instance = LocalDbHelper._();
  static final StreamController<void> _notificationChanges =
      StreamController<void>.broadcast();

  static Stream<void> get notificationChanges => _notificationChanges.stream;

  static void _notifyNotificationsChanged() => _notificationChanges.add(null);

  LocalDbHelper._({String? databasePath}) : _testDatabasePath = databasePath;

  @visibleForTesting
  factory LocalDbHelper.forTesting(String databasePath) =>
      LocalDbHelper._(databasePath: databasePath);

  static const _databaseName = 'mool_e_task.db';
  static const _databaseVersion = 7;
  static const _userIdKey = 'mool_task_local_user_id';

  final String? _testDatabasePath;
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final path =
        _testDatabasePath ?? p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _seedReferenceData(db);
        if (oldVersion < 3) {
          await db.execute('DROP TABLE IF EXISTS codes_verification_courriel');
        }
        if (oldVersion < 4) {
          // Vrai titre et vrai message des notifications push.
          final notificationColumns = await db.rawQuery(
            'PRAGMA table_info(notifications)',
          );
          final columnNames = notificationColumns
              .map((column) => column['name'] as String)
              .toSet();
          if (!columnNames.contains('titre')) {
            await db.execute('ALTER TABLE notifications ADD COLUMN titre TEXT');
          }
          if (!columnNames.contains('corps')) {
            await db.execute('ALTER TABLE notifications ADD COLUMN corps TEXT');
          }
        }
        if (oldVersion < 5) {
          final notificationColumns = await db.rawQuery(
            'PRAGMA table_info(notifications)',
          );
          final columnNames = notificationColumns
              .map((column) => column['name'] as String)
              .toSet();
          if (!columnNames.contains('sourceid')) {
            await db.execute(
              'ALTER TABLE notifications ADD COLUMN sourceid TEXT',
            );
          }
          await db.execute(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_notifications_source '
            'ON notifications(sourceid) WHERE sourceid IS NOT NULL',
          );
        }
        if (oldVersion < 6) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS demandes_service_cache (
              utilisateurid TEXT NOT NULL,
              demandeid TEXT NOT NULL,
              ordre INTEGER NOT NULL,
              payload TEXT NOT NULL,
              PRIMARY KEY (utilisateurid, demandeid)
            )
          ''');
        }
        if (oldVersion < 7) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS demandes_service_pending_status (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              utilisateurid TEXT NOT NULL,
              demandeid TEXT NOT NULL,
              statut TEXT NOT NULL,
              creele TEXT NOT NULL
            )
          ''');
        }
      },
    );
    return _database!;
  }

  Future<void> _createSchema(Database db, int version) async {
    final statements = <String>[
      '''CREATE TABLE annonceurs (
        id TEXT PRIMARY KEY NOT NULL, nommarque TEXT NOT NULL,
        courrielcontact TEXT NOT NULL, fraisannuels REAL NOT NULL,
        debutcontrat TEXT NOT NULL, fincontrat TEXT NOT NULL
      )''',
      '''CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT, nomfr TEXT NOT NULL,
        estactive INTEGER NOT NULL DEFAULT 1 CHECK (estactive IN (0, 1))
      )''',
      '''CREATE TABLE wilayas (
        id INTEGER PRIMARY KEY NOT NULL, code INTEGER NOT NULL UNIQUE,
        nomfr TEXT NOT NULL
      )''',
      '''CREATE TABLE communes (
        id INTEGER PRIMARY KEY AUTOINCREMENT, nomfr TEXT NOT NULL,
        wilayaid INTEGER NOT NULL REFERENCES wilayas(id)
      )''',
      '''CREATE TABLE placements_publicitaires (
        id TEXT PRIMARY KEY NOT NULL, annonceurid TEXT NOT NULL
          REFERENCES annonceurs(id) ON DELETE CASCADE,
        format TEXT NOT NULL CHECK (format IN ('banniere', 'carte_sponsorisee')),
        emplacement TEXT NOT NULL
          CHECK (emplacement IN ('accueil', 'resultats_recherche', 'explorer')),
        urlimage TEXT NOT NULL, urlcible TEXT NOT NULL,
        commencele TEXT NOT NULL, seterminele TEXT NOT NULL
      )''',
      '''CREATE TABLE utilisateurs (
        id TEXT PRIMARY KEY NOT NULL, communeid INTEGER REFERENCES communes(id),
        wilayaid INTEGER NOT NULL REFERENCES wilayas(id), courriel TEXT NOT NULL UNIQUE,
        empreintemotdepasse TEXT NOT NULL,
        prenom TEXT NOT NULL, biographie TEXT, numerotelephone TEXT NOT NULL,
        langue TEXT NOT NULL DEFAULT 'fr' CHECK (langue = 'fr'),
        estprestatairefondateur INTEGER NOT NULL DEFAULT 0, creele TEXT NOT NULL,
        nom TEXT NOT NULL
      )''',
      '''CREATE TABLE jetons_appareil (
        id TEXT PRIMARY KEY NOT NULL, jetonfcm TEXT NOT NULL, creele TEXT NOT NULL,
        utilisateurid TEXT NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE
      )''',
      '''CREATE TABLE messages_contact (
        id TEXT PRIMARY KEY NOT NULL, utilisateurid TEXT NOT NULL
          REFERENCES utilisateurs(id) ON DELETE CASCADE,
        type TEXT NOT NULL CHECK (type IN ('question', 'probleme', 'suggestion')),
        contenu TEXT NOT NULL, creele TEXT NOT NULL
      )''',
      '''CREATE TABLE photos_portfolio (
        id TEXT PRIMARY KEY NOT NULL, urlstockage TEXT NOT NULL, creele TEXT NOT NULL,
        utilisateurid TEXT NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE
      )''',
      '''CREATE TABLE services (
        id TEXT PRIMARY KEY NOT NULL, categorieid INTEGER NOT NULL
          REFERENCES categories(id),
        titre TEXT NOT NULL, description TEXT NOT NULL,
        type TEXT NOT NULL DEFAULT 'service' CHECK (type IN ('service', 'demande')),
        prixmin REAL NOT NULL, prixmax REAL, creele TEXT NOT NULL, misajourle TEXT NOT NULL,
        prixfinal REAL, communeid INTEGER REFERENCES communes(id),
        wilayaid INTEGER NOT NULL REFERENCES wilayas(id),
        utilisateurid TEXT NOT NULL REFERENCES utilisateurs(id),
        CHECK (prixmax IS NULL OR prixmax >= prixmin)
      )''',
      '''CREATE TABLE demandes_service (
        id TEXT PRIMARY KEY NOT NULL, serviceid TEXT NOT NULL REFERENCES services(id),
        message TEXT NOT NULL, datesouhaitee TEXT,
        statut TEXT NOT NULL DEFAULT 'en_attente'
          CHECK (statut IN ('en_attente', 'acceptee', 'refusee', 'terminee')),
        creele TEXT NOT NULL, repondule TEXT,
        demandeurid TEXT NOT NULL REFERENCES utilisateurs(id),
        prestataireid TEXT NOT NULL REFERENCES utilisateurs(id)
      )''',
      '''CREATE TABLE demandes_service_cache (
        utilisateurid TEXT NOT NULL, demandeid TEXT NOT NULL,
        ordre INTEGER NOT NULL, payload TEXT NOT NULL,
        PRIMARY KEY (utilisateurid, demandeid)
      )''',
      '''CREATE TABLE demandes_service_pending_status (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateurid TEXT NOT NULL, demandeid TEXT NOT NULL,
        statut TEXT NOT NULL, creele TEXT NOT NULL
      )''',
      '''CREATE TABLE missions (
        id TEXT PRIMARY KEY NOT NULL, demandeid TEXT NOT NULL UNIQUE
          REFERENCES demandes_service(id),
        statut TEXT NOT NULL DEFAULT 'en_cours'
          CHECK (statut IN ('en_cours', 'en_attente_de_confirmation', 'confirmee')),
        prixfinal REAL, creele TEXT NOT NULL, findeclareele TEXT, finconfirmeele TEXT
      )''',
      '''CREATE TABLE notifications (
        id TEXT PRIMARY KEY NOT NULL, utilisateurid TEXT NOT NULL
          REFERENCES utilisateurs(id) ON DELETE CASCADE,
        serviceid TEXT REFERENCES services(id) ON DELETE SET NULL,
        type TEXT NOT NULL CHECK (type IN
          ('nouvelle_demande', 'message', 'confirmation', 'rappel', 'termine')),
        titre TEXT, corps TEXT, sourceid TEXT,
        envoyele TEXT NOT NULL, lule TEXT
      )''',
      '''CREATE TABLE photos_service (
        id TEXT PRIMARY KEY NOT NULL, urlstockage TEXT NOT NULL,
        position INTEGER NOT NULL CHECK (position BETWEEN 1 AND 5),
        serviceid TEXT NOT NULL REFERENCES services(id) ON DELETE CASCADE,
        UNIQUE (serviceid, position)
      )''',
      '''CREATE TABLE avis (
        id TEXT PRIMARY KEY NOT NULL, missionid TEXT NOT NULL UNIQUE REFERENCES missions(id),
        demandeurid TEXT NOT NULL REFERENCES utilisateurs(id),
        prestataireid TEXT NOT NULL REFERENCES utilisateurs(id),
        note INTEGER NOT NULL CHECK (note BETWEEN 1 AND 5),
        commentaire TEXT NOT NULL, reponseprestataire TEXT, repondule TEXT,
        creele TEXT NOT NULL
      )''',
      '''CREATE TABLE commissions (
        id TEXT PRIMARY KEY NOT NULL, taux REAL NOT NULL DEFAULT 0.08,
        statut TEXT NOT NULL DEFAULT 'due' CHECK (statut IN ('due', 'payee')),
        missionid TEXT NOT NULL UNIQUE REFERENCES missions(id),
        moyenpaiement TEXT CHECK
          (moyenpaiement IS NULL OR moyenpaiement IN ('CIB', 'BaridiMob', 'code_prepaye')),
        payele TEXT, prestataireid TEXT NOT NULL REFERENCES utilisateurs(id)
      )''',
      '''CREATE TABLE conversations (
        id TEXT PRIMARY KEY NOT NULL, creele TEXT NOT NULL,
        demandeid TEXT NOT NULL UNIQUE REFERENCES demandes_service(id)
      )''',
      '''CREATE TABLE messages (
        id TEXT PRIMARY KEY NOT NULL, contenu TEXT NOT NULL, envoyele TEXT NOT NULL,
        lule TEXT, conversationid TEXT NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
        expediteurid TEXT NOT NULL REFERENCES utilisateurs(id)
      )''',
      '''CREATE TABLE signalements (
        id TEXT PRIMARY KEY NOT NULL, auteurid TEXT NOT NULL REFERENCES utilisateurs(id),
        utilisateursignaleid TEXT REFERENCES utilisateurs(id), avisid TEXT REFERENCES avis(id)
          ON DELETE CASCADE,
        motif TEXT NOT NULL, statut TEXT NOT NULL DEFAULT 'ouvert'
          CHECK (statut IN ('ouvert', 'resolu')), creele TEXT NOT NULL
      )''',
      'CREATE INDEX idx_services_type ON services(type)',
      'CREATE INDEX idx_demandes_demandeur ON demandes_service(demandeurid)',
      'CREATE INDEX idx_demandes_prestataire ON demandes_service(prestataireid)',
      'CREATE INDEX idx_messages_conversation ON messages(conversationid, envoyele)',
      'CREATE INDEX idx_notifications_user ON notifications(utilisateurid, envoyele)',
      'CREATE UNIQUE INDEX idx_notifications_source ON notifications(sourceid) WHERE sourceid IS NOT NULL',
    ];
    for (final statement in statements) {
      await db.execute(statement);
    }
    await _seedReferenceData(db);
  }

  Future<void> _seedReferenceData(DatabaseExecutor db) async {
    await db.insert('wilayas', {
      'id': 16,
      'code': 16,
      'nomfr': 'Alger',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    const categories = [
      'Cuisine & Traiteur',
      'Peinture',
      'Plomberie',
      'Menuiserie',
      'Électricité',
      'Autres métiers',
    ];
    for (var index = 0; index < categories.length; index++) {
      await db.insert('categories', {
        'id': index + 1,
        'nomfr': categories[index],
        'estactive': 1,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    const communes = [
      'Alger-Centre',
      'Bab El Oued',
      'El Madania',
      'Hussein Dey',
      'Kouba',
      'Bir Mourad Raïs',
      'Hydra',
      'El Harrach',
      'Bab Ezzouar',
      'Dar El Beïda',
      'Birkhadem',
      'Chéraga',
      'Bouzareah',
      'Bordj El Kiffan',
      'Draria',
    ];
    for (var index = 0; index < communes.length; index++) {
      await db.insert('communes', {
        'id': index + 1,
        'nomfr': communes[index],
        'wilayaid': 16,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  String _newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  String _now() => DateTime.now().toIso8601String();

  Future<void> _deletePhotoCopies(List<File> photos) async {
    for (final photo in photos) {
      if (await photo.exists()) await photo.delete();
    }
  }

  String? _dateOnly(DateTime? date) => date == null
      ? null
      : '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';

  void _validatePagination(int limit, int offset) {
    if (limit < 1 || limit > 100 || offset < 0) {
      throw ArgumentError('Pagination requires limit 1-100 and offset >= 0.');
    }
  }

  Future<String?> _currentUserId() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_userIdKey);
  }

  Future<String> _requireCurrentUserId() async {
    final id = await _currentUserId();
    if (id == null) throw StateError('Please sign in to continue.');
    return id;
  }

  Map<String, dynamic> _userMap(Map<String, Object?> row) => {
    ...row,
    'estprestatairefondateur': row['estprestatairefondateur'] == 1,
  };

  @override
  Future<void> synchronizeExternalUser(Map<String, dynamic> user) async {
    final id = user['id']?.toString();
    if (id == null || id.isEmpty) return;

    final db = await _db;
    final wilayaValue = user['wilayaid'];
    final wilayaId = wilayaValue is num && wilayaValue > 0
        ? wilayaValue.toInt()
        : 16;
    final communeValue = user['communeid'];
    final communeId = communeValue is num && communeValue > 0
        ? communeValue.toInt()
        : null;

    await db.insert('wilayas', {
      'id': wilayaId,
      'code': wilayaId,
      'nomfr': 'Wilaya $wilayaId',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    if (communeId != null) {
      await db.insert('communes', {
        'id': communeId,
        'nomfr': 'Commune $communeId',
        'wilayaid': wilayaId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    final values = <String, Object?>{
      'nom': user['nom']?.toString() ?? '',
      'prenom': user['prenom']?.toString() ?? '',
      'courriel':
          user['courriel']?.toString() ?? 'external-${id}@mool-e-task.local',
      'numerotelephone': user['numerotelephone']?.toString() ?? '',
      'wilayaid': wilayaId,
      'communeid': communeId,
      'biographie': user['biographie']?.toString(),
      'estprestatairefondateur': user['estprestatairefondateur'] == true
          ? 1
          : 0,
      'langue': 'fr',
      'creele': user['creele']?.toString() ?? _now(),
    };
    final updated = await db.update(
      'utilisateurs',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) {
      await db.insert('utilisateurs', {
        'id': id,
        ...values,
        'empreintemotdepasse': '',
      });
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userIdKey, id);
  }

  Future<Map<String, dynamic>?> _userById(
    DatabaseExecutor db,
    String id,
  ) async {
    final rows = await db.query(
      'utilisateurs',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _userMap(rows.first);
  }

  @override
  Future<Map<String, dynamic>?> loginUser({
    required String courriel,
    required String password,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'utilisateurs',
      where: 'LOWER(courriel) = ?',
      whereArgs: [courriel.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty ||
        !BCrypt.checkpw(
          password,
          rows.first['empreintemotdepasse'] as String,
        )) {
      return null;
    }
    final id = rows.first['id'] as String;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userIdKey, id);
    return _userMap(rows.first);
  }

  @override
  Future<Map<String, dynamic>> insertUtilisateur({
    required String nom,
    required String prenom,
    required String courriel,
    required String password,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
    String? biographie,
    bool estPrestataire = false,
  }) async {
    final db = await _db;
    final id = _newId();
    await db.insert('utilisateurs', {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'courriel': courriel.trim().toLowerCase(),
      'empreintemotdepasse': BCrypt.hashpw(password, BCrypt.gensalt()),
      'numerotelephone': numeroTelephone,
      'wilayaid': wilayaId,
      'communeid': communeId,
      'biographie': biographie,
      'estprestatairefondateur': estPrestataire ? 1 : 0,
      'langue': 'fr',
      'creele': _now(),
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userIdKey, id);
    return (await _userById(db, id))!;
  }

  @override
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final id = await _currentUserId();
    if (id == null) return null;
    return _userById(await _db, id);
  }

  @override
  Future<Map<String, dynamic>> updateCurrentUser({
    required String prenom,
    required String nom,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
  }) async {
    final id = await _requireCurrentUserId();
    final db = await _db;
    await db.update(
      'utilisateurs',
      {
        'prenom': prenom,
        'nom': nom,
        'numerotelephone': numeroTelephone,
        'wilayaid': wilayaId,
        'communeid': communeId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return (await _userById(db, id))!;
  }

  @override
  Future<Map<String, dynamic>?> getUtilisateurById(String uuidStr) async {
    await _requireCurrentUserId();
    return _userById(await _db, uuidStr);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final rows = await (await _db).query(
      'categories',
      columns: ['id', 'nomfr', 'estactive'],
      where: 'estactive = 1',
      orderBy: 'id ASC',
    );
    return rows
        .map((row) => {...row, 'estactive': row['estactive'] == 1})
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchWilayas() async =>
      (await (await _db).query('wilayas', orderBy: 'code')).toList();

  @override
  Future<List<Map<String, dynamic>>> fetchCommunesByWilaya(
    int wilayaId,
  ) async => (await (await _db).query(
    'communes',
    where: 'wilayaid = ?',
    whereArgs: [wilayaId],
    orderBy: 'nomfr',
  )).toList();

  Future<Map<String, dynamic>?> _serviceById(
    DatabaseExecutor db,
    String serviceId,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT s.*, c.nomfr AS categorienom, w.nomfr AS wilayanom,
        co.nomfr AS communenom, u.nom AS utilisateurnom,
        u.prenom AS utilisateurprenom, u.numerotelephone AS utilisateurtel
      FROM services s
      LEFT JOIN categories c ON c.id = s.categorieid
      LEFT JOIN wilayas w ON w.id = s.wilayaid
      LEFT JOIN communes co ON co.id = s.communeid
      LEFT JOIN utilisateurs u ON u.id = s.utilisateurid
      WHERE s.id = ?
    ''',
      [serviceId],
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchServices({
    String? type,
    int? categorieId,
    int? wilayaId,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    final clauses = <String>[];
    final args = <Object?>[];
    if (type != null) {
      clauses.add('s.type = ?');
      args.add(type);
    }
    if (categorieId != null) {
      clauses.add('s.categorieid = ?');
      args.add(categorieId);
    }
    if (wilayaId != null) {
      clauses.add('s.wilayaid = ?');
      args.add(wilayaId);
    }
    if (search != null && search.trim().isNotEmpty) {
      clauses.add('(s.titre LIKE ? OR s.description LIKE ?)');
      args.addAll(['%${search.trim()}%', '%${search.trim()}%']);
    }
    args.addAll([limit, offset]);
    return (await (await _db).rawQuery('''
      SELECT s.*, c.nomfr AS categorienom, w.nomfr AS wilayanom,
        co.nomfr AS communenom, u.nom AS utilisateurnom,
        u.prenom AS utilisateurprenom, u.numerotelephone AS utilisateurtel
      FROM services s
      LEFT JOIN categories c ON c.id = s.categorieid
      LEFT JOIN wilayas w ON w.id = s.wilayaid
      LEFT JOIN communes co ON co.id = s.communeid
      LEFT JOIN utilisateurs u ON u.id = s.utilisateurid
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY s.creele DESC LIMIT ? OFFSET ?
    ''', args)).map((row) => Map<String, dynamic>.from(row)).toList();
  }

  @override
  Future<Map<String, dynamic>> insertService({
    required String utilisateurId,
    required int categorieId,
    required int wilayaId,
    int? communeId,
    required String titre,
    required String description,
    String type = 'service',
    required double prixMin,
    double? prixMax,
    List<String> photoPaths = const [],
  }) async {
    if (prixMin < 0 || (prixMax != null && prixMax < prixMin)) {
      throw ArgumentError('Enter a valid price range.');
    }
    if (photoPaths.length > 5) {
      throw ArgumentError.value(
        photoPaths.length,
        'photoPaths',
        'Maximum 5 photos.',
      );
    }
    final userId = await _requireCurrentUserId();
    if (userId != utilisateurId) {
      throw StateError('The signed-in user cannot publish for another user.');
    }
    final id = _newId();
    final now = _now();
    final db = await _db;
    final storedPhotos = <File>[];
    try {
      if (photoPaths.isNotEmpty) {
        final photoDirectory = Directory(
          p.join(await getDatabasesPath(), 'service_photos'),
        );
        await photoDirectory.create(recursive: true);
        for (var index = 0; index < photoPaths.length; index++) {
          final source = File(photoPaths[index]);
          if (!await source.exists()) {
            throw FileSystemException(
              'Selected photo was not found.',
              source.path,
            );
          }
          final extension = p.extension(source.path);
          final destination = File(
            p.join(photoDirectory.path, '$id-${index + 1}$extension'),
          );
          await source.copy(destination.path);
          storedPhotos.add(destination);
        }
      }
    } on FileSystemException {
      await _deletePhotoCopies(storedPhotos);
      rethrow;
    }

    try {
      await db.transaction((txn) async {
        await txn.insert('services', {
          'id': id,
          'categorieid': categorieId,
          'titre': titre,
          'description': description,
          'type': type,
          'prixmin': prixMin,
          'prixmax': prixMax,
          'creele': now,
          'misajourle': now,
          'wilayaid': wilayaId,
          'communeid': communeId,
          'utilisateurid': userId,
        });
        for (var index = 0; index < storedPhotos.length; index++) {
          await txn.insert('photos_service', {
            'id': _newId(),
            'urlstockage': storedPhotos[index].path,
            'position': index + 1,
            'serviceid': id,
          });
        }
      });
    } on DatabaseException {
      await _deletePhotoCopies(storedPhotos);
      rethrow;
    }
    return (await _serviceById(await _db, id))!;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPhotosForService(
    String serviceId,
  ) async => (await (await _db).query(
    'photos_service',
    where: 'serviceid = ?',
    whereArgs: [serviceId],
    orderBy: 'position',
  )).toList();

  Future<Map<String, dynamic>?> _demandeById(
    DatabaseExecutor db,
    String demandeId,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT d.*, s.prixmin AS serviceprixmin, s.titre AS servicetitre,
        du.nom AS demandeurnom, du.prenom AS demandeurprenom,
        pr.nom AS prestatairenom, pr.prenom AS prestataireprenom,
        m.id AS missionid, m.statut AS missionstatut
      FROM demandes_service d
      JOIN services s ON s.id = d.serviceid
      JOIN utilisateurs du ON du.id = d.demandeurid
      JOIN utilisateurs pr ON pr.id = d.prestataireid
      LEFT JOIN missions m ON m.demandeid = d.id
      WHERE d.id = ?
    ''',
      [demandeId],
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDemandesForUser(String userId) async {
    if (await _requireCurrentUserId() != userId) {
      throw StateError(
        "The signed-in user cannot read another user's requests.",
      );
    }
    final rows = await (await _db).rawQuery(
      '''
      SELECT d.id FROM demandes_service d
      WHERE d.demandeurid = ? OR d.prestataireid = ?
      ORDER BY d.creele DESC
    ''',
      [userId, userId],
    );
    final result = <Map<String, dynamic>>[];
    for (final row in rows) {
      final demande = await _demandeById(await _db, row['id'] as String);
      if (demande != null) result.add(demande);
    }
    return result;
  }

  Future<void> cacheDemandesForUser(
    String userId,
    List<Map<String, dynamic>> demandes,
  ) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'demandes_service_cache',
        where: 'utilisateurid = ?',
        whereArgs: [userId],
      );
      for (var index = 0; index < demandes.length; index++) {
        final demande = demandes[index];
        final demandeId = demande['id']?.toString();
        if (demandeId == null) continue;
        await txn.insert('demandes_service_cache', {
          'utilisateurid': userId,
          'demandeid': demandeId,
          'ordre': index,
          'payload': jsonEncode(demande),
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> fetchCachedDemandesForUser(
    String userId,
  ) async {
    final rows = await (await _db).query(
      'demandes_service_cache',
      where: 'utilisateurid = ?',
      whereArgs: [userId],
      orderBy: 'ordre',
    );
    return rows.map((row) {
      final payload = jsonDecode(row['payload'] as String);
      if (payload is! Map) {
        throw const FormatException('Cached requests are invalid.');
      }
      return Map<String, dynamic>.from(payload);
    }).toList();
  }

  Future<String> updateCachedDemandeStatus({
    required String userId,
    required String demandeId,
    required String statut,
    required bool queueForSync,
  }) async {
    final db = await _db;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'demandes_service_cache',
        where: 'utilisateurid = ? AND demandeid = ?',
        whereArgs: [userId, demandeId],
        limit: 1,
      );
      if (rows.isEmpty) {
        if (queueForSync) {
          throw StateError('Request is not available in the offline cache.');
        }
        return '';
      }

      final decoded = jsonDecode(rows.single['payload'] as String);
      if (decoded is! Map) {
        throw const FormatException('Cached request is invalid.');
      }
      final demande = Map<String, dynamic>.from(decoded);
      _validateCachedDemandeTransition(demande, userId, statut);
      demande['statut'] = statut;
      demande['repondule'] = _now();
      if (statut == 'acceptee') demande['missionstatut'] = 'en_cours';
      if (statut == 'terminee') {
        demande['missionstatut'] = 'en_attente_de_confirmation';
      }
      await txn.update(
        'demandes_service_cache',
        {'payload': jsonEncode(demande)},
        where: 'utilisateurid = ? AND demandeid = ?',
        whereArgs: [userId, demandeId],
      );
      if (!queueForSync) return '';

      final operationId = await txn.insert('demandes_service_pending_status', {
        'utilisateurid': userId,
        'demandeid': demandeId,
        'statut': statut,
        'creele': _now(),
      });
      return operationId.toString();
    });
  }

  void _validateCachedDemandeTransition(
    Map<String, dynamic> demande,
    String userId,
    String statut,
  ) {
    if (demande['prestataireid']?.toString() != userId) {
      throw StateError('Only the service provider can update this request.');
    }
    final currentStatus = demande['statut']?.toString();
    final allowed =
        currentStatus == statut ||
        ((currentStatus == 'en_attente' || currentStatus == 'attente') &&
            (statut == 'acceptee' || statut == 'refusee')) ||
        ((currentStatus == 'acceptee' || currentStatus == 'en_cours') &&
            (statut == 'terminee' || statut == 'refusee'));
    if (!allowed) {
      throw StateError('This request status transition is not allowed.');
    }
  }

  Future<List<Map<String, dynamic>>> fetchPendingDemandeStatuses(
    String userId,
  ) async {
    final rows = await (await _db).query(
      'demandes_service_pending_status',
      where: 'utilisateurid = ?',
      whereArgs: [userId],
      orderBy: 'id',
    );
    return rows;
  }

  Future<void> deletePendingDemandeStatus(String operationId) async {
    final id = int.tryParse(operationId);
    if (id == null) {
      throw ArgumentError.value(operationId, 'operationId');
    }
    await (await _db).delete(
      'demandes_service_pending_status',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _addNotification(
    DatabaseExecutor db, {
    required String userId,
    String? serviceId,
    required String type,
  }) async {
    await db.insert('notifications', {
      'id': _newId(),
      'utilisateurid': userId,
      'serviceid': serviceId,
      'type': type,
      'envoyele': _now(),
    });
  }

  Future<String> _createDemande(
    DatabaseExecutor db, {
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    final id = _newId();
    await db.insert('demandes_service', {
      'id': id,
      'serviceid': serviceId,
      'message': message,
      'datesouhaitee': _dateOnly(dateSouhaitee),
      'statut': 'en_attente',
      'creele': _now(),
      'demandeurid': demandeurId,
      'prestataireid': prestataireId,
    });
    await _addNotification(
      db,
      userId: prestataireId,
      serviceId: serviceId,
      type: 'nouvelle_demande',
    );
    return id;
  }

  @override
  Future<Map<String, dynamic>> insertDemandeService({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    final currentUserId = await _requireCurrentUserId();
    if (currentUserId != demandeurId) {
      throw StateError(
        'The signed-in user cannot create a request for another user.',
      );
    }
    final db = await _db;
    final serviceRows = await db.query(
      'services',
      columns: ['utilisateurid'],
      where: 'id = ?',
      whereArgs: [serviceId],
      limit: 1,
    );
    if (serviceRows.isEmpty ||
        serviceRows.first['utilisateurid'] != prestataireId) {
      throw StateError('The selected provider does not own this service.');
    }
    final id = await db.transaction(
      (txn) => _createDemande(
        txn,
        serviceId: serviceId,
        demandeurId: demandeurId,
        prestataireId: prestataireId,
        message: message,
        dateSouhaitee: dateSouhaitee,
      ),
    );
    _notifyNotificationsChanged();
    return (await _demandeById(db, id))!;
  }

  @override
  Future<void> updateDemandeStatut(String demandeId, String statut) async {
    const validStatuses = {'acceptee', 'refusee', 'terminee'};
    if (!validStatuses.contains(statut)) {
      throw ArgumentError.value(statut, 'statut', 'Unknown request status.');
    }
    final userId = await _requireCurrentUserId();
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'demandes_service',
        where: 'id = ?',
        whereArgs: [demandeId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Service request was not found.');
      final demande = rows.first;
      if (demande['prestataireid'] != userId) {
        throw StateError('Only the service provider can update this request.');
      }
      final currentStatus = demande['statut'] as String;
      final allowedTransition =
          currentStatus == statut ||
          ((currentStatus == 'en_attente' || currentStatus == 'attente') &&
              (statut == 'acceptee' || statut == 'refusee')) ||
          ((currentStatus == 'acceptee' || currentStatus == 'en_cours') &&
              (statut == 'terminee' || statut == 'refusee'));
      if (!allowedTransition) {
        throw StateError('This request status transition is not allowed.');
      }
      if (currentStatus == statut) return;
      final now = _now();
      await txn.update(
        'demandes_service',
        {'statut': statut, 'repondule': now},
        where: 'id = ?',
        whereArgs: [demandeId],
      );
      if (statut == 'acceptee') {
        await txn.insert('missions', {
          'id': _newId(),
          'demandeid': demandeId,
          'statut': 'en_cours',
          'creele': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.insert('conversations', {
          'id': _newId(),
          'demandeid': demandeId,
          'creele': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      if (statut == 'terminee') {
        await txn.update(
          'missions',
          {'statut': 'en_attente_de_confirmation', 'findeclareele': now},
          where: 'demandeid = ?',
          whereArgs: [demandeId],
        );
      }
      await _addNotification(
        txn,
        userId: demande['demandeurid'] as String,
        serviceId: demande['serviceid'] as String?,
        type: statut == 'terminee' ? 'termine' : 'confirmation',
      );
    });
    _notifyNotificationsChanged();
  }

  @override
  Future<void> confirmMission(String missionId) async {
    final userId = await _requireCurrentUserId();
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT m.*, d.demandeurid, d.prestataireid, d.serviceid,
          d.statut AS demandestatut
        FROM missions m JOIN demandes_service d ON d.id = m.demandeid
        WHERE m.id = ?
      ''',
        [missionId],
      );
      if (rows.isEmpty) throw StateError('Mission was not found.');
      final mission = rows.first;
      final demandeurId = mission['demandeurid'] as String;
      if (userId != demandeurId) {
        throw StateError('Only the requester can confirm this mission.');
      }
      if (mission['statut'] == 'confirmee' &&
          mission['demandestatut'] == 'terminee') {
        return;
      }
      if (mission['statut'] != 'en_attente_de_confirmation' ||
          mission['demandestatut'] != 'terminee') {
        throw StateError('The provider has not marked this mission complete.');
      }
      final now = _now();
      await txn.update(
        'missions',
        {'statut': 'confirmee', 'finconfirmeele': now},
        where: 'id = ?',
        whereArgs: [missionId],
      );
      await _addNotification(
        txn,
        userId: mission['prestataireid'] as String,
        serviceId: mission['serviceid'] as String?,
        type: 'confirmation',
      );
    });
    _notifyNotificationsChanged();
  }

  Future<Map<String, dynamic>?> _conversationById(
    DatabaseExecutor db,
    String conversationId,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT c.id, c.demandeid, d.demandeurid, d.prestataireid,
        (SELECT m.contenu FROM messages m
         WHERE m.conversationid = c.id ORDER BY m.envoyele DESC LIMIT 1)
          AS derniermessage,
        du.nom AS demandeurnom, du.prenom AS demandeurprenom,
        pr.nom AS prestatairenom, pr.prenom AS prestataireprenom, c.creele
      FROM conversations c
      JOIN demandes_service d ON d.id = c.demandeid
      JOIN utilisateurs du ON du.id = d.demandeurid
      JOIN utilisateurs pr ON pr.id = d.prestataireid
      WHERE c.id = ?
    ''',
      [conversationId],
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<Map<String, dynamic>> createDemandeAndConversation({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    final userId = await _requireCurrentUserId();
    final db = await _db;
    final serviceRows = await db.query(
      'services',
      columns: ['utilisateurid', 'type'],
      where: 'id = ?',
      whereArgs: [serviceId],
      limit: 1,
    );
    if (serviceRows.isEmpty) throw StateError('Service was not found.');
    final ownerId = serviceRows.first['utilisateurid'] as String;
    final isDemand = serviceRows.first['type'] == 'demande';
    final requesterMatches = isDemand
        ? demandeurId == ownerId && prestataireId == userId
        : demandeurId == userId && prestataireId == ownerId;
    if (!requesterMatches) {
      throw StateError('You cannot create a request for this service.');
    }
    final conversationId = await db.transaction((txn) async {
      final demandeId = await _createDemande(
        txn,
        serviceId: serviceId,
        demandeurId: demandeurId,
        prestataireId: prestataireId,
        message: message,
        dateSouhaitee: dateSouhaitee,
      );
      final id = _newId();
      await txn.insert('conversations', {
        'id': id,
        'demandeid': demandeId,
        'creele': _now(),
      });
      await txn.insert('messages', {
        'id': _newId(),
        'conversationid': id,
        'expediteurid': demandeurId,
        'contenu': message,
        'envoyele': _now(),
      });
      await _addNotification(
        txn,
        userId: prestataireId,
        serviceId: serviceId,
        type: 'message',
      );
      return id;
    });
    _notifyNotificationsChanged();
    return (await _conversationById(db, conversationId))!;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchConversationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    if (await _requireCurrentUserId() != userId) {
      throw StateError(
        "The signed-in user cannot read another user's conversations.",
      );
    }
    final rows = await (await _db).rawQuery(
      '''
      SELECT c.id FROM conversations c
      JOIN demandes_service d ON d.id = c.demandeid
      WHERE d.demandeurid = ? OR d.prestataireid = ?
      ORDER BY c.creele DESC LIMIT ? OFFSET ?
    ''',
      [userId, userId, limit, offset],
    );
    final result = <Map<String, dynamic>>[];
    for (final row in rows) {
      final conversation = await _conversationById(
        await _db,
        row['id'] as String,
      );
      if (conversation != null) result.add(conversation);
    }
    return result;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMessagesForConversation(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    await _requireCurrentUserId();
    final rows = await (await _db).rawQuery(
      '''
      SELECT m.*, u.nom AS expedienteurnom, u.prenom AS expediteurprenom
      FROM messages m JOIN utilisateurs u ON u.id = m.expediteurid
      WHERE m.conversationid = ?
      ORDER BY m.envoyele DESC LIMIT ? OFFSET ?
    ''',
      [conversationId, limit, offset],
    );
    return rows.reversed.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  @override
  Future<Map<String, dynamic>> insertMessage({
    required String conversationId,
    required String expediteurId,
    required String contenu,
  }) async {
    final userId = await _requireCurrentUserId();
    if (userId != expediteurId) {
      throw StateError(
        'The signed-in user cannot send a message for another user.',
      );
    }
    final db = await _db;
    final messageId = _newId();
    await db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT d.demandeurid, d.prestataireid, d.serviceid
        FROM conversations c JOIN demandes_service d ON d.id = c.demandeid
        WHERE c.id = ?
      ''',
        [conversationId],
      );
      if (rows.isEmpty) throw StateError('Conversation was not found.');
      final demande = rows.first;
      final demandeur = demande['demandeurid'] as String;
      final prestataire = demande['prestataireid'] as String;
      if (userId != demandeur && userId != prestataire) {
        throw StateError(
          'The signed-in user is not part of this conversation.',
        );
      }
      await txn.insert('messages', {
        'id': messageId,
        'conversationid': conversationId,
        'expediteurid': userId,
        'contenu': contenu,
        'envoyele': _now(),
      });
      await _addNotification(
        txn,
        userId: userId == demandeur ? prestataire : demandeur,
        serviceId: demande['serviceid'] as String?,
        type: 'message',
      );
    });
    _notifyNotificationsChanged();
    final rows = await db.rawQuery(
      '''
      SELECT m.*, u.nom AS expedienteurnom, u.prenom AS expediteurprenom
      FROM messages m JOIN utilisateurs u ON u.id = m.expediteurid
      WHERE m.id = ?
    ''',
      [messageId],
    );
    return Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAvisForPrestataire(
    String prestataireId,
  ) async => (await (await _db).rawQuery(
    '''
        SELECT a.*, u.nom AS demandeurnom, u.prenom AS demandeurprenom
        FROM avis a JOIN utilisateurs u ON u.id = a.demandeurid
        WHERE a.prestataireid = ? ORDER BY a.creele DESC
      ''',
    [prestataireId],
  )).map((row) => Map<String, dynamic>.from(row)).toList();

  @override
  Future<Map<String, dynamic>> insertAvis({
    required String missionId,
    required String demandeurId,
    required String prestataireId,
    required int note,
    required String commentaire,
  }) async {
    final userId = await _requireCurrentUserId();
    if (userId != demandeurId) {
      throw StateError('The signed-in user cannot review for another user.');
    }
    final id = _newId();
    final db = await _db;
    final missionRows = await db.rawQuery(
      '''
      SELECT m.statut, d.demandeurid, d.prestataireid
      FROM missions m JOIN demandes_service d ON d.id = m.demandeid
      WHERE m.id = ?
      LIMIT 1
    ''',
      [missionId],
    );
    if (missionRows.isEmpty) throw StateError('Mission was not found.');
    final mission = missionRows.first;
    if (mission['demandeurid'] != userId) {
      throw StateError('Only the requester can review this mission.');
    }
    if (mission['statut'] != 'confirmee') {
      throw StateError('Confirm the completed mission before reviewing it.');
    }
    if (mission['prestataireid'] != prestataireId) {
      throw StateError('The selected provider does not match this mission.');
    }
    await db.insert('avis', {
      'id': id,
      'missionid': missionId,
      'demandeurid': demandeurId,
      'prestataireid': mission['prestataireid'],
      'note': note,
      'commentaire': commentaire,
      'creele': _now(),
    });
    final rows = await db.rawQuery(
      '''
      SELECT a.*, u.nom AS demandeurnom, u.prenom AS demandeurprenom
      FROM avis a JOIN utilisateurs u ON u.id = a.demandeurid WHERE a.id = ?
    ''',
      [id],
    );
    return Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchNotificationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    if (await _requireCurrentUserId() != userId) {
      throw StateError(
        "The signed-in user cannot read another user's notifications.",
      );
    }
    return (await (await _db).query(
      'notifications',
      where: 'utilisateurid = ?',
      whereArgs: [userId],
      orderBy: 'envoyele DESC',
      limit: limit,
      offset: offset,
    )).toList();
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final userId = await _requireCurrentUserId();
    await (await _db).update(
      'notifications',
      {'lule': _now()},
      where: 'id = ? AND utilisateurid = ?',
      whereArgs: [notificationId, userId],
    );
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    final userId = await _requireCurrentUserId();
    final deleted = await (await _db).delete(
      'notifications',
      where: 'id = ? AND utilisateurid = ?',
      whereArgs: [notificationId, userId],
    );
    if (deleted > 0) _notifyNotificationsChanged();
  }

  @override
  Future<void> markAllNotificationsRead() async {
    final userId = await _requireCurrentUserId();
    await (await _db).update(
      'notifications',
      {'lule': _now()},
      where: 'utilisateurid = ? AND lule IS NULL',
      whereArgs: [userId],
    );
  }

  static const _notificationTypes = {
    'nouvelle_demande',
    'message',
    'confirmation',
    'rappel',
    'termine',
  };

  // FCM : enregistre un message push reçu pour l'utilisateur connecté.
  Future<void> insertNotification({
    String? type,
    String? titre,
    String? corps,
    String? serviceId,
    String? sourceId,
    String? expectedUserId,
  }) async {
    final userId = await _requireCurrentUserId();
    if (expectedUserId != null && userId != expectedUserId) return;
    final db = await _db;
    if (sourceId != null) {
      final existing = await db.query(
        'notifications',
        columns: ['id'],
        where: 'sourceid = ?',
        whereArgs: [sourceId],
        limit: 1,
      );
      if (existing.isNotEmpty) return;
    }

    // La table n'accepte que 5 types : tout autre type devient 'message'.
    final cleanType = _notificationTypes.contains(type) ? type! : 'message';

    // serviceid est une clé étrangère : on le garde seulement s'il existe.
    String? validServiceId;
    if (serviceId != null) {
      final rows = await db.query(
        'services',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [serviceId],
        limit: 1,
      );
      if (rows.isNotEmpty) validServiceId = serviceId;
    }

    final inserted = await db.insert('notifications', {
      'id': _newId(),
      'utilisateurid': userId,
      'serviceid': validServiceId,
      'type': cleanType,
      'titre': titre,
      'corps': corps,
      'sourceid': sourceId,
      'envoyele': _now(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    if (inserted > 0) _notifyNotificationsChanged();
  }

  // FCM : associe le token de cet appareil à l'utilisateur connecté.
  Future<void> saveDeviceToken(String token) async {
    final userId = await _requireCurrentUserId();
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'jetons_appareil',
        where: 'jetonfcm = ?',
        whereArgs: [token],
      );
      await txn.insert('jetons_appareil', {
        'id': _newId(),
        'jetonfcm': token,
        'creele': _now(),
        'utilisateurid': userId,
      });
    });
  }

  // FCM : retire le token de cet appareil (appelé avant la déconnexion).
  Future<void> removeDeviceToken(String token) async {
    final db = await _db;
    await db.delete(
      'jetons_appareil',
      where: 'jetonfcm = ?',
      whereArgs: [token],
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPlacementsPublicitaires({
    String? emplacement,
  }) async {
    return (await (await _db).rawQuery(
      '''
      SELECT p.*, a.nommarque
      FROM placements_publicitaires p
      JOIN annonceurs a ON a.id = p.annonceurid
      ${emplacement == null ? '' : 'WHERE p.emplacement = ?'}
      ORDER BY p.commencele DESC
    ''',
      emplacement == null ? [] : [emplacement],
    )).map((row) => Map<String, dynamic>.from(row)).toList();
  }

  @override
  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_userIdKey);
  }

  @override
  Future<void> close() async {
    await logout();
    await _database?.close();
    _database = null;
  }
}
