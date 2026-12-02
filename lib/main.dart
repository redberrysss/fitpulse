import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

void main() async{WidgetsFlutterBinding.ensureInitialized();await Hive.initFlutter();final s=FitnessStore();await s.load();runApp(ChangeNotifierProvider.value(value:s,child:const FitPulseApp()));}
class Activity{Activity({required this.id,required this.name,required this.kind,required this.minutes,required this.date,required this.steps});final String id,name,kind;final int minutes,steps;final DateTime date;double get calories=>minutes*(kind=='Strength'?7:kind=='Walk'?4.5:8);Map<String,dynamic> toJson()=>{'id':id,'name':name,'kind':kind,'minutes':minutes,'date':date.toIso8601String(),'steps':steps};factory Activity.fromJson(Map x)=>Activity(id:x['id'],name:x['name'],kind:x['kind'],minutes:x['minutes'],date:DateTime.parse(x['date']),steps:x['steps']);}
class FitnessStore extends ChangeNotifier{late Box<String> box;List<Activity> activities=[];String name='Alex Morgan';int stepGoal=8000;Future<void> load()async{box=await Hive.openBox('fitpulse');activities=box.values.where((v)=>v.startsWith('{')).map((v)=>Activity.fromJson(jsonDecode(v))).cast<Activity>().toList()..sort((a,b)=>b.date.compareTo(a.date));name=box.get('_name')??name;stepGoal=int.tryParse(box.get('_goal')??'')??stepGoal;notifyListeners();}Future<void> save()async{final profile={'_name':name,'_goal':'$stepGoal'};await box.clear();await box.putAll(profile);for(final a in activities)await box.put(a.id,jsonEncode(a.toJson()));notifyListeners();}Future<void> upsert(Activity a)async{activities.removeWhere((x)=>x.id==a.id);activities.add(a);await save();}Future<void> delete(Activity a)async{activities.remove(a);await save();}List<Activity> get today=>activities.where((a)=>DateUtils.isSameDay(a.date,DateTime.now())).toList();int get steps=>today.fold(0,(n,a)=>n+a.steps);int get minutes=>today.fold(0,(n,a)=>n+a.minutes);double get calories=>today.fold(0.0,(n,a)=>n+a.calories);double get stepProgress=>(steps/stepGoal).clamp(0.0,1.0).toDouble();Future<void> demo()async{if(activities.isNotEmpty)return;final n=DateTime.now();activities=[Activity(id:'1',name:'Morning Walk',kind:'Walk',minutes:36,steps:4620,date:n),Activity(id:'2',name:'Strength Circuit',kind:'Strength',minutes:42,steps:0,date:n.subtract(const Duration(days:1))),Activity(id:'3',name:'Tempo Run',kind:'Run',minutes:28,steps:3780,date:n.subtract(const Duration(days:2))),Activity(id:'4',name:'Sunset Walk',kind:'Walk',minutes:31,steps:4050,date:n.subtract(const Duration(days:3)))];await save();}}
class FitPulseApp extends StatelessWidget{const FitPulseApp({super.key});@override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'FitPulse',theme:ThemeData(brightness:Brightness.dark,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xffc8ff36),brightness:Brightness.dark),scaffoldBackgroundColor:const Color(0xff151716),useMaterial3:true),home:const Shell());}
class Shell extends StatefulWidget{const Shell({super.key});@override State<Shell> createState()=>_ShellState();}class _ShellState extends State<Shell>{int index=0;final pages=const[Dashboard(),Workouts(),ActivityLog(),Profile()];@override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:pages[index]),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(x)=>setState(()=>index=x),destinations:const[NavigationDestination(icon:Icon(Icons.bolt_outlined),label:'Pulse'),NavigationDestination(icon:Icon(Icons.fitness_center),label:'Train'),NavigationDestination(icon:Icon(Icons.show_chart),label:'Progress'),NavigationDestination(icon:Icon(Icons.person_outline),label:'Profile')]));}
class Dashboard extends StatelessWidget{const Dashboard({super.key});@override Widget build(BuildContext c){final s=c.watch<FitnessStore>();return ListView(padding:const EdgeInsets.all(20),children:[Text('FITPULSE',style:TextStyle(color:Theme.of(c).colorScheme.primary,letterSpacing:2,fontWeight:FontWeight.bold)),Text('Ready to move, ${s.name.split(' ').first}.',style:const TextStyle(fontSize:27,fontWeight:FontWeight.w800)),const SizedBox(height:22),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:const Color(0xff242725),borderRadius:BorderRadius.circular(28)),child:Row(children:[SizedBox(width:120,height:120,child:Stack(fit:StackFit.expand,children:[CircularProgressIndicator(value:s.stepProgress,strokeWidth:11,color:Theme.of(c).colorScheme.primary,backgroundColor:Colors.white12),Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('${s.steps}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const Text('steps',style:TextStyle(color:Colors.white60))]))])),const SizedBox(width:18),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('TODAY’S GOAL',style:TextStyle(color:Colors.white54,fontSize:11,letterSpacing:1)),Text('${(s.stepProgress*100).round()}% complete',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text('${s.stepGoal-s.steps>0?s.stepGoal-s.steps:0} steps to go',style:const TextStyle(color:Colors.white60))]))])),const SizedBox(height:20),Row(children:[Metric(icon:Icons.local_fire_department_outlined,value:'${s.calories.round()}',label:'KCAL'),Metric(icon:Icons.timer_outlined,value:'${s.minutes}',label:'MINUTES'),Metric(icon:Icons.directions_walk,value:'${s.today.length}',label:'SESSIONS')]),const SizedBox(height:26),Text('Continue your momentum',style:Theme.of(c).textTheme.titleLarge),if(s.activities.isEmpty)Demo(onLoad:s.demo)else ...s.activities.take(3).map((a)=>ActivityTile(a:a)),const SizedBox(height:80)]);}}
class Metric extends StatelessWidget{const Metric({super.key,required this.icon,required this.value,required this.label});final IconData icon;final String value,label;@override Widget build(BuildContext c)=>Expanded(child:Card(color:const Color(0xff242725),child:Padding(padding:const EdgeInsets.symmetric(vertical:14),child:Column(children:[Icon(icon,color:Theme.of(c).colorScheme.primary),Text(value,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text(label,style:const TextStyle(fontSize:10,color:Colors.white54))]))));}
class Workouts extends StatelessWidget{const Workouts({super.key});@override Widget build(BuildContext c){final programs=[('Strength','Build full-body power','Strength',Icons.fitness_center),('Run','Intervals for endurance','Run',Icons.directions_run),('Walk','Low-impact daily movement','Walk',Icons.directions_walk)];return Scaffold(floatingActionButton:FloatingActionButton.extended(onPressed:()=>record(c,null),icon:const Icon(Icons.add),label:const Text('Record')),body:ListView(padding:const EdgeInsets.all(20),children:[Text('Train smarter',style:Theme.of(c).textTheme.headlineMedium),const SizedBox(height:5),const Text('Choose a session or build your own routine.'),const SizedBox(height:18),...programs.map((p)=>Card(color:const Color(0xff242725),child:ListTile(onTap:()=>showExercise(c,p.$1,p.$2),leading:CircleAvatar(backgroundColor:Theme.of(c).colorScheme.primary,child:Icon(p.$4,color:Colors.black)),title:Text(p.$1,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(p.$2),trailing:const Icon(Icons.chevron_right)))),const SizedBox(height:20),Text('Recent workouts',style:Theme.of(c).textTheme.titleLarge),...c.watch<FitnessStore>().activities.take(4).map((a)=>ActivityTile(a:a))]));}}
void showExercise(BuildContext c,String type,String description){showModalBottomSheet(context:c,builder:(x)=>Padding(padding:const EdgeInsets.all(24),child:Wrap(children:[Text('$type session',style:Theme.of(c).textTheme.headlineSmall),const SizedBox(height:10),Text(description),const SizedBox(height:16),const Text('Instructions',style:TextStyle(fontWeight:FontWeight.bold)),const Text('Warm up for 5 minutes. Move with controlled form, breathe steadily, and finish with a gentle cool-down. Adjust intensity to your fitness level.'),const SizedBox(height:20),FilledButton(onPressed:(){Navigator.pop(x);record(c,null,kind:type);},child:const Text('Log this workout'))])));}
class ActivityLog extends StatelessWidget {
  const ActivityLog({super.key});

  @override
  Widget build(BuildContext c) {
    final s = c.watch<FitnessStore>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Your progress', style: Theme.of(c).textTheme.headlineMedium),
        const SizedBox(height: 6),
        const Text('All activity is manually recorded.'),
        const SizedBox(height: 18),
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(7, (i) {
                final d = DateTime.now().subtract(Duration(days: 6 - i));
                final m = s.activities
                    .where((a) => DateUtils.isSameDay(a.date, d))
                    .fold(0, (n, a) => n + a.minutes)
                    .toDouble();
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: m,
                      color: Theme.of(c).colorScheme.primary,
                      width: 15,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Workout history', style: Theme.of(c).textTheme.titleLarge),
        if (s.activities.isEmpty)
          Demo(onLoad: s.demo)
        else
          ...s.activities.map((a) => ActivityTile(a: a)),
      ],
    );
  }
}
class ActivityTile extends StatelessWidget{const ActivityTile({super.key,required this.a});final Activity a;@override Widget build(BuildContext c)=>Card(color:const Color(0xff242725),child:ListTile(onTap:()=>record(c,a),leading:Icon({'Walk':Icons.directions_walk,'Run':Icons.directions_run,'Strength':Icons.fitness_center}[a.kind]??Icons.bolt,color:Theme.of(c).colorScheme.primary),title:Text(a.name,style:const TextStyle(fontWeight:FontWeight.w600)),subtitle:Text('${DateFormat.MMMd().format(a.date)} · ${a.minutes} min${a.steps>0?' · ${a.steps} steps':''}'),trailing:Text('${a.calories.round()} kcal',style:const TextStyle(fontSize:12,color:Colors.white70))));}
class Profile extends StatelessWidget{const Profile({super.key});@override Widget build(BuildContext c){final s=c.watch<FitnessStore>();return ListView(padding:const EdgeInsets.all(20),children:[const CircleAvatar(radius:42,child:Icon(Icons.person,size:44)),const SizedBox(height:10),Text(s.name,textAlign:TextAlign.center,style:Theme.of(c).textTheme.headlineSmall),const SizedBox(height:25),Card(child:ListTile(leading:const Icon(Icons.flag_outlined),title:const Text('Daily step goal'),subtitle:Text('${s.stepGoal} steps'),onTap:()=>editProfile(c))),Card(child:const ListTile(leading:Icon(Icons.emoji_events_outlined),title:Text('Achievements'),subtitle:Text('First session · 3-day movement streak'))),Card(child:const ListTile(leading:Icon(Icons.favorite_outline),title:Text('Wellness note'),subtitle:Text('Manual activity tracking only—no wearable data collected.'))),const SizedBox(height:18),OutlinedButton.icon(onPressed:s.demo,icon:const Icon(Icons.auto_awesome),label:const Text('Load portfolio demo data'))]);}}
class Demo extends StatelessWidget{const Demo({super.key,required this.onLoad});final Future<void> Function() onLoad;@override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[Icon(Icons.bolt_outlined,size:46,color:Theme.of(c).colorScheme.primary),const Text('Your movement story starts here.'),TextButton(onPressed:onLoad,child:const Text('Load demo activity'))]));}
void record(BuildContext c, Activity? old, {String? kind}) {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(text: old?.name);
  final mins = TextEditingController(text: old?.minutes.toString() ?? '30');
  final steps = TextEditingController(text: old?.steps.toString() ?? '0');
  var type = kind ?? old?.kind ?? 'Walk';
  showModalBottomSheet(
    context: c,
    isScrollControlled: true,
    builder: (x) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(x).viewInsets.bottom,
      ),
      child: StatefulBuilder(
        builder: (x, set) => Form(
          key: form,
          child: Wrap(
            children: [
              Text(
                old == null ? 'Record activity' : 'Edit activity',
                style: Theme.of(x).textTheme.titleLarge,
              ),
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Session name'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter a name' : null,
              ),
              DropdownButtonFormField<String>(
                value: type,
                items: ['Walk', 'Run', 'Strength', 'Custom']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => type = v!),
              ),
              TextFormField(
                controller: mins,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Duration (minutes)'),
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Enter minutes' : null,
              ),
              TextFormField(
                controller: steps,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Manually entered steps',
                ),
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Enter steps' : null,
              ),
              Row(
                children: [
                  if (old != null)
                    TextButton(
                      onPressed: () async {
                        await c.read<FitnessStore>().delete(old);
                        if (x.mounted) Navigator.pop(x);
                      },
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      if (!form.currentState!.validate()) return;
                      await c.read<FitnessStore>().upsert(
                        Activity(
                          id: old?.id ??
                              DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString(),
                          name: name.text,
                          kind: type,
                          minutes: int.parse(mins.text),
                          steps: int.parse(steps.text),
                          date: old?.date ?? DateTime.now(),
                        ),
                      );
                      if (x.mounted) Navigator.pop(x);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
void editProfile(BuildContext c){final s=c.read<FitnessStore>();final name=TextEditingController(text:s.name);final goal=TextEditingController(text:'${s.stepGoal}');showDialog(context:c,builder:(x)=>AlertDialog(title:const Text('Fitness settings'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Name')),TextField(controller:goal,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Daily step goal'))]),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('Cancel')),FilledButton(onPressed:()async{s.name=name.text.trim().isEmpty?s.name:name.text.trim();s.stepGoal=int.tryParse(goal.text)??s.stepGoal;await s.save();if(x.mounted)Navigator.pop(x);},child:const Text('Save'))]));}
