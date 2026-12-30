import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key, this.apiService});

  final ApiService? apiService;

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  late final ApiService _api;
  late final bool _ownsApiService;

  List<Mahasiswa> _mahasiswaList = [];
  bool _isLoading = true;
  bool _isMutating = false;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _api = widget.apiService ?? ApiService();
    _loadMahasiswa();
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _api.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMahasiswa() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _api.fetchMahasiswa();
      if (!mounted) return;
      setState(() {
        _mahasiswaList = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.teal.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openMahasiswaForm({Mahasiswa? existing}) async {
    final nimController = TextEditingController(text: existing?.nim ?? '');
    final namaController = TextEditingController(text: existing?.nama ?? '');
    final jurusanController = TextEditingController(
      text: existing?.jurusan ?? '',
    );
    final semesterController = TextEditingController(
      text: existing != null ? '${existing.semester}' : '1',
    );
    final formKey = GlobalKey<FormState>();
    final isEdit = existing != null;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _MethodBadge(method: isEdit ? 'PUT' : 'POST'),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEdit
                            ? 'Edit Mahasiswa #${existing.id}'
                            : 'Tambah Mahasiswa Baru',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isEdit
                      ? 'Endpoint: PUT ${_api.baseUrl}${ApiService.endpointPath}/${existing.id}'
                      : 'Endpoint: POST ${_api.baseUrl}${ApiService.endpointPath}',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nimController,
                  decoration: const InputDecoration(
                    labelText: 'NIM (nim)',
                    hintText: 'Misal: 202401001',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'NIM tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap (nama)',
                    hintText: 'Misal: Budi Santoso',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: jurusanController,
                  decoration: const InputDecoration(
                    labelText: 'Jurusan (jurusan)',
                    hintText: 'Misal: Teknik Informatika',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Jurusan tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: semesterController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Semester (semester)',
                    hintText: 'Misal: 5',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final parsed = int.tryParse(v?.trim() ?? '');
                    if (parsed == null || parsed < 1) {
                      return 'Semester harus berupa angka minimal 1';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(ctx).pop(true);
                    }
                  },
                  icon: Icon(isEdit ? Icons.save_outlined : Icons.send),
                  label: Text(
                    isEdit ? 'Kirim PUT Request' : 'Kirim POST Request',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true) return;

    final nim = nimController.text.trim();
    final nama = namaController.text.trim();
    final jurusan = jurusanController.text.trim();
    final semester = int.parse(semesterController.text.trim());

    setState(() => _isMutating = true);
    try {
      if (isEdit) {
        final updated = await _api.updateMahasiswa(
          existing.copyWith(
            nim: nim,
            nama: nama,
            jurusan: jurusan,
            semester: semester,
          ),
        );
        if (!mounted) return;
        setState(() {
          final idx = _mahasiswaList.indexWhere((m) => m.id == existing.id);
          if (idx != -1) _mahasiswaList[idx] = updated;
        });
        _showSnack(
          'PUT ${ApiService.endpointPath}/${existing.id} berhasil (200 OK)',
        );
      } else {
        final created = await _api.createMahasiswa(
          nim: nim,
          nama: nama,
          jurusan: jurusan,
          semester: semester,
        );
        if (!mounted) return;
        setState(() {
          _mahasiswaList = [created, ..._mahasiswaList];
        });
        _showSnack(
          'POST ${ApiService.endpointPath} berhasil — ID #${created.id} (201 Created)',
        );
      }
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _deleteMahasiswa(Mahasiswa mahasiswa) async {
    setState(() => _isMutating = true);
    try {
      await _api.deleteMahasiswa(mahasiswa.id);
      if (!mounted) return;
      setState(() {
        _mahasiswaList.removeWhere((m) => m.id == mahasiswa.id);
      });
      _showSnack(
        'DELETE ${ApiService.endpointPath}/${mahasiswa.id} berhasil (200 OK)',
      );
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  void _showJsonPreview(Mahasiswa mahasiswa) {
    final prettyJson = const JsonEncoder.withIndent(
      '  ',
    ).convert(mahasiswa.toJson());
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.data_object),
            const SizedBox(width: 8),
            Text('Payload JSON #${mahasiswa.id}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(
              prettyJson,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: Color(0xFF38BDF8),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showHttpLogsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        final logs = _api.logs;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'HTTP Activity Inspector (${logs.length})',
                        style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (logs.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            setState(() => _api.clearLogs());
                            Navigator.of(ctx).pop();
                          },
                          icon: const Icon(Icons.delete_sweep, size: 18),
                          label: const Text('Bersihkan'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: logs.isEmpty
                        ? const Center(
                            child: Text('Belum ada aktivitas HTTP tercatat.'),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: logs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final log = logs[index];
                              return Card(
                                elevation: 0,
                                color: log.isError
                                    ? Colors.red.withValues(alpha: 0.08)
                                    : Theme.of(ctx)
                                          .colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          _MethodBadge(method: log.method),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: log.isError
                                                  ? Colors.red.shade700
                                                  : Colors.green.shade700,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              log.statusCode == 0
                                                  ? 'ERR'
                                                  : '${log.statusCode}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'monospace',
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${log.durationMs} ms',
                                            style: Theme.of(
                                              ctx,
                                            ).textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        log.url,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          log.previewBody,
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 11,
                                            color: Color(0xFFE2E8F0),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSourceSelector() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Sumber Mock API',
                style: Theme.of(
                  ctx,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...MockApiSource.values.map((source) {
                final selected = _api.source == source;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: selected,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(source.label),
                  subtitle: Text('${source.baseUrl}\n${source.note}'),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    if (!selected) {
                      setState(() => _api.setSource(source));
                      _loadMahasiswa();
                    }
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  List<Mahasiswa> get _filteredMahasiswa {
    if (_searchQuery.trim().isEmpty) return _mahasiswaList;
    final q = _searchQuery.toLowerCase();
    return _mahasiswaList
        .where(
          (m) =>
              m.nama.toLowerCase().contains(q) ||
              m.nim.toLowerCase().contains(q) ||
              m.jurusan.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _filteredMahasiswa;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RESTful API Lab'),
        actions: [
          IconButton(
            tooltip: 'HTTP Activity Log',
            onPressed: _showHttpLogsSheet,
            icon: Badge(
              isLabelVisible: _api.logs.isNotEmpty,
              label: Text('${_api.logs.length}'),
              child: const Icon(Icons.terminal),
            ),
          ),
          IconButton(
            tooltip: 'Ganti Mock API',
            onPressed: _showSourceSelector,
            icon: const Icon(Icons.dns_outlined),
          ),
          IconButton(
            tooltip: 'Refresh (GET ${ApiService.endpointPath})',
            onPressed: _loadMahasiswa,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isMutating ? null : () => _openMahasiswaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mahasiswa'),
      ),
      body: Column(
        children: [
          // Active Mock API Banner
          InkWell(
            onTap: _showSourceSelector,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_done_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _api.source.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          '${_api.baseUrl}${ApiService.endpointPath}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: colorScheme.onPrimaryContainer.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Ganti',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ),

          if (_isMutating) const LinearProgressIndicator(minHeight: 3),

          // Search Box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Cari nama, NIM, atau jurusan...',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Main Content Area
          Expanded(child: _buildBody(filtered)),
        ],
      ),
    );
  }

  Widget _buildBody(List<Mahasiswa> mahasiswaList) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Mengambil data via GET ${ApiService.endpointPath} ...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 56,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal Memuat Data API',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _loadMahasiswa,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (mahasiswaList.isEmpty) {
      return const Center(child: Text('Tidak ada data mahasiswa yang cocok.'));
    }

    return RefreshIndicator(
      onRefresh: _loadMahasiswa,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        itemCount: mahasiswaList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final mahasiswa = mahasiswaList[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showJsonPreview(mahasiswa),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'ID #${mahasiswa.id}',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (mahasiswa.nim.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'NIM ${mahasiswa.nim}',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Edit (PUT)',
                          visualDensity: VisualDensity.compact,
                          onPressed: _isMutating
                              ? null
                              : () => _openMahasiswaForm(existing: mahasiswa),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Hapus (DELETE)',
                          visualDensity: VisualDensity.compact,
                          onPressed: _isMutating
                              ? null
                              : () => _deleteMahasiswa(mahasiswa),
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mahasiswa.nama,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${mahasiswa.jurusan} • Semester ${mahasiswa.semester}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.method});

  final String method;

  Color get _color => switch (method.toUpperCase()) {
    'GET' => Colors.green.shade700,
    'POST' => Colors.deepPurple.shade600,
    'PUT' => Colors.amber.shade800,
    'DELETE' => Colors.red.shade700,
    _ => Colors.blueGrey,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        border: Border.all(color: _color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        method.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}
