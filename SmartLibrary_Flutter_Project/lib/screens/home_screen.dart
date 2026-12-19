import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import 'books_screen.dart';
import 'students_screen.dart';
import 'loans_screen.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  final VoidCallback onLogout;
  const HomeScreen({super.key,required this.username,required this.onLogout});
  @override
  State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
  int tab=0; Map<String,dynamic> stats={};
  @override void initState(){super.initState();load();}
  Future<void> load() async {stats=await DatabaseHelper.instance.stats();if(mounted)setState((){});}
  @override Widget build(BuildContext context){
    final pages=[dashboard(),const BooksScreen(),const StudentsScreen(),const LoansScreen()];
    return Scaffold(appBar:AppBar(title:const Text('Smart Library'),actions:[IconButton(onPressed:widget.onLogout,icon:const Icon(Icons.logout))]),body:pages[tab],bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard_outlined),label:'Home'),NavigationDestination(icon:Icon(Icons.menu_book),label:'Books'),NavigationDestination(icon:Icon(Icons.people_outline),label:'Students'),NavigationDestination(icon:Icon(Icons.receipt_long),label:'Loans')]));
  }
  Widget dashboard()=>RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[
    Text('Welcome, ${widget.username}',style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold,color:Color(0xFF12345A))),
    const SizedBox(height:5),const Text('Your library at a glance',style:TextStyle(color:Colors.blueGrey)),
    const SizedBox(height:18),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,mainAxisSpacing:12,crossAxisSpacing:12,childAspectRatio:1.45,children:[
      metric('Book titles','${stats['books']??0}',Icons.menu_book),
      metric('Available copies','${stats['available']??0}',Icons.check_circle_outline),
      metric('Students','${stats['students']??0}',Icons.people_outline),
      metric('Active loans','${stats['issued']??0}',Icons.assignment_outlined),
    ]),
    const SizedBox(height:18),
    Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Quick actions',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
      const SizedBox(height:12),
      Wrap(spacing:10,runSpacing:10,children:[
        FilledButton.tonalIcon(onPressed:()=>setState(()=>tab=1),icon:const Icon(Icons.add),label:const Text('Manage books')),
        FilledButton.tonalIcon(onPressed:()=>setState(()=>tab=2),icon:const Icon(Icons.person_add),label:const Text('Students')),
        FilledButton.tonalIcon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ScannerScreen())),icon:const Icon(Icons.qr_code_scanner),label:const Text('Scan QR')),
        FilledButton.tonalIcon(onPressed:()=>setState(()=>tab=3),icon:const Icon(Icons.swap_horiz),label:const Text('Issue / Return')),
      ])
    ]))),
    const SizedBox(height:10),const Text('Offline mode • Data stored on this device',textAlign:TextAlign.center,style:TextStyle(color:Colors.blueGrey)),
  ]));
  Widget metric(String label,String value,IconData icon)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Icon(icon,color:const Color(0xFF1596A6)),Text(value,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(color:Colors.blueGrey))])));
}
