import 'package:flutter/material.dart';

/// Asks before deleting something that cannot be restored.
Future<void> confirmClear(BuildContext context, {required String title, required String message, required VoidCallback onConfirm}) async {
  final ok = await showDialog<bool>(context: context, builder: (c)=> AlertDialog(
    title: Text(title), content: Text(message),
    actions:[
      TextButton(onPressed: ()=> Navigator.pop(c, false), child: const Text('Cancel')),
      FilledButton(onPressed: ()=> Navigator.pop(c, true), child: const Text('Clear')),
    ],
  ));
  if(ok==true) onConfirm();
}
