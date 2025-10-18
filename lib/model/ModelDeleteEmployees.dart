// To parse this JSON data, do
//
//     final modelDeleteEmployees = modelDeleteEmployeesFromJson(jsonString);

import 'dart:convert';

ModelDeleteEmployees modelDeleteEmployeesFromJson(String str) => ModelDeleteEmployees.fromJson(json.decode(str));

String modelDeleteEmployeesToJson(ModelDeleteEmployees data) => json.encode(data.toJson());

class ModelDeleteEmployees {
  bool isSuccess;
  String message;

  ModelDeleteEmployees({
    required this.isSuccess,
    required this.message,
  });

  factory ModelDeleteEmployees.fromJson(Map<String, dynamic> json) => ModelDeleteEmployees(
    isSuccess: json["isSuccess"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "isSuccess": isSuccess,
    "message": message,
  };
}
