import 'service_model.dart';

class User {
   int id;
    String nom;
    String prenom;
    String? telephone;
    /// Numéro WhatsApp (peut différer du téléphone).
    String? whatsapp;
    String? email;
    String? fonction;
    String? emploi;
    String? matricule;
    String? section;
    String? grade;
    int first_connexion;
    int? fonction_id;
    int? service_id;
    int? emploi_id;
    int role_id;
    int? grade_id;
    int? localite_id;
    String? image;
   Service? service;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
   required this.role_id,
    required this.first_connexion,
    this.telephone,
    this.whatsapp,
    this.section,
    this.fonction_id,
    this.localite_id,
    this.fonction,
    this.emploi_id,
    this.service_id,
    this.matricule,
    this.emploi,
    this.grade_id,
    this.grade,
    this.email,
    this.image,
    this.service,
  });

  factory User.fromJson(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? 0, // Valeur par défaut si null
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      matricule: map['matricule'] ?? '',
      section: map['section'] ?? '',
      email: map['email'] ?? '',
      first_connexion: map['first_connexion'] ?? 0,
      localite_id: map['localite_id'] ?? 0,
      telephone: map['telephone'],
      whatsapp: map['whatsapp'],
      fonction_id: map['fonction_id'],
      service_id: map['service_id'],
      emploi_id: map['emploi_id'],
      grade_id: map['grade_id'],
      role_id: map['role_id'],
      image: map['image'],
      service: map['service'] != null ? Service.fromJson(map['service']) : null,
    );
  }

  Map<String, dynamic> toJson() { // Renommé de fromJson à toJson pour la convention
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'matricule': matricule,
      'section': section,
      'email': email,
      'telephone': telephone,
      'whatsapp': whatsapp,
      'fonction_id': fonction_id,
      'service_id': service_id,
      'localite_id': localite_id,
      'first_connexion': first_connexion,
      'emploi_id': emploi_id,
      'grade_id': grade_id,
      'role_id': role_id,
      'image': image,
      'service': service?.toJson(), // Utilisation de l'opérateur null-aware
    };
  }
}