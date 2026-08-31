import 'package:intl/intl.dart';

class Localite {
  int id;
  String libelle;
  String code;

  Localite({
    required this.id,
    required this.libelle,
    required this.code,
  });

  factory Localite.fromJson(Map<String, dynamic> json) {
    return Localite(
      id: json['id'] ?? 0,
      libelle: json['libelle']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
   
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'libelle': libelle,
      'code': code,
  
    };
  }
}
