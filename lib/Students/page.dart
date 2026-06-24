import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'data.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  bool _loading = false;
  int _uploaded = 0;

  Future<void> _uploadStudents() async {
    setState(() {
      _loading = true;
      _uploaded = 0;
    });

    try {
      // Firestore batch limit is 500 — split into chunks
      const chunkSize = 500;
      for (int i = 0; i < students.length; i += chunkSize) {
        final chunk = students.sublist(
          i,
          (i + chunkSize) > students.length ? students.length : i + chunkSize,
        );

        final batch = FirebaseFirestore.instance.batch();

        for (final student in chunk) {
          final docRef =
          FirebaseFirestore.instance.collection("Students").doc();
          batch.set(docRef, {
            ...student.toMap(),
            "createdAt": Timestamp.now(),
          });
        }

        await batch.commit();

        setState(() {
          _uploaded += chunk.length;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text("✅ $_uploaded students uploaded successfully!"),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("❌ Error: ${e.toString()}"),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Students"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.group_add, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              Text(
                "Total Students: ${students.length}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              if (_loading)
                Text(
                  "Uploading... $_uploaded / ${students.length}",
                  style: const TextStyle(color: Colors.grey),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _uploadStudents,
                  icon: _loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.cloud_upload),
                  label: Text(
                    _loading ? "Uploading..." : "Upload All Students",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}