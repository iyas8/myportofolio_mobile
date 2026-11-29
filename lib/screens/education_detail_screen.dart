import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final descriptionText = education.description.isEmpty
        ? '-'
        : education.description;
    final starredByText = education.starredByNames.isEmpty
        ? '-'
        : education.starredByNames;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Education')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              education.school,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('ID: ${education.id ?? '-'}'),
            const SizedBox(height: 8),
            Text('Gelar / Jurusan: ${education.degree}'),
            const SizedBox(height: 8),
            Text('Periode: ${education.startYear} - ${education.endYear}'),
            const SizedBox(height: 8),
            Text(
              'Status: ${education.isActive ? 'Masih menempuh pendidikan' : 'Selesai'}',
            ),
            const SizedBox(height: 8),
            Text('Deskripsi: $descriptionText'),
            const SizedBox(height: 8),
            Text('Jumlah Star: ${education.starCount}'),
            const SizedBox(height: 8),
            Text(
              'Status Star: ${education.isStarred ? 'Sudah diberi star' : 'Belum diberi star'}',
            ),
            const SizedBox(height: 8),
            Text('Diberi Star Oleh: $starredByText'),
          ],
        ),
      ),
    );
  }
}
