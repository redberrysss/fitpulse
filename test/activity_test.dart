import 'package:fitpulse/main.dart';
import 'package:flutter_test/flutter_test.dart';
void main(){test('activity estimates calories from type and duration',(){final a=Activity(id:'a',name:'Walk',kind:'Walk',minutes:20,steps:100,date:DateTime(2026));expect(a.calories,90);});}
