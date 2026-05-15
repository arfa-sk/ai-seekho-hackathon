import 'package:flutter/material.dart';

class BookingProvider with ChangeNotifier {
  String? _selectedDate;
  String? _selectedTime;
  Map<String, dynamic>? _selectedProvider;

  String? get selectedDate => _selectedDate;
  String? get selectedTime => _selectedTime;
  Map<String, dynamic>? get selectedProvider => _selectedProvider;

  void setDate(String date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTime(String time) {
    _selectedTime = time;
    notifyListeners();
  }

  void setProvider(Map<String, dynamic> provider) {
    _selectedProvider = provider;
    notifyListeners();
  }

  void clearBooking() {
    _selectedDate = null;
    _selectedTime = null;
    _selectedProvider = null;
    notifyListeners();
  }
}
