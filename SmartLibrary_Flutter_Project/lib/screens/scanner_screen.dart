import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../database/database_helper.dart';
class ScannerScreen extends StatefulWidget{const ScannerScreen({super.key});@override State<ScannerScreen> createState()=>_ScannerScreenState();}
class _ScannerScreenState extends State<ScannerScreen>{bool done=false;String message='Point the camera at a library book QR code.';Future<void> found(BarcodeCapture capture)async{if(done)return;final value=capture.barcodes.first.rawValue??'';if(!value.startsWith('BOOK:')){setState(()=>message='Invalid QR code.');return;}done=true;final code=value.substring(5);final db=await DatabaseHelper.instance.database;final rows=await db.query('books',where:'book_code=?',whereArgs:[code]);if(!mounted)return;setState(()=>message=rows.isEmpty?'Book not found':'${rows.first['title']}\nCode: $code\nAvailable: ${rows.first['available_copies']}');}
@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Scan book QR')),body:Column(children:[Expanded(child:MobileScanner(onDetect:found)),Padding(padding:const EdgeInsets.all(20),child:Text(message,textAlign:TextAlign.center,style:const TextStyle(fontSize:17))),FilledButton.tonal(onPressed:()=>setState((){done=false;message='Point the camera at a library book QR code.';}),child:const Text('Scan again'))]));}
}
