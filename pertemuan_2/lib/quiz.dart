import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // Tambahkan ini
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Profile App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainProfilePage(),
    );
  }
}

// =====================================================================
// DATA MODELS (STATE)
// =====================================================================

class ProfileData {
  String name = 'Kresna';
  String job = 'Mahasiswa Informatika';
  String about = 'Saya suka videografi, design, vfx, dan segala sesuatu yang berhubungan dengan editing.';
  String education = 'Teknik Informatika\nSemester 6';
  String contact = 'kresnasatria160@gmail.com\n+62 857-9738-5431';
  List<String> skills = ['Flutter', 'Dart', 'Editing', 'Videography', 'VFX'];
  String? imagePath; // Local path from image_picker
}

class ExperienceData {
  String title = 'Videographer Freelance';
  String description = 'Mengerjakan berbagai projek video wedding, cinematic, dan konten media sosial sejak 2021.';
  String? imagePath;
}

// Global instances for simplicity in this quiz context
final ProfileData globalProfile = ProfileData();
final ExperienceData globalExperience = ExperienceData();

// =====================================================================
// MAIN PROFILE PAGE
// =====================================================================

class MainProfilePage extends StatefulWidget {
  const MainProfilePage({super.key});

  @override
  State<MainProfilePage> createState() => _MainProfilePageState();
}

class _MainProfilePageState extends State<MainProfilePage> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // PROFILE SECTION
            _buildProfileHeader(),
            const SizedBox(height: 24),
            
            // STATS
            const Row(
              children: [
                Expanded(child: _StatBox(label: 'Post', value: '99')),
                Expanded(child: _StatBox(label: 'Teman', value: '999')),
                Expanded(child: _StatBox(label: 'Like', value: '99.9K')),
              ],
            ),
            const SizedBox(height: 24),

            // SECTION CARDS
            _SectionCard(
              icon: Icons.info_outline,
              title: 'Tentang Saya',
              content: globalProfile.about,
            ),
            _SectionCard(
              icon: Icons.school,
              title: 'Pendidikan',
              content: globalProfile.education,
            ),
            _SectionCard(
              icon: Icons.email,
              title: 'Kontak',
              content: globalProfile.contact,
            ),

            // SKILLS SECTION
            _buildSkillsCard(),
            
            // EXPERIENCE SECTION (NEW)
            const SizedBox(height: 12),
            _buildExperienceCard(),

            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditProfilePage()),
          );
          _refresh();
        },
        icon: const Icon(Icons.edit),
        label: const Text('Edit Profile'),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Beranda'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.history_edu),
            title: const Text('Edit Pengalaman'),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditExperiencePage()),
              );
              _refresh();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            key: ValueKey(globalProfile.imagePath),
            radius: 50,
            backgroundImage: globalProfile.imagePath != null
                ? (kIsWeb
                    ? NetworkImage(globalProfile.imagePath!)
                    : FileImage(File(globalProfile.imagePath!)) as ImageProvider)
                : const NetworkImage('https://avatars.githubusercontent.com/u/145238961?v=4'),
          ),
          const SizedBox(height: 12),
          Text(
            globalProfile.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            globalProfile.job,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.star, color: Colors.blue),
                SizedBox(width: 12),
                Text('Skills', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: globalProfile.skills.map((s) => Chip(label: Text(s))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (globalExperience.imagePath != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: kIsWeb
                  ? Image.network(
                      globalExperience.imagePath!,
                      key: ValueKey(globalExperience.imagePath),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(globalExperience.imagePath!),
                      key: ValueKey(globalExperience.imagePath),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            )
          else
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: const Icon(Icons.work_outline, size: 50, color: Colors.blue),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  globalExperience.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  globalExperience.description,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// EDIT PROFILE PAGE
// =====================================================================

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nameController = TextEditingController(text: globalProfile.name);
  final _jobController = TextEditingController(text: globalProfile.job);
  final _aboutController = TextEditingController(text: globalProfile.about);
  final _eduController = TextEditingController(text: globalProfile.education);
  final _contactController = TextEditingController(text: globalProfile.contact);
  String? _tempImagePath = globalProfile.imagePath;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _tempImagePath = pickedFile.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                key: ValueKey(_tempImagePath),
                radius: 60,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: _tempImagePath != null
                    ? (kIsWeb
                        ? NetworkImage(_tempImagePath!)
                        : FileImage(File(_tempImagePath!)) as ImageProvider)
                    : const NetworkImage('https://avatars.githubusercontent.com/u/145238961?v=4'),
                child: const Align(
                  alignment: Alignment.bottomRight,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: _jobController, decoration: const InputDecoration(labelText: 'Pekerjaan')),
            TextField(controller: _aboutController, decoration: const InputDecoration(labelText: 'Tentang Saya'), maxLines: 3),
            TextField(controller: _eduController, decoration: const InputDecoration(labelText: 'Pendidikan'), maxLines: 2),
            TextField(controller: _contactController, decoration: const InputDecoration(labelText: 'Kontak'), maxLines: 2),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                globalProfile.name = _nameController.text;
                globalProfile.job = _jobController.text;
                globalProfile.about = _aboutController.text;
                globalProfile.education = _eduController.text;
                globalProfile.contact = _contactController.text;
                globalProfile.imagePath = _tempImagePath;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// EDIT EXPERIENCE PAGE
// =====================================================================

class EditExperiencePage extends StatefulWidget {
  const EditExperiencePage({super.key});

  @override
  State<EditExperiencePage> createState() => _EditExperiencePageState();
}

class _EditExperiencePageState extends State<EditExperiencePage> {
  final _titleController = TextEditingController(text: globalExperience.title);
  final _descController = TextEditingController(text: globalExperience.description);
  String? _tempExpImagePath = globalExperience.imagePath;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _tempExpImagePath = pickedFile.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Pengalaman')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  image: _tempExpImagePath != null
                      ? DecorationImage(
                          image: kIsWeb
                              ? NetworkImage(_tempExpImagePath!)
                              : FileImage(File(_tempExpImagePath!)) as ImageProvider,
                          fit: BoxFit.cover)
                      : null,
                ),
                child: _tempExpImagePath == null
                    ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey)
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Judul Pengalaman')),
            const SizedBox(height: 16),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Deskripsi Singkat'), maxLines: 4),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                globalExperience.title = _titleController.text;
                globalExperience.description = _descController.text;
                globalExperience.imagePath = _tempExpImagePath;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Simpan Pengalaman'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// HELPER WIDGETS
// =====================================================================

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _SectionCard({required this.icon, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(content, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
