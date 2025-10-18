// To parse this JSON data, do
//
//     final modelListEmployees = modelListEmployeesFromJson(jsonString);

import 'dart:convert';

ModelListEmployees modelListEmployeesFromJson(String str) => ModelListEmployees.fromJson(json.decode(str));

String modelListEmployeesToJson(ModelListEmployees data) => json.encode(data.toJson());

class ModelListEmployees {
  bool isSuccess;
  String message;
  List<Datum> data;

  ModelListEmployees({
    required this.isSuccess,
    required this.message,
    required this.data,
  });

  factory ModelListEmployees.fromJson(Map<String, dynamic> json) => ModelListEmployees(
    isSuccess: json["isSuccess"],
    message: json["message"],
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "isSuccess": isSuccess,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  String id;
  String name;
  String? role; // <-- Buat nullable jika API bisa mengirim null
  String? phone; // <-- Pastikan ini sudah nullable
  String? email; // <-- Pastikan ini sudah nullable
  String? department; // <-- Buat nullable jika API bisa mengirim null
  DateTime? createdAt; // <-- Buat nullable karena bisa null/kosong
  DateTime? updateAt; // <-- Buat nullable karena bisa null/kosong

  // Sesuaikan constructor: hapus 'required' untuk properti nullable
  Datum({
    required this.id,
    required this.name,
    this.role, // Tidak lagi required
    this.phone, // Tidak lagi required
    this.email, // Tidak lagi required
    this.department, // Tidak lagi required
    this.createdAt,
    this.updateAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    name: json["name"],
    role: json["role"],
    phone: json["phone"],
    email: json["email"],
    department: json["department"],

    // Gunakan pengecekan null untuk DateTime parsing
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),

    updateAt: json["update_at"] == null
        ? null
        : DateTime.parse(json["update_at"]),
  );
  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "role": role,
    "phone": phone,
    "email": email,
    "department": department,
    "created_at": createdAt,
    "update_at": updateAt,
  };
}