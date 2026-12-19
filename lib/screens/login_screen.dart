import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  final ValueChanged<String> onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final user = TextEditingController(text:'admin');
  final pass = TextEditingController(text:'Admin@123');
  bool hide = true, busy = false;
  String? error;
  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    final result = await DatabaseHelper.instance.login(user.text, pass.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (result == null) { setState(() => error = 'Incorrect username or password.'); return; }
    widget.onLogin(user.text.trim());
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth:420), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
    const Icon(Icons.local_library_rounded, size:76, color:Color(0xFF12345A)),
    const SizedBox(height:16),
    const Text('Smart Library', textAlign:TextAlign.center, style:TextStyle(fontSize:30,fontWeight:FontWeight.bold,color:Color(0xFF12345A))),
    const Text('Management System', textAlign:TextAlign.center, style:TextStyle(color:Colors.blueGrey)),
    const SizedBox(height:36),
    TextField(controller:user, decoration:const InputDecoration(labelText:'Username', prefixIcon:Icon(Icons.person_outline))),
    const SizedBox(height:14),
    TextField(controller:pass, obscureText:hide, decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(icon:Icon(hide?Icons.visibility:Icons.visibility_off),onPressed:()=>setState(()=>hide=!hide)))),
    if(error!=null) Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,style:const TextStyle(color:Colors.red))),
    const SizedBox(height:22),
    FilledButton(onPressed:busy?null:submit, child:Padding(padding:const EdgeInsets.all(13),child:Text(busy?'Signing in...':'Sign in'))),
    const SizedBox(height:18),
    const Text('Demo: admin / Admin@123',textAlign:TextAlign.center,style:TextStyle(color:Colors.blueGrey)),
  ])))));
}
