import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/riddle_model.dart';

class RiddleService {
  Future<List<Riddle>> loadRiddles() async {
    final data = await rootBundle.loadString('assets/riddles.json');
    final List decoded = json.decode(data);
    return decoded.map((e) => Riddle.fromJson(e)).toList();
  }
}
