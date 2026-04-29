import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class AdminUploadScreen extends StatefulWidget {
  const AdminUploadScreen({super.key});

  @override
  State<AdminUploadScreen> createState() => _AdminUploadScreenState();
}

class _AdminUploadScreenState extends State<AdminUploadScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedCourseId = '';
  String _materialTitle = '';
  String _materialType = 'video';
  String _youtubeUrl = '';
  bool _isUploading = false;

  List<Map<String, String>> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('courses').get();

      setState(() {
        _courses = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'title': (data['title'] as String?) ?? doc.id,
          };
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load courses: $e')),
        );
      }
    }
  }

  Future<void> _uploadMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourseId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a course')),
      );
      return;
    }

    if (_materialType == 'video' && _youtubeUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter YouTube URL')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final materialId = const Uuid().v4();

      await FirebaseFirestore.instance
          .collection('courses')
          .doc(_selectedCourseId)
          .collection('materials')
          .doc(materialId)
          .set({
        'title': _materialTitle.trim(),
        'type': _materialType,
        'url': _materialType == 'video' ? _youtubeUrl.trim() : '',
        'order': DateTime.now().millisecondsSinceEpoch,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material uploaded successfully! 🎉')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Upload Material'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Upload New Material',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),

                DropdownButtonFormField<String>(
                  value: _selectedCourseId.isEmpty ? null : _selectedCourseId,
                  decoration: const InputDecoration(
                    labelText: 'Select Course',
                    border: OutlineInputBorder(),
                  ),
                  items: _courses.map((course) {
                    return DropdownMenuItem(
                      value: course['id'],
                      child: Text(course['title']!),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCourseId = value ?? '');
                  },
                  validator: (value) => value == null ? 'Please select a course' : null,
                ),

                const SizedBox(height: 20),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Material Title',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => _materialTitle = value,
                  validator: (value) => value!.trim().isEmpty ? 'Title is required' : null,
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<String>(
                  value: _materialType,
                  decoration: const InputDecoration(
                    labelText: 'Material Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'video', child: Text('YouTube Video')),
                    DropdownMenuItem(value: 'pdf', child: Text('PDF Notes')),
                  ],
                  onChanged: (value) => setState(() => _materialType = value!),
                ),

                const SizedBox(height: 20),

                if (_materialType == 'video')
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'YouTube URL',
                      border: OutlineInputBorder(),
                      hintText: 'https://www.youtube.com/watch?v=...',
                    ),
                    onChanged: (value) => _youtubeUrl = value,
                    validator: (value) => value!.trim().isEmpty ? 'YouTube URL is required' : null,
                  ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isUploading ? null : _uploadMaterial,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: _isUploading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Upload Material', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}