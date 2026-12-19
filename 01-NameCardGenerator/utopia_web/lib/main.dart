// Flutter Web entry point: initializes Flutter bindings and launches the UTOPIA application widget.
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UtopiaApp());
}
