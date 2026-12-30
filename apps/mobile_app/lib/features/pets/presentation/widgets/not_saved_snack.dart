import 'package:flutter/material.dart';

/// Tells the owner, in one message, what of the animal's profile was not saved.
/// Nothing when [reasons] is empty.
void showNotSaved(BuildContext context, List<String> reasons) {
  if (reasons.isEmpty) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reasons.join('\n'))));
}
