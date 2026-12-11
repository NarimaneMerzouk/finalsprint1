import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test(
    'creates local schema and supports persistent local authentication',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'mool-e-task-db-',
      );
      final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
      addTearDown(() async {
        await db.close();
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      expect(await db.fetchWilayas(), hasLength(1));
      expect(await db.fetchCategories(), hasLength(6));
      expect(await db.fetchCommunesByWilaya(16), isNotEmpty);
      final created = await db.insertUtilisateur(
        nom: 'Test',
        prenom: 'Local',
        courriel: 'LOCAL@example.com',
        password: 'secure-password',
        numeroTelephone: '00000000',
        wilayaId: 16,
      );
      expect(created['courriel'], 'local@example.com');

      await db.logout();
      final signedIn = await db.loginUser(
        courriel: 'local@example.com',
        password: 'secure-password',
      );
      expect(signedIn?['id'], created['id']);
      expect((await db.getCurrentUser())?['id'], created['id']);
    },
  );

  test('seeds lookup data when upgrading an existing local database', () async {
    SharedPreferences.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp(
      'mool-e-task-upgrade-',
    );
    final databasePath = p.join(directory.path, 'test.db');
    final initial = LocalDbHelper.forTesting(databasePath);
    await initial.fetchCategories();
    await initial.close();

    final rawDb = await databaseFactory.openDatabase(databasePath);
    await rawDb.delete('categories');
    await rawDb.delete('communes');
    await rawDb.execute('PRAGMA user_version = 1');
    await rawDb.close();

    final upgraded = LocalDbHelper.forTesting(databasePath);
    addTearDown(() async {
      await upgraded.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    expect(await upgraded.fetchCategories(), hasLength(6));
    expect(await upgraded.fetchCommunesByWilaya(16), hasLength(15));
  });

  test(
    'mirrors external users with unseeded locations and empty commune IDs',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'mool-e-task-external-user-',
      );
      final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
      addTearDown(() async {
        await db.close();
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      await db.synchronizeExternalUser({
        'id': 'external-user-id',
        'nom': 'Example',
        'prenom': 'User',
        'courriel': 'user@example.com',
        'wilayaid': 3,
        'communeid': 0,
      });

      final user = await db.getCurrentUser();
      expect(user?['id'], 'external-user-id');
      expect(user?['wilayaid'], 3);
      expect(user?['communeid'], isNull);
      expect(
        (await db.fetchWilayas()).any((wilaya) => wilaya['id'] == 3),
        isTrue,
      );
    },
  );

  test('supports notification creation, reading, and deletion', () async {
    SharedPreferences.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp(
      'mool-e-task-notifications-',
    );
    final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
    addTearDown(() async {
      await db.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    final user = await db.insertUtilisateur(
      nom: 'Notifications',
      prenom: 'Test',
      courriel: 'notifications@example.com',
      password: 'secure-password',
      numeroTelephone: '00000003',
      wilayaId: 16,
    );
    final insertedEvent = expectLater(
      LocalDbHelper.notificationChanges,
      emits(isNull),
    );
    await db.insertNotification(
      type: 'message',
      titre: 'New message',
      corps: 'A new message arrived.',
    );
    await insertedEvent;

    final notification = (await db.fetchNotificationsForUser(
      user['id'] as String,
    )).single;
    expect(notification['titre'], 'New message');
    expect(notification['corps'], 'A new message arrived.');
    expect(notification['lule'], isNull);

    await db.markNotificationRead(notification['id'] as String);
    expect(
      (await db.fetchNotificationsForUser(user['id'] as String)).single['lule'],
      isNotNull,
    );

    final deletedEvent = expectLater(
      LocalDbHelper.notificationChanges,
      emits(isNull),
    );
    await db.deleteNotification(notification['id'] as String);
    await deletedEvent;
    expect(await db.fetchNotificationsForUser(user['id'] as String), isEmpty);
  });

  test(
    'saves an inbox notification only once across repeated syncs',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'mool-e-task-inbox-dedup-',
      );
      final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
      addTearDown(() async {
        await db.close();
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      final user = await db.insertUtilisateur(
        nom: 'Push',
        prenom: 'Test',
        courriel: 'push@example.com',
        password: 'secure-password',
        numeroTelephone: '00000004',
        wilayaId: 16,
      );

      for (var attempt = 0; attempt < 2; attempt++) {
        await db.insertNotification(
          type: 'message',
          titre: 'Nouveau message',
          corps: 'Vous avez reçu un nouveau message.',
          sourceId: 'push-event-id',
          expectedUserId: user['id'] as String,
        );
      }

      expect(
        await db.fetchNotificationsForUser(user['id'] as String),
        hasLength(1),
      );
    },
  );

  test('keeps the last synced requests per user for offline reads', () async {
    SharedPreferences.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp(
      'mool-e-task-request-cache-',
    );
    final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
    addTearDown(() async {
      await db.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    await db.cacheDemandesForUser('user-a', [
      {'id': 'request-1', 'statut': 'en_attente'},
      {'id': 'request-2', 'statut': 'acceptee'},
    ]);
    await db.cacheDemandesForUser('user-a', [
      {'id': 'request-3', 'statut': 'en_cours'},
    ]);

    expect(await db.fetchCachedDemandesForUser('user-a'), [
      {'id': 'request-3', 'statut': 'en_cours'},
    ]);
    expect(await db.fetchCachedDemandesForUser('user-b'), isEmpty);
  });

  test(
    'supports local service, request, chat, mission, and review workflows',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'mool-e-task-flow-',
      );
      final databasePath = p.join(directory.path, 'test.db');
      final db = LocalDbHelper.forTesting(databasePath);
      addTearDown(() async {
        await db.close();
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      final provider = await db.insertUtilisateur(
        nom: 'Provider',
        prenom: 'Local',
        courriel: 'provider@example.com',
        password: 'provider-password',
        numeroTelephone: '00000001',
        wilayaId: 16,
      );

      final categories = await db.fetchCategories();
      final photoSource = File('assets/images/search.png').absolute;
      final service = await db.insertService(
        utilisateurId: provider['id'] as String,
        categorieId: categories.first['id'] as int,
        wilayaId: 16,
        titre: 'Réparation locale',
        description: 'Test local',
        prixMin: 100,
        photoPaths: [photoSource.path],
      );
      final savedPhotos = await db.fetchPhotosForService(
        service['id'] as String,
      );
      expect(savedPhotos, hasLength(1));
      final savedPhoto = File(savedPhotos.single['urlstockage'] as String);
      expect(await savedPhoto.exists(), isTrue);
      expect(
        (await db.fetchServices(search: 'Réparation locale')).single['id'],
        service['id'],
      );

      await db.logout();
      final requester = await db.insertUtilisateur(
        nom: 'Requester',
        prenom: 'Local',
        courriel: 'requester@example.com',
        password: 'requester-password',
        numeroTelephone: '00000002',
        wilayaId: 16,
      );
      final conversation = await db.createDemandeAndConversation(
        serviceId: service['id'] as String,
        demandeurId: requester['id'] as String,
        prestataireId: provider['id'] as String,
        message: 'Please help',
      );
      final conversationId = conversation['id'] as String;
      final demandeId = conversation['demandeid'] as String;
      expect(
        (await db.fetchConversationsForUser(
          requester['id'] as String,
        )).single['id'],
        conversationId,
      );

      await db.insertMessage(
        conversationId: conversationId,
        expediteurId: requester['id'] as String,
        contenu: 'Additional details',
      );
      final messages = await db.fetchMessagesForConversation(conversationId);
      expect(messages.map((message) => message['contenu']).toList(), [
        'Please help',
        'Additional details',
      ]);

      await db.logout();
      await db.loginUser(
        courriel: 'provider@example.com',
        password: 'provider-password',
      );
      expect(
        (await db.fetchDemandesForUser(provider['id'] as String)).single['id'],
        demandeId,
      );
      await db.updateDemandeStatut(demandeId, 'acceptee');
      await db.updateDemandeStatut(demandeId, 'terminee');

      await db.logout();
      await db.loginUser(
        courriel: 'requester@example.com',
        password: 'requester-password',
      );
      final demande = (await db.fetchDemandesForUser(
        requester['id'] as String,
      )).single;
      final missionId = demande['missionid'] as String;
      await db.confirmMission(missionId);
      await db.insertAvis(
        missionId: missionId,
        demandeurId: requester['id'] as String,
        prestataireId: provider['id'] as String,
        note: 5,
        commentaire: 'Great service',
      );
      expect(
        (await db.fetchAvisForPrestataire(
          provider['id'] as String,
        )).single['note'],
        5,
      );

      final demand = await db.insertService(
        utilisateurId: requester['id'] as String,
        categorieId: categories.first['id'] as int,
        wilayaId: 16,
        titre: 'Besoin de réparation',
        description: 'Recherche une réparation locale',
        type: 'demande',
        prixMin: 0,
        prixMax: 500,
        photoPaths: [photoSource.path],
      );
      final demandPhotos = await db.fetchPhotosForService(
        demand['id'] as String,
      );
      expect(demandPhotos, hasLength(1));
      final savedDemandPhoto = File(
        demandPhotos.single['urlstockage'] as String,
      );
      expect(await savedDemandPhoto.exists(), isTrue);

      await db.markAllNotificationsRead();
      final notifications = await db.fetchNotificationsForUser(
        requester['id'] as String,
      );
      expect(notifications, isNotEmpty);
      expect(notifications.every((item) => item['lule'] != null), isTrue);
      await savedPhoto.delete();
      await savedDemandPhoto.delete();
    },
  );

  test('creates local requests only for the selected service owner', () async {
    SharedPreferences.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp(
      'mool-e-task-local-request-',
    );
    final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
    addTearDown(() async {
      await db.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    final provider = await db.insertUtilisateur(
      nom: 'Provider',
      prenom: 'Local',
      courriel: 'provider-request@example.com',
      password: 'provider-password',
      numeroTelephone: '00000005',
      wilayaId: 16,
    );
    final category = (await db.fetchCategories()).first;
    final service = await db.insertService(
      utilisateurId: provider['id'] as String,
      categorieId: category['id'] as int,
      wilayaId: 16,
      titre: 'Local service',
      description: 'A local service',
      prixMin: 100,
    );

    await db.logout();
    final requester = await db.insertUtilisateur(
      nom: 'Requester',
      prenom: 'Local',
      courriel: 'requester-request@example.com',
      password: 'requester-password',
      numeroTelephone: '00000006',
      wilayaId: 16,
    );
    final repository = DemandeServiceRepository(backend: db);
    final request = await repository.createDemande(
      serviceId: service['id'] as String,
      demandeurId: requester['id'] as String,
      prestataireId: provider['id'] as String,
      message: 'Please help with this service',
    );

    expect(request.serviceId, service['id']);
    expect(request.prestataireId, provider['id']);
    await expectLater(
      repository.createDemande(
        serviceId: service['id'] as String,
        demandeurId: requester['id'] as String,
        prestataireId: requester['id'] as String,
        message: 'Please help with this service',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'offline status changes update the cached request and queue in order',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'mool-e-task-offline-request-',
      );
      final db = LocalDbHelper.forTesting(p.join(directory.path, 'test.db'));
      addTearDown(() async {
        await db.close();
        if (await directory.exists()) await directory.delete(recursive: true);
      });

      await db.cacheDemandesForUser('provider-id', [
        {
          'id': 'request-id',
          'prestataireid': 'provider-id',
          'statut': 'en_attente',
        },
      ]);

      await db.updateCachedDemandeStatus(
        userId: 'provider-id',
        demandeId: 'request-id',
        statut: 'acceptee',
        queueForSync: true,
      );
      await db.updateCachedDemandeStatus(
        userId: 'provider-id',
        demandeId: 'request-id',
        statut: 'terminee',
        queueForSync: true,
      );

      final cached = await db.fetchCachedDemandesForUser('provider-id');
      expect(cached, hasLength(1));
      expect(cached.single['statut'], 'terminee');
      expect(cached.single['missionstatut'], 'en_attente_de_confirmation');
      final pending = await db.fetchPendingDemandeStatuses('provider-id');
      expect(pending.map((operation) => operation['statut']).toList(), [
        'acceptee',
        'terminee',
      ]);
    },
  );
}
