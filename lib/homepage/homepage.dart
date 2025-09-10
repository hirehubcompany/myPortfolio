import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';


class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with TickerProviderStateMixin {

  IconData _getIconFromName(String iconName) {
    switch (iconName) {
      case 'code':
        return Icons.code;
      case 'security':
        return Icons.security;
      case 'phone_android':
        return Icons.phone_android;
      case 'brush':
        return Icons.brush;
      default:
        return Icons.help_outline;
    }
  }

  late AnimationController _controller;
  late AnimationController _projectController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<Offset> _projectSlideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _projectController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _projectSlideAnimation = Tween<Offset>(begin: const Offset(0.2, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _projectController, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 900), () {
      _projectController.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _projectController.dispose();
    super.dispose();
  }

  Widget _shimmerContainer({double height = 20, double width = double.infinity, double radius = 8}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }

  Widget _buildSkillChip(String skill) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.08),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.green, width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(skill, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildServiceCard(IconData icon, String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 6, offset: const Offset(2, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 36, color: Colors.green),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildProjectCard(String imagePath, String title, String description, List stacks, {String? liveDemo, String? sourceCode}) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 6, offset: const Offset(2, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            child: Image.network(imagePath, height: 140, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4)),
                const SizedBox(height: 10),

                // Tech Stack Chips
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: stacks.map((tech) => _buildSkillChip(tech.toString())).toList(),
                ),

                const SizedBox(height: 12),

                // Live Demo & Source Code Buttons
                Row(
                  children: [
                    if (liveDemo != null && liveDemo.isNotEmpty)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final uri = Uri.parse(liveDemo);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("Live Demo"),
                        ),
                      ),
                    if (liveDemo != null && liveDemo.isNotEmpty && sourceCode != null && sourceCode.isNotEmpty)
                      const SizedBox(width: 10),
                    if (sourceCode != null && sourceCode.isNotEmpty)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final uri = Uri.parse(sourceCode);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("Source Code"),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final bool isWeb = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// Homepage Profile Section
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection('Homepage').doc('Homepage').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Column(
                          children: [
                            _shimmerContainer(height: isWeb ? 200 : 160, width: isWeb ? 200 : 160, radius: 100),
                            const SizedBox(height: 20),
                            _shimmerContainer(height: 28, width: 200),
                            const SizedBox(height: 10),
                            _shimmerContainer(height: 20, width: 250),
                          ],
                        );
                      }
                      var data = snapshot.data!.data() as Map<String, dynamic>;
                      return Column(
                        children: [
                          CircleAvatar(
                            radius: isWeb ? 100 : 80,
                            backgroundImage: NetworkImage(data['profileImage']),
                            backgroundColor: Colors.grey[300],
                          ),
                          const SizedBox(height: 20),
                          Text(data['name'], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(data['title'], style: TextStyle(fontSize: 18, color: Colors.grey[700])),
                        ],
                      );
                    },
                  ),
                  SizedBox(
                    height: 15,
                  ),


                  Row(
                    children: [
                      // Get In Touch Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            // Example: Open email app
                            final Uri emailUri = Uri(
                              scheme: 'mailto',
                              path: 'your.email@example.com',
                              query: 'subject=Contact&body=Hello!',
                            );
                            if (await canLaunchUrl(emailUri)) {
                              await launchUrl(emailUri);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Could not open email app')),
                              );
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              border: Border.all(color: Colors.green),
                            ),
                            padding: const EdgeInsets.all(10.0),
                            child: const Center(child: Text('Get In Touch')),
                          ),
                        ),
                      ),

                      const SizedBox(width: 20),

                      // Resume Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            const resumeUrl = '9';


                              // Open resume in mobile (browser or PDF viewer)
                              final uri = Uri.parse(resumeUrl);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Could not open resume')),
                                );

                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              border: Border.all(color: Colors.green),
                            ),
                            padding: const EdgeInsets.all(10.0),
                            child: const Center(child: Text('Resume')),
                          ),
                        ),
                      ),
                    ],
                  ),


                  const SizedBox(height: 10),

                  /// Skills
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection('Homepage').doc('Homepage').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Column(children: [
                          _shimmerContainer(height: 20, width: 100),
                          const SizedBox(height: 10),
                          Wrap(spacing: 8, runSpacing: 8, children: List.generate(4, (_) => _shimmerContainer(width: 80)))
                        ]);
                      }
                      var data = snapshot.data!.data() as Map<String, dynamic>;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [

                          Text('My Skills', style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20
                          ),),
                          _buildSkillSection("Frontend", List<String>.from(data['frontend'])),
                          _buildSkillSection("Backend", List<String>.from(data['backend'])),
                          _buildSkillSection("Database", List<String>.from(data['database'])),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  /// Services
                  const Text('Services', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('Service').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Column(children: List.generate(4, (_) => _shimmerContainer(height: 80)));
                      }
                      return Column(
                        children: snapshot.data!.docs.map((doc) {
                          var data = doc.data() as Map<String, dynamic>;
                          return _buildServiceCard(
                            _getIconFromName(data['icon']),
                            data['title'],
                            data['description'],
                          );
                        }).toList(),
                      );
                    },
                  ),


                  SizedBox(height: 40),

                  /// Projects
                  const Text('Featured Projects', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SlideTransition(
                    position: _projectSlideAnimation,
                    child: SizedBox(
                      height: 370,
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance.collection('Projects').snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return ListView(scrollDirection: Axis.horizontal, children: List.generate(3, (_) => _shimmerContainer(width: 250, height: 300)));
                          }
                          return ListView(
                            scrollDirection: Axis.horizontal,
                            children: snapshot.data!.docs.map((doc) {
                              var data = doc.data() as Map<String, dynamic>;
                              return _buildProjectCard(
                                data['image'],
                                data['title'],
                                data['description'],
                                List<String>.from(data['stacks']),
                                liveDemo: data['liveDemo'],
                                sourceCode: data['sourceCode'],
                              );

                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkillSection(String title, List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // <-- align left
      children: [
        const SizedBox(height: 25),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft, // <-- ensures Wrap starts from left
          child: Wrap(
            runSpacing: 10,
            spacing: 10,
            children: skills.map((skill) => _buildSkillChip(skill)).toList(),
          ),
        ),
      ],
    );
  }

}
