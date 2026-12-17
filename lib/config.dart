import 'package:flutter/material.dart';

class ProjectConfig {
  const ProjectConfig();

  static const assigned = ProjectConfig();

  String get album => '90553';

  int get map => 1;
  int get toolbar => 2;
  int get color => 4;
  int get frequency => 4;
  int get login => 4;

  Color get primary => Colors.black;

  int get count => 5;
  int get interval => 1;

  String get mapName => 'OpenStreetMap';

  bool get top => false;
}