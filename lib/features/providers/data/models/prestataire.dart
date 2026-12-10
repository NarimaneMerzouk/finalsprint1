import 'package:flutter/material.dart';

class Prestataire {
  const Prestataire({
    required this.nom,
    required this.typeAnnonce,
    required this.service,
    required this.description,
    required this.wilaya,
    required this.commune,
    required this.note,
    required this.nombreAvis,
    required this.prix,
    required this.prixLabel,
    required this.delai,
    required this.accentColor,
    required this.illustration,
    this.serviceId,
    this.userId,
  });

  final String? serviceId;
  final String? userId;
  final String nom;
  final String typeAnnonce;
  final String service;
  final String description;
  final String wilaya;
  final String commune;
  final double note;
  final int nombreAvis;
  final int prix;
  final String prixLabel;
  final String delai;
  final Color accentColor;
  final IconData illustration;
}
