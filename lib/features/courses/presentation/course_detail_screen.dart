import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../models/course_model.dart';
import 'course_content_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _isEnrolled = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkEnrollment();
  }

  Future<void> _checkEnrollment() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isChecking = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('enrollments')
          .doc('${user.uid}_${widget.course.id}')
          .get();

      setState(() {
        _isEnrolled = doc.exists;
        _isChecking = false;
      });
    } catch (e) {
      // Silently handle handshake or any connection error
      setState(() => _isChecking = false);
    }
  }

  Future<void> _enrollInCourse() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('enrollments')
          .doc('${user.uid}_${widget.course.id}')
          .set({
        'userId': user.uid,
        'courseId': widget.course.id,
        'progress': 0.0,
        'enrolledAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      setState(() => _isEnrolled = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enrolled successfully!')),
      );

      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => CourseContentScreen(
                courseId: widget.course.id,
                courseTitle: widget.course.title,
              ),
            ),
          );
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enrollment failed. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.course.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.course.thumbnailUrl.isNotEmpty ? widget.course.thumbnailUrl : 'https://via.placeholder.com/400x200',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.blue.shade100,
                  child: const Icon(Icons.school, size: 80, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(widget.course.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('By ${widget.course.instructor}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 16),
            Text(widget.course.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 40),

            if (_isChecking)
              const Center(child: CircularProgressIndicator())
            else if (_isEnrolled)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseContentScreen(
                        courseId: widget.course.id,
                        courseTitle: widget.course.title,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_circle),
                label: const Text('Continue Learning'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _enrollInCourse,
                icon: const Icon(Icons.add),
                label: const Text('Enroll Now'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: Colors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}