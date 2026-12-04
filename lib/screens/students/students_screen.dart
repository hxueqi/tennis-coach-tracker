import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/student.dart';
import '../../providers/students_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/l10n.dart';
import '../../widgets/student_avatar.dart';
import '../../widgets/common.dart';
import 'student_detail_screen.dart';
import 'student_form_screen.dart';

/// A07 · Lista de alumnos.
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<StudentsProvider>();
      if (!p.loaded) p.refresh();
    });
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<StudentsProvider>();
    final list = p.search(_search.text);

    Widget body;
    if (p.error != null && p.students.isEmpty) {
      body = ErrorView(error: p.error!, onRetry: p.refresh);
    } else if (!p.loaded && p.loading) {
      body = const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (p.students.isEmpty) {
      body = p.filter == StudentStatus.active
          ? EmptyState(icon: Icons.group_add_outlined, title: l.noStudents, hint: l.noStudentsHint)
          : EmptyState(icon: Icons.inventory_2_outlined, title: l.noArchivedStudents);
    } else if (list.isEmpty) {
      body = EmptyState(icon: Icons.search_off, title: l.noSearchResults);
    } else {
      body = Column(
        children: [
          for (final s in list) ...[
            _StudentRow(
              student: s,
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => StudentDetailScreen(studentId: s.id))),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.studentsTitle), toolbarHeight: 64),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.searchStudents,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.clear), onPressed: _search.clear, tooltip: l.cancel),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l.filterActive),
                  selected: p.filter == StudentStatus.active,
                  onSelected: (_) => p.setFilter(StudentStatus.active),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l.filterArchived),
                  selected: p.filter == StudentStatus.archived,
                  onSelected: (_) => p.setFilter(StudentStatus.archived),
                ),
              ],
            ),
          ),
          if (p.loading && p.loaded) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: p.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [body],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-students',
        tooltip: l.addStudent,
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const StudentFormScreen())),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student, required this.onTap});

  final Student student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt(context);
    final s = student;
    final last = s.lastSessionAt == null ? l.noLastSession : l.lastSessionOn(fmt.dayMonth(s.lastSessionAt!));
    final next = s.nextSessionAt == null ? l.noNextSession : l.nextSessionOn(fmt.dayMonth(s.nextSessionAt!));

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          StudentAvatar(student: s, muted: s.isArchived),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  '$last · $next',
                  maxLines: 2,
                  style: GoogleFonts.barlow(
                    fontSize: 13,
                    color: s.lastSessionAt == null || s.nextSessionAt == null ? AppColors.clay : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Pill(s.level.label(l), background: AppColors.limeSoft, foreground: AppColors.green),
        ],
      ),
    );
  }
}
