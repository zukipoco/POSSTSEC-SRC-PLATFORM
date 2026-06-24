import 'package:cloud_firestore/cloud_firestore.dart';
import 'data.dart';

Future<void> uploadStudents() async {
  final batch = FirebaseFirestore.instance.batch();

  for (final student in students) {
    final docRef = FirebaseFirestore.instance.collection("Students").doc();
    batch.set(docRef, {
      ...student.toMap(),
      "createdAt": Timestamp.now(),
    });
  }

  await batch.commit();
  print("All ${students.length} students uploaded!");
}