import 'dart:convert';
import 'package:catalogue_3av/model/service_model.dart';
import 'package:catalogue_3av/pages/complete_profile.dart';
import 'package:catalogue_3av/widgets/navbar_roots.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../constants/constants.dart';
import '../model/personnel.dart';
import '../model/user_model.dart';
import '../services/presence_service.dart';
import '../services/session_timeout.dart';
import '../sreems/login_screen.dart';
import '../pages/edit_password.dart';
import '../widgets/ui/app_feedback.dart';

class AuthentificationController extends GetxController {
  final box = GetStorage();
  final isLoading = false.obs;
  String token = '';
  var user = Rxn<User>();
  final RxList<PersonnelModel> listePersonnel = <PersonnelModel>[].obs;
  final RxList<Service> listeService = <Service>[].obs;
  var filterPersonnel = <PersonnelModel>[].obs;
  var query = ''.obs;
  @override
  void onInit() {
    super.onInit();
    filterPersonnel.value =
        listePersonnel; // Initialiser la liste filtrée avec tous les dossiers
  }

  //Fontion de recherche des dossiers
  void recherchePersonnel(String query) {
    if (query.isEmpty) {
      filterPersonnel.value = listePersonnel;
    } else {
      filterPersonnel.value =
          listePersonnel
              .where(
                (dossier) =>
                    dossier.prenom!.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ||
                    dossier.nom!.toString().contains(query.toLowerCase()),
              )
              .toList();
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await http.post(
      Uri.parse("${url}/change-password"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "current_password": currentPassword,
        "new_password": newPassword,
        "new_password_confirmation": confirmPassword,
      }),
    );

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = {'message': 'Réponse inattendue du serveur (code ${response.statusCode}).'};
    }
    return {"status": response.statusCode, "data": data};
  }
  // Fonction pour se connecter
  Future login({
  required String matricule,
  required String password,
}) async {
  try {
    isLoading.value = true;

    var data = {
      'matricule': matricule,
      'password': password,
    };

    var request = await http.post(
      Uri.parse('${url}/login'),
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (request.statusCode == 200) {
      var responseData = json.decode(request.body);

      // Récupération du token
      token = responseData['access_token'];
      // Sécurité : jeton gardé en mémoire uniquement, jamais écrit sur le téléphone.

      // Récupération des données utilisateur
      var userData = responseData['user'];

      // Conversion en objet User
      user.value = User.fromJson(userData);

      // Vérification de la première connexion
      // if (user.value!.first_connexion == 0) {
      //   // Première connexion : compléter le profil
      //   Get.offAll(() => CompleteProfil());
      // } else {
      //   // Profil déjà complété
      //   Get.offAll(() => NavBarRoots());
      // }
      SessionTimeout.instance.start();
      // Sécurité : mot de passe par défaut → changement obligatoire avant
      // d'accéder à l'application.
      if (responseData['must_change_password'] == true) {
        Get.offAll(() => ChangePasswordPage(forced: true, currentPassword: password));
        return;
      }
      PresenceService.instance.start();
      Get.offAll(() => NavBarRoots());
    } else {
      // Message renvoyé par le serveur (ex. trop de tentatives).
      String? message;
      try {
        final body = json.decode(request.body);
        if (body is Map && body['message'] is String) message = body['message'];
      } catch (_) {}
      if (request.statusCode == 429) {
        AppFeedback.error(
          message ?? 'Trop de tentatives de connexion. Réessayez dans une minute.',
          title: 'Connexion bloquée',
        );
      } else if (request.statusCode == 401 ||
          request.statusCode == 400 ||
          request.statusCode == 404) {
        // Sécurité : message identique que le matricule existe ou non.
        AppFeedback.error('Matricule ou mot de passe incorrect.', title: 'Connexion refusée');
      } else {
        AppFeedback.error(
          'Le serveur ne répond pas correctement (code ${request.statusCode}). Réessayez plus tard.',
          title: 'Connexion',
        );
      }
    }
  } catch (e) {
    debugPrint("Erreur login : $e");
    AppFeedback.error(
      'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      title: 'Connexion',
    );
  } finally {
    isLoading.value = false;
  }
}
  Future login1({required String matricule, required String password}) async {
    try {
      isLoading.value = true;
      var data = {'matricule': matricule, 'password': password};
      var request = await http.post(
        Uri.parse('${url}/login'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
          'Content-Type': 'application/json', // important pour JSON
        },
        body: jsonEncode(data), // on encode le Map en JSON string
      );
      //  print('${url}/login');
      //  print('statusCode: ${request.statusCode}');
      //  print('response header: ${request.headers}');
      //  print('response body: ${request.body}');

      if (request.statusCode == 200) {
        var responseData = json.decode(request.body);

        // Corrigé : on va chercher dans la sous-clé
        token = responseData['access_token'];
        // Sécurité : jeton gardé en mémoire uniquement, jamais écrit sur le téléphone.
        var userData = responseData['user'];
        // print(userData);
        user.value = User.fromJson(userData);

        SessionTimeout.instance.start();
        PresenceService.instance.start();
        Get.offAll(() => NavBarRoots());
      } else {
        Get.snackbar(
          "Connexion",
          "Échec, identifiants incorrects",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("Erreur : $e");
      Get.snackbar(
        "Erreur",
        "Une erreur s'est produite",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Fonction pour se déconnecter.
  // [expired] : déconnexion automatique après inactivité (SessionTimeout).
  Future logout({bool expired = false}) async {
    SessionTimeout.instance.stop();
    PresenceService.instance.stop();
    try {
      await http
          .post(
            Uri.parse('${url}/logout'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      // Pas de réseau ou serveur injoignable : on déconnecte quand même
      // localement pour ne jamais laisser l'application ouverte.
      print("Erreur de déconnexion : $e");
    }

    box.erase();
    token = '';
    user.value = null;
    Get.offAll(
      () => LoginScreen(key: const ValueKey('login'), onLoginTap: () {}),
    );
    if (expired) {
      AppFeedback.info(
        'Vous avez été déconnecté après 2 minutes d\'inactivité. '
        'Reconnectez-vous pour continuer.',
        title: 'Session expirée',
      );
    }
  }

  /// Met à jour l'utilisateur en local et sur le backend
  Future<void> updateUserRemote({
    required String nom,
    required String prenom,
    required String email,
    required String matricule,
    required String telephone,
    required int fonction_id,
    required int emploi_id,
    required int role_id,
    required int grade_id,
    int? service_id,
    int? localite_id,
    String? whatsapp,
  }) async {
    final currentUser = user.value;
    if (currentUser == null) {
      Get.snackbar("Erreur", "Utilisateur non connecté");
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$url/personnel_update/${currentUser.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'nom': nom,
          'prenom': prenom,
          'email': email,
          'telephone': telephone,
          // Vide = pas de numéro WhatsApp distinct.
          'whatsapp': whatsapp ?? currentUser.whatsapp ?? '',
          'matricule': matricule,
          'fonction_id': fonction_id,
          'emploi_id': emploi_id,
          'role_id': role_id,
          'grade_id': grade_id,
          // Le backend écrase service_id et section avec la valeur reçue :
          // on les envoie toujours pour ne pas les effacer.
          'service_id': service_id ?? currentUser.service_id,
          'section': currentUser.section,
          // Idem pour la localité (sinon remise à null).
          'localite_id': localite_id ?? currentUser.localite_id,
        }),
      );

      if (response.statusCode == 200) {
        // Mettre à jour l'utilisateur local avec les nouvelles valeurs
        user.update((val) {
          if (val != null) {
            val.nom = nom;
            val.prenom = prenom;
            val.email = email;
            val.telephone = telephone;
            if (whatsapp != null) val.whatsapp = whatsapp.isEmpty ? null : whatsapp;
            val.fonction_id = fonction_id;
            val.emploi_id = emploi_id;
            val.role_id = role_id;
            val.grade_id = grade_id;
            if (localite_id != null) val.localite_id = localite_id;
            if (service_id != null && service_id != val.service_id) {
              val.service_id = service_id;
              val.service = listeService.firstWhereOrNull((s) => s.id == service_id);
            }
          }
        });

        AppFeedback.success('Vos informations ont bien été enregistrées.', title: 'Profil mis à jour');
      } else {
        AppFeedback.error('Échec de la mise à jour (code ${response.statusCode}).');
      }
    } catch (e) {
      AppFeedback.error('Impossible de joindre le serveur. Vérifiez votre connexion.');
    }
  }
  /// Met à jour l'utilisateur en local et sur le backend
  Future<void> completeProfile({
    required String nom,
    required String prenom,
      String? section,
    required String matricule,
     int first_connexion=1,
     int? localite_id,
    required String telephone,
    required int service_id,
    required int fonction_id,
    required int emploi_id,
    required int grade_id,
  }) async {
    final currentUser = user.value;
    if (currentUser == null) {
      Get.snackbar("Erreur", "Utilisateur non connecté");
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$url/personnel_update/${currentUser.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'first_connexion': 1,
          'role_id': 3,
          'localite_id': localite_id,
          'section': section,
          'telephone': telephone,
          'matricule': matricule,
          'nom': nom,
          'prenom': prenom,
          'fonction_id': fonction_id,
          'emploi_id': emploi_id,
          'grade_id': grade_id,
          'service_id': service_id,
        }),
      );

      if (response.statusCode == 200) {
        // Mettre à jour l'utilisateur local avec les nouvelles valeurs
        user.update((val) {
          if (val != null) {
      
            val.first_connexion = 1;
            val.localite_id = localite_id;
            val.section = section;
             val.service_id = service_id;
            val.nom = nom;
            val.prenom = prenom;
            val.matricule = matricule;
            val.telephone = telephone;
            val.fonction_id = fonction_id;
            val.emploi_id = emploi_id;
            val.grade_id = grade_id;
          }
        });

        Get.snackbar(
          "Succès",
          "Profil mis à jour avec succès",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Erreur",
          "Échec de mise à jour : ${response.statusCode}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue : $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

Future<bool> getListePersonnel() async {
  isLoading.value = true;
  try {
    final response = await http.get(
      Uri.parse('$url/personnel_index'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      String body = utf8.decode(response.bodyBytes);

      // Corriger Unicode
      body = body.replaceAllMapped(RegExp(r'\\u00([0-9a-fA-F]{2})'), (match) {
        final hex = match.group(1);
        if (hex != null) {
          final code = int.parse(hex, radix: 16);
          return String.fromCharCode(code);
        }
        return match.group(0) ?? '';
      });

      // Corriger JSON mal formé
      body = body
          .replaceAll('""', '":"') // fix pour telephone""xxx
          .replaceAll(r'\/', '/'); // fix slashs échappés

      final decoded = json.decode(body)['user'];

      if (decoded is List) {
        listePersonnel.value =
            decoded.map((e) => PersonnelModel.fromJson(e)).toList();
        return true;
      } else {
        debugPrint('Erreur: réponse non liste: $decoded');
      }
    } else {
      debugPrint(
          'Erreur API: status ${response.statusCode}, body: ${response.body}');
    }
  } catch (e, stacktrace) {
    debugPrint('Exception dans getListePersonnel: $e\n$stacktrace');
  } finally {
    isLoading.value = false;
  }
  return false;
}


  Future<bool> getListeService() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('$url/liste_service'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token}',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) {
          listeService.value = decoded.map((e) => Service.fromJson(e)).toList();
          return true;
        } else {
          debugPrint('Erreur: réponse non liste: $decoded');
        }
      } else {
        debugPrint(
          'Erreur API: status ${response.statusCode}, body: ${response.body}',
        );
      }
    } catch (e, stacktrace) {
      debugPrint('Exception dans actualite: $e\n$stacktrace');
    } finally {
      isLoading.value = false;
    }
    return false;
  }
}
